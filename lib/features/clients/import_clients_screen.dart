import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/excel_import_service.dart';

class ImportClientsScreen extends ConsumerStatefulWidget {
  const ImportClientsScreen({super.key});

  @override
  ConsumerState<ImportClientsScreen> createState() => _ImportClientsScreenState();
}

class _ImportClientsScreenState extends ConsumerState<ImportClientsScreen> {
  bool _isParsing = false;
  bool _isSaving = false;
  List<Client> _parsed = [];
  List<String> _errors = [];

  Future<void> _pickAndParse() async {
    setState(() {
      _isParsing = true;
      _errors = [];
      _parsed = [];
    });
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'csv'],
        allowMultiple: false,
        withData: true,
      );
      if (result == null || result.files.isEmpty) {
        setState(() => _isParsing = false);
        return;
      }
      final file = result.files.first;
      final bytes = file.bytes as Uint8List?;
      if (bytes == null) {
        setState(() {
          _isParsing = false;
          _errors = ['Selected file has no data'];
        });
        return;
      }
      final service = ExcelImportService();
      final parsed = await service.parseClients(bytes, file.name);
      setState(() {
        _parsed = parsed.clients;
        _errors = parsed.errors;
        _isParsing = false;
      });
    } catch (e) {
      setState(() {
        _isParsing = false;
        _errors = ['Failed to pick/parse file: $e'];
      });
    }
  }

  Future<void> _saveAll() async {
    if (_parsed.isEmpty) return;
    setState(() => _isSaving = true);
    try {
      final service = ref.read(firestoreServiceProvider);
      for (final client in _parsed) {
        await service.addClient(client);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Imported ${_parsed.length} clients')),
        );
      }
      ref.invalidate(clientsProvider);
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.go('/clients');
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import Clients'),
        actions: [
          IconButton(
            onPressed: _isSaving || _parsed.isEmpty ? null : _saveAll,
            icon: const Icon(Icons.save),
            tooltip: 'Save Imported',
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select an Excel (.xlsx) or CSV file with headers like: Name, Age, Risk Profile, Email, Phone, Address, Aadhaar Number, PAN Number, SIP Amount, AUM, Date of Birth, Area, Source, Sourced By.'),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _isParsing ? null : _pickAndParse,
              icon: const Icon(Icons.upload_file),
              label: Text(_isParsing ? 'Parsing...' : 'Choose File'),
            ),
            const SizedBox(height: 16),
            if (_errors.isNotEmpty) ...[
              const Text('Errors:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: _errors.length,
                  itemBuilder: (_, i) => Text('• ${_errors[i]}', style: const TextStyle(color: Colors.red)),
                ),
              ),
            ] else Expanded(
              child: _parsed.isEmpty
                  ? const Center(child: Text('No data parsed yet'))
                  : ListView.separated(
                      itemCount: _parsed.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final c = _parsed[i];
                        return ListTile(
                          title: Text(c.name),
                          subtitle: Text('Age ${c.age} • ${c.riskProfile} • ${c.email ?? '-'}'),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _parsed.isEmpty || _isSaving ? null : _saveAll,
                child: _isSaving ? const CircularProgressIndicator() : const Text('Save Imported Clients'),
              ),
            )
          ],
        ),
      ),
    );
  }
}


