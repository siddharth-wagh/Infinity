import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class ClientAttachmentEntry {
  ClientAttachmentEntry({
    required this.name,
    required this.publicUrl,
    this.createdAt,
  });

  final String name;
  final String publicUrl;
  final DateTime? createdAt;
}

class ClientAttachmentsPanel extends StatefulWidget {
  const ClientAttachmentsPanel({
    super.key,
    required this.clientId,
  });

  final String clientId;

  @override
  State<ClientAttachmentsPanel> createState() => _ClientAttachmentsPanelState();
}

class _ClientAttachmentsPanelState extends State<ClientAttachmentsPanel> {
  final SupabaseClient _supabaseClient = Supabase.instance.client;
  final DateFormat _dateFormat = DateFormat('MMM dd, yyyy • hh:mm a');

  bool _isLoading = false;
  bool _isUploading = false;
  List<ClientAttachmentEntry> _attachments = [];

  @override
  void initState() {
    super.initState();
    _fetchAttachments();
  }

  Future<void> _fetchAttachments() async {
    setState(() => _isLoading = true);
    try {
      final storage = _supabaseClient.storage.from('client_files');
      final files = await storage.list(path: widget.clientId);
      final items = files
          .map((file) {
            final createdAt = file.createdAt != null ? DateTime.tryParse(file.createdAt!) : null;
            final publicUrl = storage.getPublicUrl('${widget.clientId}/${file.name}');
            return ClientAttachmentEntry(
              name: file.name,
              publicUrl: publicUrl,
              createdAt: createdAt,
            );
          })
          .toList()
        ..sort((a, b) {
          final left = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final right = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return right.compareTo(left);
        });

      if (!mounted) return;
      setState(() => _attachments = items);
    } catch (e) {
      _showSnack('Unable to load attachments: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _uploadAttachment() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['xlsx', 'xls', 'jpg', 'jpeg', 'png', 'pdf'],
        withData: true,
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.single;
      Uint8List? bytes = file.bytes;
      if (bytes == null && file.path != null) {
        bytes = await File(file.path!).readAsBytes();
      }

      if (bytes == null) {
        _showSnack('Unable to read the selected file.');
        return;
      }

      final fileName = file.name;
      final storagePath = '${widget.clientId}/$fileName';

      setState(() => _isUploading = true);

      await _supabaseClient.storage
          .from('client_files')
          .uploadBinary(
            storagePath,
            bytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: _detectContentType(file.extension),
            ),
          );

      try {
        await _supabaseClient.functions.invoke('api/client/${widget.clientId}/upload_file', body: {
          'file_name': fileName,
          'path': storagePath,
        });
      } catch (e) {
        debugPrint('Attachment metadata registration failed: $e');
      }

      _showSnack('File uploaded successfully.');
      await _fetchAttachments();
    } catch (e) {
      _showSnack('Unable to upload file: $e');
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _deleteAttachment(ClientAttachmentEntry attachment) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Attachment'),
        content: Text('Delete "${attachment.name}" permanently?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade600),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _supabaseClient.storage.from('client_files').remove(['${widget.clientId}/${attachment.name}']);
      _showSnack('Attachment deleted.');
      await _fetchAttachments();
    } catch (e) {
      _showSnack('Unable to delete attachment: $e');
    }
  }

  Future<void> _openAttachment(ClientAttachmentEntry attachment) async {
    final uri = Uri.tryParse(attachment.publicUrl);
    if (uri == null) {
      _showSnack('Attachment URL is invalid.');
      return;
    }

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      _showSnack('Unable to open attachment.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _isUploading ? null : _uploadAttachment,
              icon: _isUploading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.cloud_upload, size: 18),
              label: Text(_isUploading ? 'Uploading...' : 'Upload'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A8A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              tooltip: 'Refresh attachments',
              onPressed: _isLoading ? null : _fetchAttachments,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_isLoading)
          const Center(child: CircularProgressIndicator())
        else if (_attachments.isEmpty)
          const Text('No attachments uploaded yet.')
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _attachments.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) => _buildAttachmentTile(_attachments[index]),
          ),
      ],
    );
  }

  Widget _buildAttachmentTile(ClientAttachmentEntry attachment) {
    final createdText = attachment.createdAt != null
        ? _dateFormat.format(attachment.createdAt!.toLocal())
        : null;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFD4AF37).withOpacity(0.15),
          child: Icon(_iconForAttachment(attachment.name), color: const Color(0xFFD4AF37)),
        ),
        title: Text(
          attachment.name,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: createdText != null ? Text(createdText, style: const TextStyle(color: Colors.grey)) : null,
        trailing: Wrap(
          spacing: 4,
          children: [
            IconButton(
              tooltip: 'Preview',
              icon: const Icon(Icons.remove_red_eye, color: Color(0xFF1E3A8A)),
              onPressed: () => _openAttachment(attachment),
            ),
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444)),
              onPressed: () => _deleteAttachment(attachment),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForAttachment(String name) {
    final extension = name.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      case 'xlsx':
      case 'xls':
        return Icons.grid_on;
      default:
        return Icons.insert_drive_file;
    }
  }

  String _detectContentType(String? extension) {
    switch (extension?.toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'xlsx':
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'xls':
        return 'application/vnd.ms-excel';
      default:
        return 'application/octet-stream';
    }
  }

  void _showSnack(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }
}






















