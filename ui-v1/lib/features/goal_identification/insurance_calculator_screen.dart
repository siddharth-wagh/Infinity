import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'insurance_calculator/models.dart';
import 'insurance_calculator/calculator_service.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../shared/uppercase_text_formatter.dart';
import '../../widgets/money_field_with_text.dart';
import '../../shared/indian_currency_formatter.dart';
import '../../shared/indian_currency_utils.dart';
import '../../widgets/indian_currency_field.dart';
import '../../services/print_service.dart';
import '../../services/goal_calculator_pdf_service.dart';
import '../../widgets/calculator_disclaimer.dart';
import '../../widgets/goal_importance_info_icon.dart';

// Premium color palette
const Color primaryGold = Color(0xFFD4AF37);
const Color deepBlue = Color(0xFF1E3A8A);
const Color softWhite = Color(0xFFF8FAFC);
const Color subtleGrey = Color(0xFF64748B);
const Color successGreen = Color(0xFF10B981);
const Color warningOrange = Color(0xFFF59E0B);
const Color errorRed = Color(0xFFEF4444);

class InsuranceCalculatorScreen extends ConsumerStatefulWidget {
  final String? clientId;

  const InsuranceCalculatorScreen({super.key, this.clientId});

  @override
  ConsumerState<InsuranceCalculatorScreen> createState() =>
      _InsuranceCalculatorScreenState();
}

