import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart' as xls;
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/excel_import_service.dart';
import '../../services/supabase_data_service.dart';
import '../../services/firestore_service.dart';
import '../../config.dart';

class BulkImportScreen extends ConsumerStatefulWidget {
  const BulkImportScreen({super.key});

  @override
  ConsumerState<BulkImportScreen> createState() => _BulkImportScreenState();
}

class _BulkImportScreenState extends ConsumerState<BulkImportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _excelImportService = ExcelImportService();
  
  File? _selectedFile;
  String? _fileName;
  ExcelImportResult? _importResult;
  bool _isImporting = false;
  bool _isSaving = false;
  int _currentProgress = 0;
  int _totalClients = 0;
  
  // Import options
  bool _skipDuplicates = true;
  bool _validateData = true;
  String _duplicateCheckField = 'phone'; // phone, email, or aadhaar

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/clients'),
          tooltip: 'Back to Clients',
        ),
        title: const Text('Bulk Import Clients'),
        actions: [
          if (_importResult != null && _importResult!.clients.isNotEmpty)
            TextButton.icon(
              onPressed: _isSaving ? null : _saveAllClients,
              icon: const Icon(Icons.save),
              label: const Text('Save All'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFileSelectionSection(),
              const SizedBox(height: 24),
              if (_importResult != null) _buildImportResultsSection(),
              const SizedBox(height: 24),
              _buildImportOptionsSection(),
              const SizedBox(height: 24),
              if (_isSaving) _buildProgressSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFileSelectionSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select File',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Supported formats: Excel (.xlsx, .xls) and CSV files',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).dividerColor),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _fileName ?? 'No file selected',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _isImporting ? null : _pickFile,
                  icon: const Icon(Icons.file_upload),
                  label: const Text('Browse'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_selectedFile != null)
              ElevatedButton.icon(
                onPressed: _isImporting ? null : _parseFile,
                icon: const Icon(Icons.upload_file),
                label: const Text('Parse File'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _downloadTemplate,
                    icon: const Icon(Icons.download),
                    label: const Text('Download Template'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Download the latest template with all required headers',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).hintColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImportResultsSection() {
    if (_importResult == null) return const SizedBox.shrink();

    final clients = _importResult!.clients;
    final errors = _importResult!.errors;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  clients.isNotEmpty ? Icons.check_circle : Icons.error,
                  color: clients.isNotEmpty ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  'Import Results',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Summary
            Row(
              children: [
                _buildStatCard(
                  'Total Rows',
                  '${clients.length + errors.length}',
                  Icons.table_chart,
                  Colors.blue,
                ),
                const SizedBox(width: 16),
                _buildStatCard(
                  'Valid Clients',
                  '${clients.length}',
                  Icons.check_circle,
                  Colors.green,
                ),
                const SizedBox(width: 16),
                _buildStatCard(
                  'Errors',
                  '${errors.length}',
                  Icons.error,
                  Colors.red,
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Preview of clients
            if (clients.isNotEmpty) ...[
              Text(
                'Preview of Clients to Import:',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView.builder(
                  itemCount: clients.length > 10 ? 10 : clients.length,
                  itemBuilder: (context, index) {
                    final client = clients[index];
                    return ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).primaryColor,
                        child: Text(
                          client.name.substring(0, 1).toUpperCase(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      title: Text(client.name),
                      subtitle: Text(
                        'Age: ${client.age} • Risk: ${client.riskProfile}${client.sipAmount != null ? ' • SIP: ₹${client.sipAmount}' : ''}',
                      ),
                      trailing: Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 16,
                      ),
                    );
                  },
                ),
              ),
            ],
            
            // Errors
            if (errors.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Errors Found:',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 150,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.red.withOpacity(0.05),
                ),
                child: ListView.builder(
                  itemCount: errors.length > 5 ? 5 : errors.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      dense: true,
                      leading: const Icon(Icons.error, color: Colors.red, size: 16),
                      title: Text(
                        errors[index],
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    );
                  },
                ),
              ),
              if (errors.length > 5)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '... and ${errors.length - 5} more errors',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImportOptionsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Import Options',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            
            SwitchListTile(
              title: const Text('Skip Duplicates'),
              subtitle: const Text('Skip clients that already exist in the system'),
              value: _skipDuplicates,
              onChanged: (value) => setState(() => _skipDuplicates = value),
              secondary: const Icon(Icons.skip_next),
            ),
            
            SwitchListTile(
              title: const Text('Validate Data'),
              subtitle: const Text('Perform additional data validation before import'),
              value: _validateData,
              onChanged: (value) => setState(() => _validateData = value),
              secondary: const Icon(Icons.verified),
            ),
            
            const SizedBox(height: 8),
            Text(
              'Duplicate Check Field:',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _duplicateCheckField,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: const [
                DropdownMenuItem(value: 'phone', child: Text('Phone Number')),
                DropdownMenuItem(value: 'email', child: Text('Email Address')),
                DropdownMenuItem(value: 'aadhaar', child: Text('Aadhaar Number')),
              ],
              onChanged: (value) => setState(() => _duplicateCheckField = value!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Saving Progress',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: _totalClients > 0 ? _currentProgress / _totalClients : 0,
            ),
            const SizedBox(height: 8),
            Text(
              'Saving client $_currentProgress of $_totalClients...',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls', 'csv'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _selectedFile = File(result.files.first.path!);
          _fileName = result.files.first.name;
          _importResult = null;
        });
      }
    } catch (e) {
      _showErrorSnackBar('Error picking file: $e');
    }
  }

  Future<void> _parseFile() async {
    if (_selectedFile == null) return;

    setState(() => _isImporting = true);

    try {
      final bytes = await _selectedFile!.readAsBytes();
      final extension = _fileName!.split('.').last;
      
      final result = await _excelImportService.parseClients(bytes, extension);
      
      setState(() {
        _importResult = result;
        _isImporting = false;
      });

      if (result.clients.isEmpty) {
        _showErrorSnackBar('No valid clients found in the file');
      } else {
        _showSuccessSnackBar('Successfully parsed ${result.clients.length} clients');
      }
    } catch (e) {
      setState(() => _isImporting = false);
      _showErrorSnackBar('Error parsing file: $e');
    }
  }

  Future<void> _saveAllClients() async {
    if (_importResult == null || _importResult!.clients.isEmpty) return;

    setState(() {
      _isSaving = true;
      _currentProgress = 0;
      _totalClients = _importResult!.clients.length;
    });

    try {
      final clients = _importResult!.clients;
      
      // Determine which service to use
      final useSupabase = AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty;
      
      if (useSupabase) {
        // Use batch import for Supabase
        final service = ref.read(supabaseDataServiceProvider);
        final result = await service.batchImportClients(
          clients.map((c) => c.copyWith(id: _generateClientId())).toList(),
          batchSize: 1000,
          onProgress: (current, total) {
            setState(() {
              _currentProgress = current;
            });
          },
        );
        
        setState(() {
          _isSaving = false;
          _currentProgress = _totalClients;
        });
        
        _showImportResultsDialog(
          result['successful'] ?? 0,
          result['duplicates'] ?? 0,
          result['errors'] ?? 0,
        );
      } else {
        // Fallback to individual processing for Firestore
        final service = ref.read(firestoreServiceProvider);
        int savedCount = 0;
        int skippedCount = 0;
        final errors = <String>[];

        for (int i = 0; i < clients.length; i++) {
          final client = clients[i];
          
          try {
            // Check for duplicates if enabled
            if (_skipDuplicates) {
              final isDuplicate = await _checkDuplicate(client, service);
              if (isDuplicate) {
                skippedCount++;
                continue;
              }
            }

            // Generate unique ID
            final clientWithId = client.copyWith(
              id: _generateClientId(),
            );

            // Save client
            await (service as FirestoreService).addClient(clientWithId);
            savedCount++;
          } catch (e) {
            errors.add('Failed to save ${client.name}: $e');
          }

          setState(() => _currentProgress = i + 1);
        }

        setState(() => _isSaving = false);
        _showImportResultsDialog(savedCount, skippedCount, errors.length);
      }

      // Invalidate providers to refresh data
      ref.invalidate(clientsProvider);
      
    } catch (e) {
      setState(() => _isSaving = false);
      _showErrorSnackBar('Error during import: $e');
    }
  }

  Future<bool> _checkDuplicate(Client client, dynamic service) async {
    try {
      // This is a simplified duplicate check - you might want to enhance this
      if (_duplicateCheckField == 'phone' && client.phone != null) {
        // Check by phone number
        return false; // Implement actual duplicate check
      } else if (_duplicateCheckField == 'email' && client.email != null) {
        // Check by email
        return false; // Implement actual duplicate check
      } else if (_duplicateCheckField == 'aadhaar' && client.aadhaarNumber != null) {
        // Check by Aadhaar
        return false; // Implement actual duplicate check
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  String _generateClientId() {
    return 'client_${DateTime.now().millisecondsSinceEpoch}_${(1000 + (DateTime.now().millisecondsSinceEpoch % 9000))}';
  }

  void _showImportResultsDialog(int savedCount, int duplicates, int errors) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import Complete'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('✅ Successfully imported: $savedCount clients'),
            if (duplicates > 0) Text('⚠️ Duplicates handled: $duplicates clients'),
            if (errors > 0) Text('❌ Errors: $errors clients'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _downloadTemplate() async {
    try {
      final bytes = await _excelImportService.generateTemplate();
      final fileName = 'client_import_template.xlsx';
      final Uint8List uint8List = bytes;

      final result = await FilePicker.platform.saveFile(
        fileName: fileName,
        bytes: uint8List,
        mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );

      if (result != null) {
        _showSuccessSnackBar('Template downloaded successfully to ${result.path}');
      } else {
        _showErrorSnackBar('Error downloading template: ${result?.error}');
      }
    } catch (e) {
      _showErrorSnackBar('Error generating template: $e');
    }
  }
}
