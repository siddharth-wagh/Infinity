import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart' as excel;
import 'package:universal_html/html.dart' as html;
import 'package:spreadsheet_decoder/spreadsheet_decoder.dart';
import '../../services/excel_import_service.dart';
import '../../services/debug_import_service.dart';


class ImportClientsScreen extends ConsumerStatefulWidget {
  const ImportClientsScreen({super.key});

  @override
  ConsumerState<ImportClientsScreen> createState() => _ImportClientsScreenState();
}

class _ImportClientsScreenState extends ConsumerState<ImportClientsScreen> {
  // Premium color palette
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color deepBlue = Color(0xFF1E3A8A);
  static const Color softWhite = Color(0xFFFAFAFA);
  static const Color subtleGrey = Color(0xFF6B7280);
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color importTeal = Color(0xFF14B8A6);

  final _formKey = GlobalKey<FormState>();
  final _excelImportService = ExcelImportService();
  
  String? _fileName;
  ExcelImportResult? _importResult;
  bool _isSaving = false;
  int _currentProgress = 0;
  int _totalClients = 0;
  
  // Import options
  bool _skipDuplicates = true;
  bool _validateData = true;
  String _duplicateCheckField = 'phone'; // phone, email, or aadhaar

  Uint8List? _fileBytes; // Added for web platforms
  
