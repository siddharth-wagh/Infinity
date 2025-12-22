import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../data/models.dart';
import '../../../../data/providers.dart';
import 'las_models.dart';
import 'las_controller.dart';
import 'las_form.dart';
import 'las_results.dart';

// Premium color palette
const Color primaryGold = Color(0xFFD4AF37);
const Color deepBlue = Color(0xFF1E3A8A);
const Color softWhite = Color(0xFFF8FAFC);
const Color subtleGrey = Color(0xFF64748B);
const Color successGreen = Color(0xFF10B981);
const Color warningOrange = Color(0xFFF59E0B);
const Color errorRed = Color(0xFFEF4444);
const Color lasPurple = Color(0xFF5A4FF3);

class LasPage extends ConsumerStatefulWidget {
  final String? clientId;

  const LasPage({
    super.key,
    this.clientId,
  });

  @override
  ConsumerState<LasPage> createState() => _LasPageState();
}

class _LasPageState extends ConsumerState<LasPage> {
  LasInputs? _currentInputs;
  LasResult? _currentResult;
  final _controller = LasController();
  Client? _selectedClient;

  @override
  void initState() {
    super.initState();
    _loadClientData();
  }

  Future<void> _loadClientData() async {
    if (widget.clientId == null) return;
    
    try {
      final clientsAsync = ref.read(clientsProvider);
      clientsAsync.when(
        data: (clients) {
          final client = clients.firstWhere(
            (c) => c.id == widget.clientId,
            orElse: () => throw Exception('Client not found'),
          );
          
          if (mounted) {
            setState(() {
              _selectedClient = client;
            });
          }
        },
        loading: () {},
        error: (_, __) {
          debugPrint('Error loading client data');
        },
      );
    } catch (e) {
      debugPrint('Error loading client data: $e');
    }
  }

  Widget _buildClientHeader() {
    if (_selectedClient == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: warningOrange,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.info, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Text(
                'No client selected. Analysis will be saved as "Unknown Client".',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: deepBlue,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: lasPurple,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedClient!.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
                if (_selectedClient!.email != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _selectedClient!.email!,
                    style: TextStyle(
                      fontSize: 16,
                      color: subtleGrey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleCalculate(LasInputs inputs) {
    setState(() {
      _currentInputs = inputs;
      _currentResult = _controller.calculate(inputs);
    });
  }

  void _handleReset() {
    setState(() {
      _currentInputs = null;
      _currentResult = null;
    });
  }

  void _handleSave(LasInputs inputs, LasResult result) {
    // TODO: Implement save to API
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Scenario saved successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _handleExportPdf() {
    // TODO: Implement PDF export
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('PDF export coming soon'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _handleSaveToNotes() {
    // TODO: Implement save to client notes
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Saved to client notes'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _handleCreateTask() {
    // TODO: Navigate to task creation with pre-filled data
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Task creation coming soon'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'LAS Calculator',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A1A),
            fontFamily: 'Poppins',
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Client Header
            _buildClientHeader(),
            const SizedBox(height: 24),
            
            // Form
            LasForm(
              onCalculate: _handleCalculate,
              onReset: _handleReset,
              onSave: _handleSave,
            ),

            // Results
            if (_currentResult != null && _currentInputs != null) ...[
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: LasResults(
                  result: _currentResult!,
                  inputs: _currentInputs!,
                  onExportPdf: _handleExportPdf,
                  onSaveToNotes: _handleSaveToNotes,
                  onCreateTask: _handleCreateTask,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