class _InsuranceCalculatorScreenState
    extends ConsumerState<InsuranceCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  String? _clientId;
  Client? _selectedClient;

  // Controllers
  final _annualIncomeCtrl = TextEditingController(text: '1200000');
  final _yearsToRetirementCtrl = TextEditingController(text: '30');
  final _totalLoansCtrl = TextEditingController(text: '5000000');
  final _existingInvestmentsCtrl = TextEditingController(text: '2000000');
  final _dependantsCtrl = TextEditingController(text: '3');
  final _existingLifeCoverCtrl = TextEditingController(text: '0');
  final _existingMedicalCoverCtrl = TextEditingController(text: '0');

  // Individual field modes (monthly/yearly for each field)
  final Map<String, String> _fieldModes = {
    'annualIncome': 'yearly',
    'totalLoans': 'yearly',
    'existingInvestments': 'yearly',
    'existingLifeCover': 'yearly',
    'existingMedicalCover': 'yearly',
  };

  @override
  void initState() {
    super.initState();
    _clientId = widget.clientId;
    _loadClientData();
    
    // Format initial values with Indian currency formatter
    _formatInitialValues();
  }
  
  void _formatInitialValues() {
    // Format the initial values to show watermarks and commas
    _annualIncomeCtrl.text = '12,00,000';
    _totalLoansCtrl.text = '50,00,000';
    _existingInvestmentsCtrl.text = '20,00,000';
    _existingLifeCoverCtrl.text = '0';
    _existingMedicalCoverCtrl.text = '0';
  }

  @override
  void dispose() {
    _annualIncomeCtrl.dispose();
    _yearsToRetirementCtrl.dispose();
    _totalLoansCtrl.dispose();
    _existingInvestmentsCtrl.dispose();
    _dependantsCtrl.dispose();
    _existingLifeCoverCtrl.dispose();
    _existingMedicalCoverCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadClientData() async {
    if (_clientId == null) return;

    try {
      final clients = await ref.read(clientsProvider.future);
      final client = clients.firstWhere(
        (c) => c.id == _clientId,
        orElse: () => throw Exception('Client not found'),
      );

      if (mounted) {
        setState(() {
          _selectedClient = client;
          
          // Pre-populate fields from client data
          if (client.dependants != null) {
            _dependantsCtrl.text = client.dependants.toString();
          }
          if (client.hlv != null) {
            _existingLifeCoverCtrl.text = client.hlv.toString();
          }
          if (client.mediclaimNeed != null) {
            _existingMedicalCoverCtrl.text = client.mediclaimNeed.toString();
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading client data: $e');
    }
  }

  InsuranceInputs _getInputs() {
    // Helper function to convert values based on individual field mode
    double _convertValue(double value, String fieldName) {
      final mode = _fieldModes[fieldName] ?? 'yearly';
      if (mode == 'monthly') {
        return value * 12; // Convert monthly to yearly for calculation
      }
      return value; // Already yearly
    }

    return InsuranceInputs(
      annualIncome: _convertValue(IndianCurrencyFormatter.extractValue(_annualIncomeCtrl.text), 'annualIncome'),
      yearsToRetirement: int.tryParse(_yearsToRetirementCtrl.text.trim()) ?? 0,
      totalLoans: _convertValue(IndianCurrencyFormatter.extractValue(_totalLoansCtrl.text), 'totalLoans'),
      existingInvestments: _convertValue(IndianCurrencyFormatter.extractValue(_existingInvestmentsCtrl.text), 'existingInvestments'),
      dependents: int.tryParse(_dependantsCtrl.text.trim()) ?? 0,
      existingLifeCover: _convertValue(IndianCurrencyFormatter.extractValue(_existingLifeCoverCtrl.text), 'existingLifeCover'),
      existingMedicalCover: _convertValue(IndianCurrencyFormatter.extractValue(_existingMedicalCoverCtrl.text), 'existingMedicalCover'),
      fieldModes: Map<String, String>.from(_fieldModes),
    );
  }

  InsuranceResult _compute() {
    final service = InsuranceCalculatorService();
    return service.compute(_getInputs());
  }

  String _formatCurrency(double amount) {
    if (amount >= 10000000) {
      return '₹${(amount / 10000000).toStringAsFixed(2)} Cr';
    } else if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(2)} L';
    } else {
      // Use Indian comma system (no K suffix)
      return IndianCurrencyUtils.formatCurrencyFull(amount);
    }
  }

  Future<void> _downloadPDF(InsuranceResult result) async {
    try {
      final clientName = _selectedClient?.name ?? 'General Client';
      
      final inputs = {
        'Annual Income': _formatCurrency(double.tryParse(_annualIncomeCtrl.text) ?? 0),
        'Years to Retirement': '${_yearsToRetirementCtrl.text} years',
        'Total Loans': _formatCurrency(double.tryParse(_totalLoansCtrl.text) ?? 0),
        'Existing Investments': _formatCurrency(double.tryParse(_existingInvestmentsCtrl.text) ?? 0),
        'Number of Dependants': _dependantsCtrl.text,
        'Existing Life Cover': _formatCurrency(double.tryParse(_existingLifeCoverCtrl.text) ?? 0),
        'Existing Medical Cover': _formatCurrency(double.tryParse(_existingMedicalCoverCtrl.text) ?? 0),
      };

      final results = {
        'Recommended Life Cover': _formatCurrency(result.recommendedLifeCover),
        'Recommended Medical Cover': _formatCurrency(result.recommendedMedicalCover),
        'Additional Life Cover Needed': _formatCurrency(result.recommendedLifeCover - (double.tryParse(_existingLifeCoverCtrl.text) ?? 0)),
        'Additional Medical Cover Needed': _formatCurrency(result.recommendedMedicalCover - (double.tryParse(_existingMedicalCoverCtrl.text) ?? 0)),
      };

      final recommendations = 'Based on your income and financial obligations, you need ${_formatCurrency(result.recommendedLifeCover)} in life insurance coverage and ${_formatCurrency(result.recommendedMedicalCover)} in health insurance. Review your existing policies and consider purchasing additional coverage to meet these recommendations.';

      await GoalCalculatorPdfService.downloadGoalCalculatorPDF(
        calculatorType: 'Insurance Calculator',
        clientName: clientName,
        inputs: inputs,
        results: results,
        additionalData: null,
        description: 'Comprehensive insurance coverage analysis based on human life value calculation and medical needs assessment. This calculator helps determine the appropriate insurance coverage for financial security.',
        recommendations: recommendations,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDF downloaded successfully!'),
            backgroundColor: successGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error downloading PDF: $e'),
            backgroundColor: errorRed,
          ),
        );
      }
    }
  }

  Future<void> _printResults(InsuranceResult result) async {
    try {
      final clientName = _selectedClient?.name ?? 'General Client';
      
      final inputs = {
        'Annual Income': _formatCurrency(double.tryParse(_annualIncomeCtrl.text) ?? 0),
        'Years to Retirement': '${_yearsToRetirementCtrl.text} years',
        'Total Loans': _formatCurrency(double.tryParse(_totalLoansCtrl.text) ?? 0),
        'Existing Investments': _formatCurrency(double.tryParse(_existingInvestmentsCtrl.text) ?? 0),
        'Number of Dependants': _dependantsCtrl.text,
        'Existing Life Cover': _formatCurrency(double.tryParse(_existingLifeCoverCtrl.text) ?? 0),
        'Existing Medical Cover': _formatCurrency(double.tryParse(_existingMedicalCoverCtrl.text) ?? 0),
      };

      final results = {
        'Recommended Life Cover': _formatCurrency(result.recommendedLifeCover),
        'Recommended Medical Cover': _formatCurrency(result.recommendedMedicalCover),
        'Additional Life Cover Needed': _formatCurrency(result.recommendedLifeCover - (double.tryParse(_existingLifeCoverCtrl.text) ?? 0)),
        'Additional Medical Cover Needed': _formatCurrency(result.recommendedMedicalCover - (double.tryParse(_existingMedicalCoverCtrl.text) ?? 0)),
      };

      await PrintService.printCalculatorResults(
        title: 'Insurance Calculator',
        clientName: clientName,
        inputs: inputs,
        results: results,
        additionalData: null,
        description: 'Comprehensive insurance coverage analysis based on human life value calculation and medical needs assessment.',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Insurance calculation results printed successfully!'),
            backgroundColor: successGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error printing results: $e'),
            backgroundColor: errorRed,
          ),
        );
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'adequate':
        return successGreen;
      case 'moderate':
        return warningOrange;
      case 'critical':
        return errorRed;
      default:
        return subtleGrey;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'adequate':
        return 'Adequate';
      case 'moderate':
        return 'Moderate Gap';
      case 'critical':
        return 'Critical Gap';
      default:
        return 'Unknown';
    }
  }

  Future<void> _saveResults(InsuranceResult result) async {
    if (_clientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select a client to save results')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final supabaseService = ref.read(supabaseDataServiceProvider);
      final now = DateTime.now();
      final usedTool = UsedTool(
        id: now.millisecondsSinceEpoch.toString(),
        clientId: _clientId!,
        type: ToolType.insurance,
        date: now,
        notes: _generateInsuranceSummary(result),
        results: result.toJson(),
      );

      await supabaseService.addUsedTool(_clientId!, usedTool);
      ref.invalidate(clientUsedToolsProvider(_clientId!));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Insurance analysis saved successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving analysis: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String _generateInsuranceSummary(InsuranceResult result) {
    return '''🛡️ INSURANCE CALCULATOR ANALYSIS

📊 COVERAGE RECOMMENDATIONS:
• Human Life Value (HLV): ${_formatCurrency(result.recommendedLifeCover)}
• MediClaim Need: ${_formatCurrency(result.recommendedMedicalCover)}

📈 COVERAGE GAPS:
• Life Cover Gap: ${_formatCurrency(result.lifeCoverGap)} (${_getStatusLabel(result.lifeCoverStatus)})
• Medical Cover Gap: ${_formatCurrency(result.medicalCoverGap)} (${_getStatusLabel(result.medicalCoverStatus)})

💯 FINANCIAL WELLNESS SCORE: ${result.financialWellnessScore.toStringAsFixed(1)}%

💡 RECOMMENDATION:
${result.lifeCoverStatus == 'critical' ? '⚠️ Immediate action required: Secure adequate life insurance coverage to protect your family.' : result.lifeCoverStatus == 'moderate' ? '⚡ Consider increasing your life cover for better financial security.' : '✅ Your life insurance coverage is adequate.'}

${result.medicalCoverStatus == 'critical' ? '⚠️ Immediate action required: Obtain adequate medical insurance to cover healthcare expenses.' : result.medicalCoverStatus == 'moderate' ? '⚡ Consider enhancing your medical coverage for comprehensive protection.' : '✅ Your medical insurance coverage meets recommended levels.'}''';
  }

  Future<void> _shareOnWhatsApp(String message) async {
    try {
      final encoded = Uri.encodeComponent(message);
      final uri = Uri.parse('https://wa.me/?text=' + encoded);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open WhatsApp')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('WhatsApp share failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = _compute();

    return Scaffold(
      backgroundColor: softWhite,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: deepBlue),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Back',
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryGold,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.shield, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            const Text(
              'Insurance Calculator',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: deepBlue,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: deepBlue,
        elevation: 0,
        shadowColor: Colors.black.withOpacity(0.1),
        actions: [
          if (_clientId != null)
            Container(
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryGold, primaryGold.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: primaryGold.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.account_circle, color: Colors.white, size: 24),
                onPressed: () => context.push('/clients/$_clientId?returnRoute=insurance-calculator'),
                tooltip: 'View Client Profile',
                style: IconButton.styleFrom(
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ),
          // WhatsApp share next to profile - only show when client is selected
          if (_clientId != null)
            Container(
              margin: const EdgeInsets.only(right: 12),
              decoration: const BoxDecoration(color: Color(0xFF25D366), shape: BoxShape.circle),
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white, size: 20),
                onPressed: () async {
                  final text = _generateInsuranceSummary(result);
                  await _shareOnWhatsApp(text);
                },
                tooltip: 'Share on WhatsApp',
                style: IconButton.styleFrom(padding: const EdgeInsets.all(10)),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildClientInfo(),
              const SizedBox(height: 16),
              const CalculatorDisclaimer(),
              const SizedBox(height: 24),
              _buildInputSection(),
              const SizedBox(height: 24),
              _buildResultsSection(result),
              const SizedBox(height: 24),
              _buildCoverageGapsSection(result),
              const SizedBox(height: 24),
              _buildWellnessScoreSection(result),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      floatingActionButton: _clientId != null
          ? FloatingActionButton.extended(
              onPressed: _isSaving ? null : () => _saveResults(result),
              backgroundColor: successGreen,
              foregroundColor: Colors.white,
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.save),
              label: Text(_isSaving ? 'Saving...' : 'Save Analysis'),
            )
          : null,
    );
  }

  Widget _buildClientInfo() {
    if (_selectedClient == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: warningOrange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: warningOrange.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: warningOrange,
                borderRadius: BorderRadius.circular(12),
              ),
              child:
                  const Icon(Icons.info_outline, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Text(
                'No client selected. Results will not be saved.',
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
        gradient: LinearGradient(
          colors: [
            successGreen.withOpacity(0.1),
            successGreen.withOpacity(0.05)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: successGreen.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: successGreen,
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
                      fontSize: 14,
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

  Widget _buildInputSection() {
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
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
                    child: const Icon(Icons.edit, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Financial Information',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: deepBlue,
                    ),
                  ),
                ],
              ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _CompactFieldWithToggle(
                  label: 'Annual Income',
                  controller: _annualIncomeCtrl,
                  fieldName: 'annualIncome',
                  currentMode: _fieldModes['annualIncome'] ?? 'yearly',
                  onModeChanged: (mode) => setState(() => _fieldModes['annualIncome'] = mode),
                  icon: Icons.account_balance_wallet,
                  hint: 'e.g., 12,00,000',
                  onChanged: () => setState(() {}),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildInputField(
                  controller: _yearsToRetirementCtrl,
                  label: 'Years to Retirement',
                  hint: 'e.g., 30',
                  icon: Icons.calendar_today,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _CompactFieldWithToggle(
                  label: 'Total Loans',
                  controller: _totalLoansCtrl,
                  fieldName: 'totalLoans',
                  currentMode: _fieldModes['totalLoans'] ?? 'yearly',
                  onModeChanged: (mode) => setState(() => _fieldModes['totalLoans'] = mode),
                  icon: Icons.credit_card,
                  hint: 'e.g., 50,00,000',
                  onChanged: () => setState(() {}),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _CompactFieldWithToggle(
                  label: 'Existing Investments',
                  controller: _existingInvestmentsCtrl,
                  fieldName: 'existingInvestments',
                  currentMode: _fieldModes['existingInvestments'] ?? 'yearly',
                  onModeChanged: (mode) => setState(() => _fieldModes['existingInvestments'] = mode),
                  icon: Icons.trending_up,
                  hint: 'e.g., 20,00,000',
                  onChanged: () => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  controller: _dependantsCtrl,
                  label: 'Number of Dependants',
                  hint: 'e.g., 3',
                  icon: Icons.family_restroom,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _CompactFieldWithToggle(
                  label: 'Existing Life Cover',
                  controller: _existingLifeCoverCtrl,
                  fieldName: 'existingLifeCover',
                  currentMode: _fieldModes['existingLifeCover'] ?? 'yearly',
                  onModeChanged: (mode) => setState(() => _fieldModes['existingLifeCover'] = mode),
                  icon: Icons.shield_outlined,
                  hint: 'e.g., 1,00,00,000',
                  onChanged: () => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _CompactFieldWithToggle(
            label: 'Existing Medical Cover',
            controller: _existingMedicalCoverCtrl,
            fieldName: 'existingMedicalCover',
            currentMode: _fieldModes['existingMedicalCover'] ?? 'yearly',
            onModeChanged: (mode) => setState(() => _fieldModes['existingMedicalCover'] = mode),
            icon: Icons.local_hospital,
            hint: 'e.g., 5,00,000',
            onChanged: () => setState(() {}),
          ),
        ],
          ),
        ),
        const GoalImportanceInfoIcon(toolName: 'insurance'),
      ],
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool isCurrency = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: deepBlue,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType ?? TextInputType.number,
          inputFormatters: isCurrency 
              ? [IndianCurrencyFormatter()]
              : [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: primaryGold),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: subtleGrey.withOpacity(0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: subtleGrey.withOpacity(0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: primaryGold, width: 2),
            ),
            filled: true,
            fillColor: softWhite,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          onChanged: (value) => setState(() {}),
        ),
      ],
    );
  }

  Widget _buildResultsSection(InsuranceResult result) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [deepBlue, deepBlue.withOpacity(0.9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: deepBlue.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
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
                child:
                    const Icon(Icons.calculate, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Text(
                  'Coverage Recommendations',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              Tooltip(
                message: 'Share on WhatsApp',
                child: IconButton(
                  onPressed: () async {
                    final text = _generateInsuranceSummary(result);
                    await _shareOnWhatsApp(text);
                  },
                  icon: const Icon(Icons.send, color: Colors.white, size: 24),
                ),
              ),
              IconButton(
                onPressed: () => _printResults(result),
                icon: const Icon(Icons.print, color: Colors.white, size: 24),
                tooltip: 'Print Results',
              ),
              IconButton(
                onPressed: () => _downloadPDF(result),
                icon: const Icon(Icons.download, color: Colors.white, size: 24),
                tooltip: 'Download PDF',
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildResultCard(
                  'Human Life Value',
                  _formatCurrency(result.recommendedLifeCover),
                  Icons.security,
                  primaryGold,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildResultCard(
                  'MediClaim Need',
                  _formatCurrency(result.recommendedMedicalCover),
                  Icons.local_hospital,
                  successGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCoverageGapsSection(InsuranceResult result) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: warningOrange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.warning_amber_rounded,
                    color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              const Text(
                'Coverage Gap Analysis',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: deepBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildGapCard(
            'Life Insurance Gap',
            result.lifeCoverGap,
            result.lifeCoverStatus,
            Icons.shield,
          ),
          const SizedBox(height: 16),
          _buildGapCard(
            'Medical Insurance Gap',
            result.medicalCoverGap,
            result.medicalCoverStatus,
            Icons.medical_services,
          ),
        ],
      ),
    );
  }

  Widget _buildGapCard(
      String title, double gap, String status, IconData icon) {
    final color = _getStatusColor(status);
    final statusLabel = _getStatusLabel(status);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatCurrency(gap),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              statusLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWellnessScoreSection(InsuranceResult result) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            successGreen.withOpacity(0.1),
            successGreen.withOpacity(0.05)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: successGreen.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: successGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.favorite, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              const Text(
                'Financial Wellness Score',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: deepBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 150,
            width: 150,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 150,
                  width: 150,
                  child: CircularProgressIndicator(
                    value: result.financialWellnessScore / 100,
                    strokeWidth: 12,
                    backgroundColor: subtleGrey.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      result.financialWellnessScore >= 70
                          ? successGreen
                          : result.financialWellnessScore >= 40
                              ? warningOrange
                              : errorRed,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${result.financialWellnessScore.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: deepBlue,
                      ),
                    ),
                    Text(
                      result.financialWellnessScore >= 70
                          ? 'Excellent'
                          : result.financialWellnessScore >= 40
                              ? 'Good'
                              : 'Needs Improvement',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: subtleGrey,
                      ),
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
}

// Compact field widget with Y/M toggle on the right
class _CompactFieldWithToggle extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String fieldName;
  final String currentMode;
  final Function(String) onModeChanged;
  final VoidCallback? onChanged;
  final IconData icon;
  final String hint;

  const _CompactFieldWithToggle({
    required this.label,
    required this.controller,
    required this.fieldName,
    required this.currentMode,
    required this.onModeChanged,
    required this.icon,
    required this.hint,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: deepBlue,
          ),
        ),
        const SizedBox(height: 8),
        MoneyFieldWithText(
          controller: controller,
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [IndianCurrencyFormatter()],
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(icon, color: primaryGold, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: subtleGrey.withOpacity(0.3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: subtleGrey.withOpacity(0.3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: primaryGold, width: 2),
              ),
              filled: true,
              fillColor: softWhite,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            onChanged: (value) => onChanged?.call(),
          ),
        ),
      ],
    );
  }

}