  // Progress tracking
  bool _showProgress = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: deepBlue),
          onPressed: () => context.go('/clients'),
          tooltip: 'Back to Clients',
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: importTeal,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: importTeal.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.upload_file, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Text(
              'Bulk Import Clients',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: deepBlue,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.refresh, color: subtleGrey),
              onPressed: () {
                setState(() {
                  _fileName = null;
                  _importResult = null;
                  _fileBytes = null;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Import form refreshed'),
                    backgroundColor: successGreen,
                  ),
                );
              },
              tooltip: 'Refresh',
            ),
          ),
          if (_importResult != null && _importResult!.clients.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(right: 16),
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveAllClients,
                style: ElevatedButton.styleFrom(
                  backgroundColor: successGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(Icons.save, size: 18),
                label: const Text('Save All'),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress indicator at the top
              if (_showProgress || _isSaving) _buildProgressSection(),
              if (_showProgress || _isSaving) const SizedBox(height: 24),
              
              _buildFileSelectionSection(),
              const SizedBox(height: 32),
              if (_importResult != null) _buildImportResultsSection(),
              const SizedBox(height: 32),
              _buildImportOptionsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFileSelectionSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: importTeal.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: importTeal,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.file_upload,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                'Select File',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: deepBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: importTeal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: importTeal.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: importTeal,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  'Supported formats: Excel (.xlsx, .xls)',
                  style: TextStyle(
                    fontSize: 14,
                    color: importTeal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _fileName != null ? importTeal.withOpacity(0.3) : subtleGrey.withOpacity(0.2),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    color: _fileName != null ? importTeal.withOpacity(0.05) : softWhite,
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _fileName != null ? importTeal.withOpacity(0.1) : subtleGrey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _fileName != null ? Icons.check_circle : Icons.file_present,
                          size: 48,
                          color: _fileName != null ? importTeal : subtleGrey,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _fileName ?? 'No file selected',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _fileName != null ? importTeal : subtleGrey,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Column(
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickFile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: importTeal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.upload_file, size: 20),
                    label: const Text('Choose File'),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _downloadTemplate,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryGold,
                      side: BorderSide(color: primaryGold, width: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.download, size: 18),
                    label: const Text('Download Template', style: TextStyle(fontSize: 14)),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImportResultsSection() {
    if (_importResult == null) return const SizedBox.shrink();

    final clients = _importResult!.clients;
    final errors = _importResult!.errors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: clients.isNotEmpty ? successGreen.withOpacity(0.2) : errorRed.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: clients.isNotEmpty ? successGreen : errorRed,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  clients.isNotEmpty ? Icons.check_circle : Icons.error,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                'Import Results',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: deepBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Summary
          Row(
            children: [
              _buildStatCard(
                'Total Rows',
                '${clients.length + errors.length}',
                Icons.table_chart,
                Colors.blue[600]!,
              ),
              const SizedBox(width: 16),
              _buildStatCard(
                'Valid Clients',
                '${clients.length}',
                Icons.check_circle,
                Colors.green[600]!,
              ),
              const SizedBox(width: 16),
              _buildStatCard(
                'Errors',
                '${errors.length}',
                Icons.error,
                Colors.red[600]!,
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Preview of clients
          if (clients.isNotEmpty) ...[
            Text(
              'Preview of Clients to Import:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListView.builder(
                itemCount: clients.length > 10 ? 10 : clients.length,
                itemBuilder: (context, index) {
                  final client = clients[index];
                  return ListTile(
                    dense: true,
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFFF6B35),
                      child: Text(
                        client.name.substring(0, 1).toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(client.name),
                    subtitle: Text(
                      'Age: ${client.age} • Risk: ${client.riskProfile}${client.sipAmount != null ? ' • SIP: ₹${client.sipAmount}' : ''}',
                    ),
                    trailing: const Icon(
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
            const SizedBox(height: 24),
            Text(
              'Errors Found:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.red[600],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(12),
                color: Colors.red.withValues(alpha: 0.05),
              ),
              child: ListView.builder(
                itemCount: errors.length > 5 ? 5 : errors.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.error, color: Colors.red, size: 16),
                    title: Text(
                      errors[index],
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[800],
                      ),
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
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: subtleGrey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImportOptionsSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: primaryGold.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryGold,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.settings,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                'Import Options',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: deepBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: softWhite,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: primaryGold.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: subtleGrey.withOpacity(0.1),
                      width: 1,
                    ),
                  ),
                  child: SwitchListTile(
                    title: Text(
                      'Skip Duplicates',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: deepBlue,
                      ),
                    ),
                    subtitle: Text(
                      'Skip clients that already exist in the system',
                      style: TextStyle(
                        fontSize: 14,
                        color: subtleGrey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    value: _skipDuplicates,
                    onChanged: (value) => setState(() => _skipDuplicates = value),
                    activeColor: successGreen,
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryGold.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.skip_next, color: primaryGold),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: subtleGrey.withOpacity(0.1),
                      width: 1,
                    ),
                  ),
                  child: SwitchListTile(
                    title: Text(
                      'Validate Data',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: deepBlue,
                      ),
                    ),
                    subtitle: Text(
                      'Perform additional data validation before import',
                      style: TextStyle(
                        fontSize: 14,
                        color: subtleGrey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    value: _validateData,
                    onChanged: (value) => setState(() => _validateData = value),
                    activeColor: successGreen,
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryGold.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.verified, color: primaryGold),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Duplicate Check Field:',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: deepBlue,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: primaryGold.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: DropdownButtonFormField<String>(
              value: _duplicateCheckField,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: primaryGold, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                filled: true,
                fillColor: softWhite,
                prefixIcon: Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryGold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.filter_list, color: primaryGold, size: 20),
                ),
              ),
              style: const TextStyle(
                color: deepBlue,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
              items: const [
                DropdownMenuItem(value: 'phone', child: Text('Phone Number')),
                DropdownMenuItem(value: 'email', child: Text('Email Address')),
                DropdownMenuItem(value: 'aadhaar', child: Text('Aadhaar Number')),
              ],
              onChanged: (value) => setState(() => _duplicateCheckField = value!),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: importTeal.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: importTeal,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.upload_file,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                'Import Progress',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: deepBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: softWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: importTeal.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Processing clients...',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: deepBlue,
                      ),
                    ),
                    Text(
                      '$_currentProgress / $_totalClients',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: importTeal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: _totalClients > 0 ? _currentProgress / _totalClients : 0,
                  backgroundColor: subtleGrey.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(importTeal),
                  minHeight: 8,
                ),
                const SizedBox(height: 12),
                Text(
                  'Processing $_currentProgress of $_totalClients clients...',
                  style: TextStyle(
                    fontSize: 14,
                    color: subtleGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );

      if (result != null) {
        final file = result.files.first;
        final fileExtension = file.name.split('.').last.toLowerCase();
        
        setState(() {
          _fileName = file.name;
        });

        // Handle different platforms - desktop needs to read from path
        Uint8List? fileData;
        if (file.bytes != null) {
          fileData = file.bytes;
        } else if (file.path != null && (Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
          try {
            fileData = await File(file.path!).readAsBytes();
          } catch (e) {
            _showErrorSnackBar('Error reading file: $e');
            return;
          }
        } else {
          _showErrorSnackBar('Unable to read file. Please try again.');
          return;
        }

        // Check if file is .xls
        if (fileExtension == 'xls') {
          // Show confirmation dialog
          final shouldConvert = await _showXlsConversionDialog();
          if (shouldConvert != null && shouldConvert) {
            // Convert xls to xlsx
            try {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Converting file...'),
                        ],
                      ),
                    ),
                  ),
                ),
              );
              
              final convertedData = await _convertXlsToXlsx(fileData!);
              
              if (mounted) {
                Navigator.of(context).pop(); // Close loading dialog
              }
              
              setState(() {
                _fileName = _fileName!.replaceAll('.xls', '.xlsx');
                _fileBytes = convertedData;
              });
              await _processFile();
            } catch (e) {
              if (mounted) {
                Navigator.of(context).pop(); // Close loading dialog if still open
                _showErrorSnackBar('Unable to convert .xls file automatically. Please convert it manually to .xlsx format.');
              }
            }
          }
        } else {
          // Handle .xlsx files normally
          setState(() {
            _fileBytes = fileData;
          });
          await _processFile();
        }
      }
    } catch (e) {
      _showErrorSnackBar('Error picking file: $e');
    }
  }

  Future<bool?> _showXlsConversionDialog() async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_amber, color: warningOrange, size: 28),
            const SizedBox(width: 12),
            const Text(
              'XLS File Detected',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: const Text(
          'This file is in the older .xls format. We need to convert it to .xlsx format to continue.\n\nShould we proceed with the conversion?',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: TextStyle(color: errorRed),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: successGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('Proceed'),
          ),
        ],
      ),
    );
  }

  Future<Uint8List> _convertXlsToXlsx(Uint8List xlsData) async {
    try {
      final List<List<List<String>>> sheetData = [];
      
      // Try to read the .xls file using spreadsheet_decoder
      try {
        final decoder = SpreadsheetDecoder.decodeBytes(xlsData);
        
        // Convert each sheet
        for (var table in decoder.tables.values) {
          final List<List<String>> rows = [];
          var tableRows = table.rows.toList();
          
          for (var row in tableRows) {
            final List<String> cells = [];
            for (var cell in row) {
              cells.add(cell?.toString() ?? '');
            }
            rows.add(cells);
          }
          sheetData.add(rows);
        }
      } catch (e) {
        print('Error decoding .xls file: $e');
        // Show user-friendly error
        if (mounted) {
          await _showConversionErrorDialog();
        }
        throw Exception('Unable to read .xls file. Please convert the file manually to .xlsx format using Microsoft Excel.');
      }
      
      // Create new Excel workbook
      final excelWorkbook = excel.Excel.createExcel();
      // Use the default sheet
      final sheetName = excelWorkbook.getDefaultSheet()!;
      final sheet = excelWorkbook[sheetName];
      
      // Add converted data to Excel
      if (sheetData.isNotEmpty) {
        final rows = sheetData[0]; // Use first sheet
        
        for (int rowIndex = 0; rowIndex < rows.length; rowIndex++) {
          final cells = rows[rowIndex];
          for (int colIndex = 0; colIndex < cells.length; colIndex++) {
            sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: colIndex, rowIndex: rowIndex))
                .value = excel.TextCellValue(cells[colIndex]);
          }
        }
      }
      
      // Convert to bytes
      final bytes = excelWorkbook.save();
      if (bytes == null) {
        throw Exception('Failed to generate .xlsx file');
      }
      
      return Uint8List.fromList(bytes);
    } catch (e) {
      print('Error converting .xls to .xlsx: $e');
      rethrow;
    }
  }

  Future<void> _showConversionErrorDialog() async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error_outline, color: errorRed, size: 28),
            const SizedBox(width: 12),
            const Text(
              'Unable to Convert File',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: const Text(
          'This .xls file uses a format that cannot be automatically converted.\n\n'
          'Please convert it to .xlsx format manually:\n\n'
          '1. Open the file in Microsoft Excel\n'
          '2. Click "File" → "Save As"\n'
          '3. Choose "Excel Workbook (*.xlsx)" as the format\n'
          '4. Save the file\n'
          '5. Import the new .xlsx file here',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: errorRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Got It'),
          ),
        ],
      ),
    );
  }

  Future<void> _processFile() async {
    if (_fileBytes == null) return;

    setState(() {
      _showProgress = true;
    });

    try {
      final extension = _fileName!.split('.').last;
      final result = await _excelImportService.parseClients(_fileBytes!, extension);
      setState(() {
        _importResult = result;
        _showProgress = false;
      });
    } catch (e) {
      setState(() {
        _showProgress = false;
      });
      _showErrorSnackBar('Error processing file: $e');
    }
  }

  Future<void> _saveAllClients() async {
    if (_importResult == null || _importResult!.clients.isEmpty) return;

    setState(() {
      _isSaving = true;
      _showProgress = true;
      _currentProgress = 0;
      _totalClients = _importResult!.clients.length;
    });

    try {
      // Use debug service for detailed logging with progress updates
      final debugService = DebugImportService();
      final result = await debugService.testImportWithProgress(
        _importResult!.clients,
        onProgress: (current, total) {
          setState(() {
            _currentProgress = current;
          });
        },
      );
      
      setState(() {
        _isSaving = false;
        _showProgress = false;
        _currentProgress = _totalClients;
      });

      _showImportResultsDialog(
        result['successful'] ?? 0,
        result['duplicates'] ?? 0,
        result['errors'] ?? 0,
      );
    } catch (e) {
      setState(() {
        _isSaving = false;
        _showProgress = false;
      });
      _showErrorSnackBar('Error during import: $e');
    }
  }

  // Future<bool> _checkDuplicate(Client client) async {
  //   try {
  //     final supabaseService = SupabaseDataService();
  //     
  //     if (_duplicateCheckField == 'phone' && client.phone != null) {
  //       // Check by phone number
  //       final existingClients = await supabaseService.getClients();
  //       return existingClients.any((existing) => existing.phone == client.phone);
  //     } else if (_duplicateCheckField == 'email' && client.email != null) {
  //       // Check by email
  //       final existingClients = await supabaseService.getClients();
  //       return existingClients.any((existing) => existing.email == client.email);
  //     } else if (_duplicateCheckField == 'aadhaar' && client.aadhaarNumber != null) {
  //       // Check by Aadhaar
  //       final existingClients = await supabaseService.getClients();
  //       return existingClients.any((existing) => existing.aadhaarNumber == client.aadhaarNumber);
  //     }
  //     return false;
  //   } catch (e) {
  //     return false;
  //   }
  // }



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
      // Create a new Excel file with sample data
      final excelFile = excel.Excel.createExcel();
      final sheet = excelFile['Sheet1'];
      
      // Add headers
      final headers = [
        'Name', 'Email', 'Phone', 'Age', 'Occupation', 'Risk Profile', 
        'AUM', 'SIP Amount', 'Area', 'Source', 'Sourced By', 'Aadhaar Number'
      ];
      
      for (int i = 0; i < headers.length; i++) {
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0)).value = excel.TextCellValue(headers[i]);
      }
      
      // Add sample data
      final sampleData = [
        ['John Doe', 'john@example.com', '9876543210', '30', 'Engineer', 'Moderate', '500000', '5000', 'Mumbai', 'Referral', 'Friend', '123456789012'],
        ['Jane Smith', 'jane@example.com', '9876543211', '28', 'Doctor', 'Conservative', '300000', '3000', 'Delhi', 'Online', 'Website', '123456789013'],
      ];
      
      for (int row = 0; row < sampleData.length; row++) {
        for (int col = 0; col < sampleData[row].length; col++) {
          sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row + 1)).value = excel.TextCellValue(sampleData[row][col]);
        }
      }
      
      // Save the file
      final fileBytes = excelFile.save();
      
      // For web platforms, use a different approach
      if (fileBytes != null) {
        // Create a blob URL and trigger download
        final bytes = Uint8List.fromList(fileBytes);
        
        // Use the web-specific download approach
        await _downloadFileWeb(bytes, 'client_import_template.xlsx');
        
        _showSuccessSnackBar('Template downloaded successfully!');
      } else {
        _showErrorSnackBar('Failed to generate template file');
      }
    } catch (e) {
      _showErrorSnackBar('Error generating template: $e');
    }
  }

  Future<void> _downloadFileWeb(Uint8List bytes, String fileName) async {
    try {
      // Create a blob from the bytes
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      
      // Create a download link and trigger it
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', fileName)
        ..click();
      
      // Clean up the URL
      html.Url.revokeObjectUrl(url);
      
      _showSuccessSnackBar('Template downloaded successfully!');
    } catch (e) {
      _showErrorSnackBar('Error downloading template: $e');
    }
  }
}


