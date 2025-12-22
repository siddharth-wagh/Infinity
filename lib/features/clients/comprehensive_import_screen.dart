import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../services/comprehensive_import_service.dart';

class ComprehensiveImportScreen extends ConsumerStatefulWidget {
  const ComprehensiveImportScreen({super.key});

  @override
  ConsumerState<ComprehensiveImportScreen> createState() => _ComprehensiveImportScreenState();
}

class _ComprehensiveImportScreenState extends ConsumerState<ComprehensiveImportScreen> {
  final ComprehensiveImportService _importService = ComprehensiveImportService();
  
  bool _isImporting = false;
  String _currentStage = '';
  int _currentProgress = 0;
  int _totalProgress = 100;
  String _currentDetails = '';
  ImportResults? _results;
  
  // Import configuration
  int _clientCount = 10000;
  int _ncaCount = 5000;
  int _ebuCount = 5000;
  int _touchpointCount = 5000;
  int _taskCount = 5000;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Comprehensive Data Import'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (_isImporting)
            IconButton(
              icon: const Icon(Icons.stop),
              onPressed: _stopImport,
              tooltip: 'Stop Import',
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Configuration Section
            _buildConfigurationSection(),
            
            const SizedBox(height: 24),
            
            // Import Button
            _buildImportButton(),
            
            const SizedBox(height: 24),
            
            // Progress Section
            if (_isImporting || _results != null) _buildProgressSection(),
            
            const SizedBox(height: 24),
            
            // Results Section
            if (_results != null) _buildResultsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildConfigurationSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Import Configuration',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Client Count
            _buildCountSlider(
              'Clients',
              _clientCount,
              (value) => setState(() => _clientCount = value),
              1000,
              50000,
            ),
            
            // NCA Count
            _buildCountSlider(
              'NCA Entries',
              _ncaCount,
              (value) => setState(() => _ncaCount = value),
              1000,
              20000,
            ),
            
            // EBU Count
            _buildCountSlider(
              'EBU Entries',
              _ebuCount,
              (value) => setState(() => _ebuCount = value),
              1000,
              20000,
            ),
            
            // Touchpoint Count
            _buildCountSlider(
              'Touchpoints',
              _touchpointCount,
              (value) => setState(() => _touchpointCount = value),
              1000,
              20000,
            ),
            
            // Task Count
            _buildCountSlider(
              'Tasks',
              _taskCount,
              (value) => setState(() => _taskCount = value),
              1000,
              20000,
            ),
            
            const SizedBox(height: 16),
            
            // Total Count Display
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Records to Import:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
            Text(
              '${_clientCount + _ncaCount + _ebuCount + _touchpointCount + _taskCount}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountSlider(String label, int value, ValueChanged<int> onChanged, int min, int max) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            Text(
              '$value',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: min.toDouble(),
          max: max.toDouble(),
          divisions: (max - min) ~/ 1000,
          onChanged: (val) => onChanged(val.round()),
        ),
      ],
    );
  }

  Widget _buildImportButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _isImporting ? null : _startImport,
        icon: _isImporting 
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.upload),
        label: Text(
          _isImporting ? 'Importing...' : 'Start Comprehensive Import',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _isImporting 
            ? Colors.orange 
            : Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Import Progress',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Progress Bar
            LinearProgressIndicator(
              value: _currentProgress / _totalProgress,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                _isImporting ? Colors.blue : Colors.green,
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Progress Text
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$_currentProgress%',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  _currentStage,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            // Details
            Text(
              _currentDetails,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsSection() {
    if (_results == null) return const SizedBox.shrink();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _results!.error != null ? Icons.error : Icons.check_circle,
                  color: _results!.error != null ? Colors.red : Colors.green,
                ),
                const SizedBox(width: 8),
                Text(
                  'Import Results',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Results Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 2.5,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildResultCard('Clients', _results!.clientsImported, Colors.blue),
                _buildResultCard('NCA Entries', _results!.ncaImported, Colors.green),
                _buildResultCard('EBU Entries', _results!.ebuImported, Colors.orange),
                _buildResultCard('Touchpoints', _results!.touchpointsImported, Colors.purple),
                _buildResultCard('Tasks', _results!.tasksImported, Colors.teal),
                _buildResultCard('Total', _results!.totalImported, Colors.indigo),
              ],
            ),
            
            if (_results!.error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Error Details:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _results!.error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startImport() async {
    setState(() {
      _isImporting = true;
      _currentProgress = 0;
      _currentStage = 'Preparing...';
      _currentDetails = 'Initializing import process...';
      _results = null;
    });

    try {
      final results = await _importService.importAllData(
        onProgress: (stage, current, total, details) {
          if (mounted) {
            setState(() {
              _currentStage = stage;
              _currentProgress = current;
              _totalProgress = total;
              _currentDetails = details;
            });
          }
        },
        clientCount: _clientCount,
        ncaCount: _ncaCount,
        ebuCount: _ebuCount,
        touchpointCount: _touchpointCount,
        taskCount: _taskCount,
      );

      if (mounted) {
        setState(() {
          _isImporting = false;
          _results = results;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isImporting = false;
          _results = ImportResults()..error = e.toString();
        });
      }
    }
  }

  void _stopImport() {
    setState(() {
      _isImporting = false;
      _currentStage = 'Stopped';
      _currentDetails = 'Import process stopped by user';
    });
  }
}
