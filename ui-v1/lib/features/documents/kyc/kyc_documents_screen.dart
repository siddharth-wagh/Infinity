import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/document_models.dart';
import '../../../services/document_service.dart';
import '../widgets/signature_pad_widget.dart';
import '../widgets/document_processor_dialog.dart';

/// Government-style KYC Documents Screen
class KycDocumentsScreen extends StatefulWidget {
  const KycDocumentsScreen({super.key});

  @override
  State<KycDocumentsScreen> createState() => _KycDocumentsScreenState();
}

class _KycDocumentsScreenState extends State<KycDocumentsScreen> {
  final _documentService = DocumentService();
  final List<KycDocument> _documents = [];
  bool _isLoading = false;
  String _filterStatus = 'all';
  KycDocumentType? _filterType;

  // Government color palette
  static const Color primaryNavy = Color(0xFF1A237E);
  static const Color darkNavy = Color(0xFF0D1442);
  static const Color accentSaffron = Color(0xFFFF9933);
  static const Color accentGreen = Color(0xFF138808);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color borderGray = Color(0xFFE0E0E0);
  static const Color warningRed = Color(0xFFD32F2F);

  @override
  Widget build(BuildContext context) {
    final filteredDocs = _getFilteredDocuments();
    
    return Container(
      color: lightGray,
      child: Column(
        children: [
          // Statistics Banner
          _buildStatsBanner(),
          
          // Filter Bar
          _buildFilterBar(),
          
          // Document List
          Expanded(
            child: _documents.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredDocs.length,
                    itemBuilder: (context, index) => _buildDocumentCard(filteredDocs[index]),
                  ),
          ),
          
          // Action Bar
          _buildActionBar(),
        ],
      ),
    );
  }

  List<KycDocument> _getFilteredDocuments() {
    return _documents.where((doc) {
      if (_filterStatus != 'all' && doc.status.name != _filterStatus) return false;
      if (_filterType != null && doc.type != _filterType) return false;
      return true;
    }).toList();
  }

  Widget _buildStatsBanner() {
    final pending = _documents.where((d) => d.status == DocumentStatus.pending).length;
    final ready = _documents.where((d) => d.status == DocumentStatus.ready).length;
    final submitted = _documents.where((d) => d.status == DocumentStatus.submitted).length;
    
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderGray),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: primaryNavy,
              borderRadius: BorderRadius.vertical(top: Radius.circular(7)),
            ),
            child: Row(
              children: [
                const Icon(Icons.analytics, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                const Text(
                  'DOCUMENT STATUS SUMMARY',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
                Text(
                  'Total: ${_documents.length}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          
          // Stats row
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildStatBox('PENDING', pending, accentSaffron, Icons.pending_actions),
                const SizedBox(width: 12),
                _buildStatBox('READY', ready, accentGreen, Icons.check_circle),
                const SizedBox(width: 12),
                _buildStatBox('SUBMITTED', submitted, primaryNavy, Icons.send),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String label, int count, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: Row(
        children: [
          const Icon(Icons.filter_list, color: primaryNavy, size: 20),
          const SizedBox(width: 8),
          const Text(
            'FILTER:',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: primaryNavy,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(width: 12),
          
          // Status dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              border: Border.all(color: borderGray),
              borderRadius: BorderRadius.circular(4),
            ),
            child: DropdownButton<String>(
              value: _filterStatus,
              underline: const SizedBox(),
              isDense: true,
              style: const TextStyle(fontSize: 12, color: Colors.black87),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All Status')),
                DropdownMenuItem(value: 'pending', child: Text('Pending')),
                DropdownMenuItem(value: 'ready', child: Text('Ready')),
                DropdownMenuItem(value: 'submitted', child: Text('Submitted')),
              ],
              onChanged: (v) => setState(() => _filterStatus = v ?? 'all'),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Type dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              border: Border.all(color: borderGray),
              borderRadius: BorderRadius.circular(4),
            ),
            child: DropdownButton<KycDocumentType?>(
              value: _filterType,
              hint: const Text('All Types', style: TextStyle(fontSize: 12)),
              underline: const SizedBox(),
              isDense: true,
              style: const TextStyle(fontSize: 12, color: Colors.black87),
              items: [
                const DropdownMenuItem(value: null, child: Text('All Types')),
                ...KycDocumentType.values.map((t) => DropdownMenuItem(
                  value: t,
                  child: Text(_getTypeLabel(t)),
                )),
              ],
              onChanged: (v) => setState(() => _filterType = v),
            ),
          ),
          
          const Spacer(),
          
          // Refresh button
          TextButton.icon(
            onPressed: () => setState(() {}),
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('REFRESH', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
            style: TextButton.styleFrom(foregroundColor: primaryNavy),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderGray),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primaryNavy.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.folder_open, size: 48, color: primaryNavy),
            ),
            const SizedBox(height: 20),
            const Text(
              'NO DOCUMENTS FOUND',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: primaryNavy,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Upload KYC documents to begin verification process',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _pickAndProcessDocument,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryNavy,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              icon: const Icon(Icons.upload_file, color: Colors.white),
              label: const Text(
                'UPLOAD DOCUMENT',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentCard(KycDocument doc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderGray),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Card Header with status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: _getStatusColor(doc.status).withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
              border: Border(
                bottom: BorderSide(color: _getStatusColor(doc.status).withOpacity(0.3)),
              ),
            ),
            child: Row(
              children: [
                Icon(_getTypeIcon(doc.type), color: primaryNavy, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc.typeLabel.toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: primaryNavy,
                          letterSpacing: 0.5,
                        ),
                      ),
                      if (doc.clientName != null)
                        Text(
                          doc.clientName!,
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                        ),
                    ],
                  ),
                ),
                _buildStatusBadge(doc.status),
              ],
            ),
          ),
          
          // Card Body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Thumbnail
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: lightGray,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: borderGray),
                    image: doc.fileBytes != null
                        ? DecorationImage(
                            image: MemoryImage(doc.fileBytes!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: doc.fileBytes == null
                      ? Icon(Icons.image, color: Colors.grey.shade400, size: 32)
                      : null,
                ),
                const SizedBox(width: 16),
                
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow('FORMAT', doc.formatLabel),
                      const SizedBox(height: 4),
                      _buildDetailRow('SIZE', doc.fileSizeLabel),
                      if (doc.width != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: _buildDetailRow('DIMENSIONS', doc.dimensionsLabel),
                        ),
                      const SizedBox(height: 8),
                      
                      // Processing badges
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (doc.isCropped) _buildProcessBadge('CROPPED', Icons.crop, accentGreen),
                          if (doc.isSigned) _buildProcessBadge('SIGNED', Icons.draw, primaryNavy),
                          if (doc.isOptimized) _buildProcessBadge('OPTIMIZED', Icons.compress, accentSaffron),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Actions
                Column(
                  children: [
                    _buildActionButton(
                      icon: Icons.edit,
                      label: 'PROCESS',
                      onTap: () => _openDocumentProcessor(doc),
                    ),
                    const SizedBox(height: 8),
                    _buildActionButton(
                      icon: Icons.delete_outline,
                      label: 'DELETE',
                      onTap: () => _deleteDocument(doc),
                      isDestructive: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(DocumentStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildProcessBadge(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? warningRed : primaryNavy;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: color,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: borderGray)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _pickAndProcessDocument,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryNavy,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'ADD DOCUMENT',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: primaryNavy),
              borderRadius: BorderRadius.circular(4),
            ),
            child: IconButton(
              onPressed: _showBatchProcessDialog,
              icon: const Icon(Icons.more_horiz, color: primaryNavy),
              tooltip: 'More Actions',
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // HELPERS
  // ============================================================================

  String _getTypeLabel(KycDocumentType type) {
    switch (type) {
      case KycDocumentType.aadhaar: return 'Aadhaar';
      case KycDocumentType.pan: return 'PAN';
      case KycDocumentType.passport: return 'Passport';
      case KycDocumentType.voterId: return 'Voter ID';
      case KycDocumentType.drivingLicense: return 'Driving License';
      case KycDocumentType.bankStatement: return 'Bank Statement';
      case KycDocumentType.addressProof: return 'Address Proof';
      case KycDocumentType.photograph: return 'Photograph';
      case KycDocumentType.signature: return 'Signature';
      case KycDocumentType.cancelledCheque: return 'Cancelled Cheque';
      case KycDocumentType.other: return 'Other';
    }
  }

  IconData _getTypeIcon(KycDocumentType type) {
    switch (type) {
      case KycDocumentType.aadhaar: return Icons.credit_card;
      case KycDocumentType.pan: return Icons.badge;
      case KycDocumentType.passport: return Icons.menu_book;
      case KycDocumentType.voterId: return Icons.how_to_vote;
      case KycDocumentType.drivingLicense: return Icons.drive_eta;
      case KycDocumentType.bankStatement: return Icons.account_balance;
      case KycDocumentType.addressProof: return Icons.home;
      case KycDocumentType.photograph: return Icons.photo_camera;
      case KycDocumentType.signature: return Icons.draw;
      case KycDocumentType.cancelledCheque: return Icons.money;
      case KycDocumentType.other: return Icons.insert_drive_file;
    }
  }

  Color _getStatusColor(DocumentStatus status) {
    switch (status) {
      case DocumentStatus.pending: return accentSaffron;
      case DocumentStatus.processing: return Colors.blue;
      case DocumentStatus.ready: return accentGreen;
      case DocumentStatus.submitted: return primaryNavy;
      case DocumentStatus.verified: return accentGreen;
      case DocumentStatus.rejected: return warningRed;
    }
  }

  FileFormat _getFormatFromExtension(String ext) {
    switch (ext.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return FileFormat.jpg;
      case 'png':
        return FileFormat.png;
      case 'pdf':
        return FileFormat.pdf;
      case 'webp':
        return FileFormat.webp;
      default:
        return FileFormat.jpg;
    }
  }

  // ============================================================================
  // ACTIONS
  // ============================================================================

  Future<void> _pickAndProcessDocument() async {
    final type = await showDialog<KycDocumentType>(
      context: context,
      builder: (context) => _DocumentTypePickerDialog(),
    );
    if (type == null) return;

    setState(() => _isLoading = true);

    final result = await _documentService.pickDocument();
    if (result == null) {
      setState(() => _isLoading = false);
      return;
    }

    final format = _getFormatFromExtension(result.extension);
    final doc = _documentService.createKycDocument(
      clientId: 'temp_client_id',
      type: type,
      fileName: result.fileName,
      fileBytes: result.bytes,
      format: format,
    );

    setState(() {
      _documents.add(doc);
      _isLoading = false;
    });

    _openDocumentProcessor(doc);
  }

  void _openDocumentProcessor(KycDocument doc) {
    showDialog(
      context: context,
      builder: (context) => DocumentProcessorDialog(
        document: doc,
        onSave: (processedDoc) {
          final index = _documents.indexWhere((d) => d.id == doc.id);
          if (index != -1) {
            setState(() => _documents[index] = processedDoc);
          }
        },
      ),
    );
  }

  void _deleteDocument(KycDocument doc) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Row(
          children: [
            const Icon(Icons.warning, color: warningRed),
            const SizedBox(width: 12),
            const Text('DELETE DOCUMENT', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        content: Text('Are you sure you want to delete "${doc.typeLabel}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _documents.removeWhere((d) => d.id == doc.id));
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: warningRed,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            child: const Text('DELETE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _showBatchProcessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryNavy,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(Icons.settings, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            const Text('BATCH OPERATIONS', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildBatchOption(
              icon: Icons.compress,
              title: 'OPTIMIZE ALL',
              subtitle: 'Compress all documents to standard size',
              onTap: () async {
                Navigator.pop(context);
                await _batchOptimize();
              },
            ),
            const Divider(),
            _buildBatchOption(
              icon: Icons.picture_as_pdf,
              title: 'EXPORT AS PDF',
              subtitle: 'Combine all into single PDF file',
              onTap: () async {
                Navigator.pop(context);
                await _exportAsPdf();
              },
            ),
            const Divider(),
            _buildBatchOption(
              icon: Icons.check_circle,
              title: 'MARK ALL READY',
              subtitle: 'Update all pending to ready status',
              onTap: () {
                Navigator.pop(context);
                _markAllReady();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBatchOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: primaryNavy),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  Future<void> _batchOptimize() async {
    setState(() => _isLoading = true);
    
    for (int i = 0; i < _documents.length; i++) {
      final doc = _documents[i];
      if (doc.fileBytes != null && !doc.isOptimized) {
        final processed = await _documentService.processKycDocument(
          doc,
          sizePreset: FileSizePreset.presets[1],
        );
        _documents[i] = processed;
      }
    }
    
    setState(() => _isLoading = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All documents optimized successfully')),
      );
    }
  }

  Future<void> _exportAsPdf() async {
    final images = _documents
        .where((d) => d.fileBytes != null)
        .map((d) => d.fileBytes!)
        .toList();
    
    if (images.isEmpty) return;
    
    final pdfBytes = await _documentService.imagesToPdf(images, title: 'KYC Documents');
    if (pdfBytes != null) {
      final path = await _documentService.saveDocument(
        pdfBytes,
        fileName: 'kyc_documents_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf',
        folder: 'exports',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF exported: $path')),
        );
      }
    }
  }

  void _markAllReady() {
    setState(() {
      for (int i = 0; i < _documents.length; i++) {
        if (_documents[i].status == DocumentStatus.pending) {
          _documents[i] = _documents[i].copyWith(status: DocumentStatus.ready);
        }
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All pending documents marked as ready')),
    );
  }
}

// Government-style Document Type Picker
class _DocumentTypePickerDialog extends StatelessWidget {
  static const Color primaryNavy = Color(0xFF1A237E);
  static const Color borderGray = Color(0xFFE0E0E0);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      title: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: primaryNavy,
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Row(
          children: [
            Icon(Icons.folder_open, color: Colors.white),
            SizedBox(width: 12),
            Text(
              'SELECT DOCUMENT TYPE',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
      titlePadding: const EdgeInsets.all(16),
      content: SizedBox(
        width: 350,
        child: GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1,
          children: KycDocumentType.values.map((type) {
            return InkWell(
              onTap: () => Navigator.pop(context, type),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: borderGray),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(_getIcon(type), color: primaryNavy, size: 28),
                    const SizedBox(height: 6),
                    Text(
                      _getLabel(type),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: primaryNavy,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('CANCEL', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  String _getLabel(KycDocumentType type) {
    switch (type) {
      case KycDocumentType.aadhaar: return 'AADHAAR';
      case KycDocumentType.pan: return 'PAN';
      case KycDocumentType.passport: return 'PASSPORT';
      case KycDocumentType.voterId: return 'VOTER ID';
      case KycDocumentType.drivingLicense: return 'DL';
      case KycDocumentType.bankStatement: return 'BANK';
      case KycDocumentType.addressProof: return 'ADDRESS';
      case KycDocumentType.photograph: return 'PHOTO';
      case KycDocumentType.signature: return 'SIGNATURE';
      case KycDocumentType.cancelledCheque: return 'CHEQUE';
      case KycDocumentType.other: return 'OTHER';
    }
  }

  IconData _getIcon(KycDocumentType type) {
    switch (type) {
      case KycDocumentType.aadhaar: return Icons.credit_card;
      case KycDocumentType.pan: return Icons.badge;
      case KycDocumentType.passport: return Icons.menu_book;
      case KycDocumentType.voterId: return Icons.how_to_vote;
      case KycDocumentType.drivingLicense: return Icons.drive_eta;
      case KycDocumentType.bankStatement: return Icons.account_balance;
      case KycDocumentType.addressProof: return Icons.home;
      case KycDocumentType.photograph: return Icons.photo_camera;
      case KycDocumentType.signature: return Icons.draw;
      case KycDocumentType.cancelledCheque: return Icons.money;
      case KycDocumentType.other: return Icons.insert_drive_file;
    }
  }
}









