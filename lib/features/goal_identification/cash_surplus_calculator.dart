import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
// import 'package:flutter_animate/flutter_animate.dart';
import 'cash_surplus_calculator/models.dart';
import 'cash_surplus_calculator/calculator_service.dart';
import 'shared/calculator_widgets.dart';
import '../../shared/section_card.dart';
import '../../shared/widgets/dynamic_number_highlight.dart';
import '../../shared/widgets/info_accordion.dart';
import '../../shared/indian_currency_utils.dart';
import '../../shared/indian_currency_formatter.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/print_service.dart';
import '../../services/goal_calculator_pdf_service.dart';
import '../../widgets/calculator_disclaimer.dart';
import '../../widgets/goal_importance_info_icon.dart';
import 'package:url_launcher/url_launcher.dart';

// Premium color palette
const Color primaryGold = Color(0xFFD4AF37);
const Color deepBlue = Color(0xFF1E3A8A);
const Color softWhite = Color(0xFFF8FAFC);
const Color subtleGrey = Color(0xFF64748B);
const Color successGreen = Color(0xFF10B981);
const Color warningOrange = Color(0xFFF59E0B);
const Color errorRed = Color(0xFFEF4444);
const Color cashTeal = Color(0xFF14B8A6);

class CashSurplusCalculatorScreen extends ConsumerStatefulWidget {
  final String? clientId;
  
  const CashSurplusCalculatorScreen({super.key, this.clientId});

  @override
  ConsumerState<CashSurplusCalculatorScreen> createState() => _CashSurplusCalculatorScreenState();
}

class _CashSurplusCalculatorScreenState extends ConsumerState<CashSurplusCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  final _resultsScrollController = ScrollController();
  bool _isSaving = false;
  String? _clientId;
  Client? _selectedClient;
  
  // Insurance Section Controllers
  final _lifeInsuranceCtrl = TextEditingController();
  final _healthInsuranceCtrl = TextEditingController();
  final _generalInsuranceCtrl = TextEditingController();
  
  // Investments Section Controllers
  final _sipCtrl = TextEditingController();
  final _rdCtrl = TextEditingController();
  final _pfCtrl = TextEditingController();
  final _otherInvestmentsCtrl = TextEditingController();
  
  // Loans & EMIs Section Controllers
  final _homeEmiCtrl = TextEditingController();
  final _vehicleEmiCtrl = TextEditingController();
  final _otherLoanCtrl = TextEditingController();
  
  // Others Section Controllers - Essentials
  final _rationCtrl = TextEditingController();
  final _lpgCtrl = TextEditingController();
  final _travellingEssentialsCtrl = TextEditingController();
  final _petrolCtrl = TextEditingController();
  
  // Others Section Controllers - Education
  final _schoolFeesCtrl = TextEditingController();
  final _classesFeesCtrl = TextEditingController();
  final _foodEducationCtrl = TextEditingController();
  final _travelEducationCtrl = TextEditingController();
  
  // Others Section Controllers - Leisure
  final _foodLeisureCtrl = TextEditingController();
  final _shoppingCtrl = TextEditingController();
  final _moviesOttCtrl = TextEditingController();
  final _entertainmentCtrl = TextEditingController();
  
  // Others Section Controllers - Vacation
  final _travelVacationCtrl = TextEditingController();
  final _othersVacationCtrl = TextEditingController();
  
  // Investment Summary Section Controllers
  final _mutualFundsCtrl = TextEditingController();
  final _stocksCtrl = TextEditingController();
  final _ppfCtrl = TextEditingController();
  final _fdCtrl = TextEditingController();
  
  // Monthly Income Controller
  final _monthlyIncomeCtrl = TextEditingController();
  
  // View mode for surplus section (yearly/monthly)
  String _viewMode = 'yearly';
  
  // Toggle modes for Financial Commitments section
  String _insuranceTotalMode = 'monthly';
  String _investmentTotalMode = 'monthly';
  String _loanEmiMode = 'monthly';
  
  // Individual field modes (monthly/yearly for each field)
  final Map<String, String> _fieldModes = {
    // Insurance fields
    'lifeInsurance': 'monthly',
    'healthInsurance': 'monthly',
    'generalInsurance': 'monthly',
    
    // Investment fields
    'sip': 'monthly',
    'rd': 'monthly',
    'pf': 'monthly',
    'otherInvestments': 'monthly',
    
    // Loan fields
    'homeEmi': 'monthly',
    'vehicleEmi': 'monthly',
    'otherLoan': 'monthly',
    
    // Expense fields
    'ration': 'monthly',
    'lpg': 'monthly',
    'travellingEssentials': 'monthly',
    'petrol': 'monthly',
    'schoolFees': 'monthly',
    'classesFees': 'monthly',
    'foodEducation': 'monthly',
    'travelEducation': 'monthly',
    'foodLeisure': 'monthly',
    'shopping': 'monthly',
    'moviesOtt': 'monthly',
    'entertainment': 'monthly',
    'travelVacation': 'monthly',
    'othersVacation': 'monthly',
    
    // Investment summary fields
    'mutualFunds': 'monthly',
    'stocks': 'monthly',
    'ppf': 'monthly',
    'fd': 'monthly',
  };

  @override
  void initState() {
    super.initState();
    _clientId = widget.clientId;
    _loadClientData();
    
    // Scroll to show the results section after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        // Calculate scroll position to show results section
        final maxScroll = _scrollController.position.maxScrollExtent;
        final targetScroll = maxScroll * 0.4; // Scroll to show results section
        
        _scrollController.animateTo(
          targetScroll,
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    // Dispose all controllers
    _lifeInsuranceCtrl.dispose();
    _healthInsuranceCtrl.dispose();
    _generalInsuranceCtrl.dispose();
    _sipCtrl.dispose();
    _rdCtrl.dispose();
    _pfCtrl.dispose();
    _otherInvestmentsCtrl.dispose();
    _homeEmiCtrl.dispose();
    _vehicleEmiCtrl.dispose();
    _otherLoanCtrl.dispose();
    _rationCtrl.dispose();
    _lpgCtrl.dispose();
    _travellingEssentialsCtrl.dispose();
    _petrolCtrl.dispose();
    _schoolFeesCtrl.dispose();
    _classesFeesCtrl.dispose();
    _foodEducationCtrl.dispose();
    _travelEducationCtrl.dispose();
    _foodLeisureCtrl.dispose();
    _shoppingCtrl.dispose();
    _moviesOttCtrl.dispose();
    _entertainmentCtrl.dispose();
    _travelVacationCtrl.dispose();
    _othersVacationCtrl.dispose();
    _mutualFundsCtrl.dispose();
    _stocksCtrl.dispose();
    _ppfCtrl.dispose();
    _fdCtrl.dispose();
    _monthlyIncomeCtrl.dispose();
    _scrollController.dispose();
    _resultsScrollController.dispose();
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
        });
        
        // Load client data into relevant fields if available
        if (client.sipAmount != null && client.sipAmount! > 0) {
          _sipCtrl.text = client.sipAmount.toString();
        }
        
        if (client.aum != null && client.aum! > 0) {
          // Distribute AUM across investment summary
          final double totalAum = client.aum!.toDouble();
          _mutualFundsCtrl.text = (totalAum * 0.4).toString();
          _stocksCtrl.text = (totalAum * 0.3).toString();
          _ppfCtrl.text = (totalAum * 0.2).toString();
          _fdCtrl.text = (totalAum * 0.1).toString();
        }
        
        // Load other financial data if available in client profile
        // You can add more fields here based on your client data structure
        if (client.phone != null) {
          // Example: Load phone-related data if needed
        }
      }
    } catch (e) {
      debugPrint('Error loading client data: $e');
    }
  }

  double _parseDouble(TextEditingController controller) {
    return double.tryParse(controller.text.replaceAll(',', '').trim()) ?? 0;
  }

  CashSurplusInputs _getInputs() {
    // Helper function to convert values based on individual field mode
    double _convertValue(double value, String fieldName) {
      final mode = _fieldModes[fieldName] ?? 'monthly';
      if (mode == 'yearly') {
        return value / 12; // Convert yearly to monthly for calculation
      }
      return value; // Already monthly
    }

    return CashSurplusInputs(
      // Insurance - convert based on individual field modes
      lifeInsurance: _convertValue(_parseDouble(_lifeInsuranceCtrl), 'lifeInsurance'),
      healthInsurance: _convertValue(_parseDouble(_healthInsuranceCtrl), 'healthInsurance'),
      generalInsurance: _convertValue(_parseDouble(_generalInsuranceCtrl), 'generalInsurance'),
      
      // Investments - convert based on individual field modes
      sip: _convertValue(_parseDouble(_sipCtrl), 'sip'),
      rd: _convertValue(_parseDouble(_rdCtrl), 'rd'),
      pf: _convertValue(_parseDouble(_pfCtrl), 'pf'),
      otherInvestments: _convertValue(_parseDouble(_otherInvestmentsCtrl), 'otherInvestments'),
      
      // Loans & EMIs - convert based on individual field modes
      homeEmi: _convertValue(_parseDouble(_homeEmiCtrl), 'homeEmi'),
      vehicleEmi: _convertValue(_parseDouble(_vehicleEmiCtrl), 'vehicleEmi'),
      otherLoan: _convertValue(_parseDouble(_otherLoanCtrl), 'otherLoan'),
      
      // Others - Essentials - convert based on individual field modes
      ration: _convertValue(_parseDouble(_rationCtrl), 'ration'),
      lpg: _convertValue(_parseDouble(_lpgCtrl), 'lpg'),
      travellingEssentials: _convertValue(_parseDouble(_travellingEssentialsCtrl), 'travellingEssentials'),
      petrol: _convertValue(_parseDouble(_petrolCtrl), 'petrol'),
      
      // Others - Education - convert based on individual field modes
      schoolFees: _convertValue(_parseDouble(_schoolFeesCtrl), 'schoolFees'),
      classesFees: _convertValue(_parseDouble(_classesFeesCtrl), 'classesFees'),
      foodEducation: _convertValue(_parseDouble(_foodEducationCtrl), 'foodEducation'),
      travelEducation: _convertValue(_parseDouble(_travelEducationCtrl), 'travelEducation'),
      
      // Others - Leisure - convert based on individual field modes
      foodLeisure: _convertValue(_parseDouble(_foodLeisureCtrl), 'foodLeisure'),
      shopping: _convertValue(_parseDouble(_shoppingCtrl), 'shopping'),
      moviesOtt: _convertValue(_parseDouble(_moviesOttCtrl), 'moviesOtt'),
      entertainment: _convertValue(_parseDouble(_entertainmentCtrl), 'entertainment'),
      
      // Others - Vacation - convert based on individual field modes
      travelVacation: _convertValue(_parseDouble(_travelVacationCtrl), 'travelVacation'),
      othersVacation: _convertValue(_parseDouble(_othersVacationCtrl), 'othersVacation'),
      
      // Investment Summary - convert based on individual field modes
      mutualFunds: _convertValue(_parseDouble(_mutualFundsCtrl), 'mutualFunds'),
      stocks: _convertValue(_parseDouble(_stocksCtrl), 'stocks'),
      ppf: _convertValue(_parseDouble(_ppfCtrl), 'ppf'),
      fd: _convertValue(_parseDouble(_fdCtrl), 'fd'),
      
      // Monthly Income - always monthly
      monthlyIncome: _parseDouble(_monthlyIncomeCtrl),
      
      // Field modes
      fieldModes: Map<String, String>.from(_fieldModes),
    );
  }

  CashSurplusResult _compute() {
    final service = CashSurplusCalculatorService();
    return service.compute(_getInputs());
  }

  Future<void> _showSaveConfirmation(CashSurplusResult result) async {
    final clientName = _selectedClient?.name ?? 'this client';
    
    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Analysis'),
        content: Text('Do you want to save this analysis to $clientName\'s profile?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              foregroundColor: Colors.white,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    
    if (shouldSave == true) {
      await _saveResults(result);
    }
  }

  String _generateCashSurplusSummary(CashSurplusResult result) {
    return '''💰 CASH SURPLUS CALCULATOR

📊 CASH SURPLUS ANALYSIS:

📊 MONTHLY CASH FLOW SUMMARY:
• Total Monthly Outflow: ₹${_formatCurrency(result.monthlyOutflow)}
• Total Others Expenses: ₹${_formatCurrency(result.totalOthers)}
• Monthly Cash Surplus: ₹${_formatCurrency(result.monthlySurplus)}

🏦 INSURANCE & COMMITMENTS:
• Total Insurance Premiums: ₹${_formatCurrency(result.totalInsurance)}
• Total Investment Commitments: ₹${_formatCurrency(result.totalInvestments)}
• Total Loan & EMI Obligations: ₹${_formatCurrency(result.totalLoansEmi)}

🎯 LIFESTYLE EXPENSES BREAKDOWN:
• Essentials (Ration, LPG, Travelling, Petrol): ₹${_formatCurrency(result.essentialsTotal)}
• Education (School, Classes, Food, Travel): ₹${_formatCurrency(result.educationTotal)}
• Leisure (Food, Shopping, Movies/OTT, Entertainment): ₹${_formatCurrency(result.leisureTotal)}
• Vacation (Travel, Others): ₹${_formatCurrency(result.vacationTotal)}
• Total Lifestyle Expenses: ₹${_formatCurrency(result.lifestyleExpenses)}

📈 INVESTMENT ANALYSIS:
• Monthly Investment Allocation: ₹${_formatCurrency(result.monthlyInvestmentAllocation)}
• Yearly Investment Capacity: ₹${_formatCurrency(result.yearlyInvestmentAllocation)}
• Total Investment Summary: ₹${_formatCurrency(result.totalInvestmentSummary)}

💡 ANALYSIS INSIGHTS:
• Available for New Investments: ₹${_formatCurrency(result.monthlySurplus)}
• Total Monthly Commitment: ₹${_formatCurrency(result.totalMonthlyCommitment)}
• Emergency Fund Recommendation: ₹${_formatCurrency(result.totalOthers * 6)}
• Expense to Investment Ratio: ${result.expenseToInvestmentRatio.toStringAsFixed(2)}

${result.monthlySurplus > 0 ? '✅ Positive cash flow - Good capacity for additional investments' : '⚠️ Negative cash flow - Consider optimizing expenses or increasing income'}''';
  }

  String _formatCurrency(double amount) {
    if (amount >= 10000000) {
      return '${(amount / 10000000).toStringAsFixed(2)} Cr';
    } else if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(2)} L';
    } else {
      // Use Indian comma system (no K suffix)
      return IndianCurrencyUtils.formatNumberFull(amount);
    }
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

  Future<void> _downloadPDF(CashSurplusResult result) async {
    try {
      final clientName = _selectedClient?.name ?? 'General Client';
      
      final inputs = {
        'Monthly Income': _formatCurrency(double.tryParse(_monthlyIncomeCtrl.text) ?? 0),
        'Life Insurance': _formatCurrency(double.tryParse(_lifeInsuranceCtrl.text) ?? 0),
        'Health Insurance': _formatCurrency(double.tryParse(_healthInsuranceCtrl.text) ?? 0),
        'General Insurance': _formatCurrency(double.tryParse(_generalInsuranceCtrl.text) ?? 0),
        'SIP': _formatCurrency(double.tryParse(_sipCtrl.text) ?? 0),
        'Recurring Deposit': _formatCurrency(double.tryParse(_rdCtrl.text) ?? 0),
        'Provident Fund': _formatCurrency(double.tryParse(_pfCtrl.text) ?? 0),
        'Other Investments': _formatCurrency(double.tryParse(_otherInvestmentsCtrl.text) ?? 0),
        'Home Loan EMI': _formatCurrency(double.tryParse(_homeEmiCtrl.text) ?? 0),
        'Vehicle Loan EMI': _formatCurrency(double.tryParse(_vehicleEmiCtrl.text) ?? 0),
        'Other Loans': _formatCurrency(double.tryParse(_otherLoanCtrl.text) ?? 0),
      };

      final results = {
        'Monthly Surplus': _formatCurrency(result.monthlySurplus),
        'Yearly Surplus': _formatCurrency(result.yearlySurplus),
        'Cash Flow Status': result.monthlySurplus > 0 ? 'Positive' : 'Negative',
        'Monthly Expenses': _formatCurrency((double.tryParse(_monthlyIncomeCtrl.text) ?? 0) - result.monthlySurplus),
      };

      final recommendations = result.monthlySurplus > 0
          ? 'You have a positive cash flow of ${_formatCurrency(result.monthlySurplus)} per month. Consider investing this surplus in SIPs or other investment vehicles to build wealth over time.'
          : 'You have a negative cash flow of ${_formatCurrency(result.monthlySurplus.abs())} per month. Review your expenses and consider reducing discretionary spending or increasing income to achieve positive cash flow.';

      await GoalCalculatorPdfService.downloadGoalCalculatorPDF(
        calculatorType: 'Cash Surplus Calculator',
        clientName: clientName,
        inputs: inputs,
        results: results,
        additionalData: null,
        description: 'Comprehensive cash flow analysis showing monthly and yearly surplus calculations based on income, expenses, investments, and loan EMIs. This calculator helps identify available funds for investment.',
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

  Future<void> _printResults(CashSurplusResult result) async {
    try {
      final clientName = _selectedClient?.name ?? 'General Client';
      
      final inputs = {
        'Life Insurance': _formatCurrency(double.tryParse(_lifeInsuranceCtrl.text) ?? 0),
        'Health Insurance': _formatCurrency(double.tryParse(_healthInsuranceCtrl.text) ?? 0),
        'General Insurance': _formatCurrency(double.tryParse(_generalInsuranceCtrl.text) ?? 0),
        'SIP': _formatCurrency(double.tryParse(_sipCtrl.text) ?? 0),
        'Recurring Deposit': _formatCurrency(double.tryParse(_rdCtrl.text) ?? 0),
        'Provident Fund': _formatCurrency(double.tryParse(_pfCtrl.text) ?? 0),
        'Other Investments': _formatCurrency(double.tryParse(_otherInvestmentsCtrl.text) ?? 0),
        'Home Loan EMI': _formatCurrency(double.tryParse(_homeEmiCtrl.text) ?? 0),
        'Vehicle Loan EMI': _formatCurrency(double.tryParse(_vehicleEmiCtrl.text) ?? 0),
        'Other Loans': _formatCurrency(double.tryParse(_otherLoanCtrl.text) ?? 0),
        'Monthly Income': _formatCurrency(double.tryParse(_monthlyIncomeCtrl.text) ?? 0),
      };

      final results = {
        'Monthly Surplus': _formatCurrency(result.monthlySurplus),
        'Yearly Surplus': _formatCurrency(result.yearlySurplus),
        'Cash Flow Status': result.monthlySurplus > 0 ? 'Positive' : 'Negative',
      };

      await PrintService.printCalculatorResults(
        title: 'Cash Surplus Calculator',
        clientName: clientName,
        inputs: inputs,
        results: results,
        additionalData: null,
        description: 'Comprehensive cash flow analysis showing monthly and yearly surplus calculations based on income, expenses, investments, and loan EMIs.',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cash surplus calculation results printed successfully!'),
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

  Future<void> _saveResults(CashSurplusResult result) async {
    if (_clientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a client to save results')),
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
        type: ToolType.cashSurplus,
        date: now,
        notes: _generateCashSurplusSummary(result),
        results: result.toJson(),
      );
      
      await supabaseService.addUsedTool(_clientId!, usedTool);
      ref.invalidate(clientUsedToolsProvider(_clientId!));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cash surplus analysis saved successfully')),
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

  @override
  Widget build(BuildContext context) {
    final result = _compute();
    
    return Scaffold(
      backgroundColor: softWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: deepBlue),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Back',
        ),
        title: const Text(
          'Cash Surplus Calculator',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: deepBlue,
          ),
        ),
        centerTitle: false,
        actions: [
          if (_clientId != null) ...[
            Container(
              margin: const EdgeInsets.only(right: 8),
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
                onPressed: () => context.push('/clients/$_clientId?returnRoute=cash-surplus-calculator'),
                tooltip: 'View Client Profile',
                style: IconButton.styleFrom(
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ),
            // WhatsApp share next to client profile
            Container(
              margin: const EdgeInsets.only(right: 8),
              decoration: const BoxDecoration(
                color: Color(0xFF25D366), // WhatsApp green
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white, size: 20),
                onPressed: () async {
                  final summary = _generateCashSurplusSummary(result);
                  await _shareOnWhatsApp(summary);
                },
                tooltip: 'Share on WhatsApp',
                style: IconButton.styleFrom(padding: const EdgeInsets.all(10)),
              ),
            ),
            Container(
              margin: const EdgeInsets.only(right: 16),
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : () => _showSaveConfirmation(result),
                style: ElevatedButton.styleFrom(
                  backgroundColor: successGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                icon: _isSaving 
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.check, size: 18),
                label: Text(_isSaving ? 'Saving...' : 'Save Analysis'),
              ),
            ),
          ],
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 1200;
          
          if (isWide) {
            return _buildWideLayout(result);
          } else {
            return _buildNarrowLayout(result);
          }
        },
      ),
    );
  }

  Widget _buildWideLayout(CashSurplusResult result) {
    return Column(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left side - Inputs (2/3 width)
              Expanded(
                flex: 2,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Form(
                    key: _formKey,
                    child: Stack(
                      children: [
                        Column(
                          children: [
                            _buildInfinityHeader(),
                            const SizedBox(height: 16),
                            const CalculatorDisclaimer(),
                            const SizedBox(height: 24),
                            _buildClientHeader(),
                            const SizedBox(height: 24),
                            _buildInputSections(),
                          ],
                        ),
                        const GoalImportanceInfoIcon(toolName: 'cash_surplus'),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // Right side - Results Section (1/3 width)
              Expanded(
                flex: 1,
                child: SingleChildScrollView(
                  controller: _resultsScrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: _buildResultsSection(result),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNarrowLayout(CashSurplusResult result) {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Stack(
          children: [
            Column(
              children: [
                _buildInfinityHeader(),
                const SizedBox(height: 16),
                const CalculatorDisclaimer(),
                const SizedBox(height: 16),
                _buildClientHeader(),
                const SizedBox(height: 24),
                _buildResultsSection(result),
                const SizedBox(height: 24),
                _buildInputSections(),
              ],
            ),
            const GoalImportanceInfoIcon(toolName: 'cash_surplus'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfinityHeader() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [deepBlue.withOpacity(0.1), cashTeal.withOpacity(0.1)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: deepBlue.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: deepBlue.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.all_inclusive,
            color: deepBlue.withOpacity(0.8),
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            'INFINITY',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: deepBlue.withOpacity(0.8),
              letterSpacing: 2.0,
            ),
          ),
        ],
      ),
    );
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
              color: cashTeal,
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
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: successGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.account_balance_wallet,
              color: Colors.white,
              size: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsSection(CashSurplusResult result) {
    return Column(
      children: [
        // Cash Surplus Value - Dynamic Highlight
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
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cashTeal,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'Cash Surplus Analysis',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: deepBlue,
                      ),
                    ),
                  ),
                  Tooltip(
                    message: 'Share on WhatsApp',
                    child: IconButton(
                      onPressed: () async {
                        final text = _generateCashSurplusSummary(result);
                        await _shareOnWhatsApp(text);
                      },
                      icon: const Icon(Icons.send, color: deepBlue, size: 24),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _printResults(result),
                    icon: const Icon(Icons.print, color: deepBlue, size: 24),
                    tooltip: 'Print Results',
                  ),
                  IconButton(
                    onPressed: () => _downloadPDF(result),
                    icon: const Icon(Icons.download, color: deepBlue, size: 24),
                    tooltip: 'Download PDF',
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Expense and Income Display
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey.shade200,
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Small Toggle for Monthly/Yearly
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.grey.shade300, width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildSmallToggleButton('Monthly', 'monthly'),
                              _buildSmallToggleButton('Yearly', 'yearly'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Surplus Display - Centered
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: (result.monthlySurplus > 0 ? successGreen : errorRed).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: (result.monthlySurplus > 0 ? successGreen : errorRed).withOpacity(0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              result.monthlySurplus > 0 ? Icons.add_circle : Icons.remove_circle,
                              color: result.monthlySurplus > 0 ? successGreen : errorRed,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Surplus: ',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            Text(
                              CurrencyFormatter.formatIndian(
                                _viewMode == 'monthly' 
                                  ? result.monthlySurplus
                                  : result.yearlySurplus
                              ),
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: result.monthlySurplus > 0 ? successGreen : errorRed,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Income and Expense Display - Side by Side
                    Row(
                      children: [
                        // Income Display
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: successGreen.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Icon(
                                  Icons.arrow_upward,
                                  color: successGreen,
                                  size: 14,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Income',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      CurrencyFormatter.formatIndian(
                                        _viewMode == 'monthly' 
                                          ? (result.monthlyOutflow + result.monthlySurplus)
                                          : (result.yearlyOutflow + result.yearlySurplus)
                                      ),
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: successGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Expense Display
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: errorRed.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Icon(
                                  Icons.arrow_downward,
                                  color: errorRed,
                                  size: 14,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Expense',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      CurrencyFormatter.formatIndian(
                                        _viewMode == 'monthly' 
                                          ? result.monthlyOutflow
                                          : result.yearlyOutflow
                                      ),
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: errorRed,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        
        // Accordion Layout for Detailed Analysis
        InfoAccordion(
          scrollController: _resultsScrollController,
          sections: [
            AccordionSection(
              title: 'Expense Bifurcations',
              subtitle: 'Monthly recurring and one-time expenses breakdown',
              icon: Icons.receipt_long,
              accentColor: result.monthlySurplus > 0 ? successGreen : errorRed,
              content: _buildExpenseBifurcations(),
            ),
            AccordionSection(
              title: 'Lifestyle Expenses',
              subtitle: 'Breakdown of Daily Expenses',
              icon: Icons.shopping_cart,
              accentColor: warningOrange,
              content: _buildLifestyleExpenses(result),
            ),
            AccordionSection(
              title: 'Financial Commitments',
              subtitle: 'Insurance, Loans & EMIs',
              icon: Icons.account_balance,
              accentColor: cashTeal,
              content: _buildFinancialCommitments(result),
            ),
          ],
        ),
      ],
    );
  }

  // Calculate monthly recurring expenses (only expenses with values and month toggle on)
  double _calculateMonthlyRecurringExpenses() {
    double total = 0.0;
    
    // Helper to check if field has value and is in monthly mode
    double _getMonthlyValue(TextEditingController controller, String fieldName) {
      final text = controller.text.trim();
      if (text.isEmpty) return 0; // No value entered
      
      // Parse value, handling Indian currency formatting
      final cleanText = text.replaceAll(',', '').replaceAll('₹', '').replaceAll(' ', '').trim();
      final value = double.tryParse(cleanText) ?? 0;
      if (value == 0) return 0; // No valid value
      
      final mode = _fieldModes[fieldName] ?? 'monthly';
      if (mode != 'monthly') return 0; // Not in monthly mode
      
      return value; // Return monthly value
    }
    
    // Insurance (expenses)
    total += _getMonthlyValue(_lifeInsuranceCtrl, 'lifeInsurance');
    total += _getMonthlyValue(_healthInsuranceCtrl, 'healthInsurance');
    total += _getMonthlyValue(_generalInsuranceCtrl, 'generalInsurance');
    
    // Loans & EMIs (expenses)
    total += _getMonthlyValue(_homeEmiCtrl, 'homeEmi');
    total += _getMonthlyValue(_vehicleEmiCtrl, 'vehicleEmi');
    total += _getMonthlyValue(_otherLoanCtrl, 'otherLoan');
    
    // Essentials
    total += _getMonthlyValue(_rationCtrl, 'ration');
    total += _getMonthlyValue(_lpgCtrl, 'lpg');
    total += _getMonthlyValue(_travellingEssentialsCtrl, 'travellingEssentials');
    total += _getMonthlyValue(_petrolCtrl, 'petrol');
    
    // Education
    total += _getMonthlyValue(_schoolFeesCtrl, 'schoolFees');
    total += _getMonthlyValue(_classesFeesCtrl, 'classesFees');
    total += _getMonthlyValue(_foodEducationCtrl, 'foodEducation');
    total += _getMonthlyValue(_travelEducationCtrl, 'travelEducation');
    
    // Leisure
    total += _getMonthlyValue(_foodLeisureCtrl, 'foodLeisure');
    total += _getMonthlyValue(_shoppingCtrl, 'shopping');
    total += _getMonthlyValue(_moviesOttCtrl, 'moviesOtt');
    total += _getMonthlyValue(_entertainmentCtrl, 'entertainment');
    
    // Vacation
    total += _getMonthlyValue(_travelVacationCtrl, 'travelVacation');
    total += _getMonthlyValue(_othersVacationCtrl, 'othersVacation');
    
    return total;
  }

  Widget _buildMonthlyRecurringExpenses() {
    final monthlyRecurringTotal = _calculateMonthlyRecurringExpenses();
    
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: QuickStatsCard(
            label: 'Total Monthly Recurring Expenses',
            value: CurrencyFormatter.formatIndian(monthlyRecurringTotal),
            icon: Icons.receipt_long,
            color: warningOrange,
            isHighlighted: true,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'This includes only expenses with values entered and month toggle enabled.',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // Calculate one-time expenses (only expenses with values and yearly toggle on)
  double _calculateOneTimeExpenses() {
    double total = 0.0;
    
    // Helper to check if field has value and is in yearly mode
    double _getYearlyValue(TextEditingController controller, String fieldName) {
      final text = controller.text.trim();
      if (text.isEmpty) return 0; // No value entered
      
      // Parse value, handling Indian currency formatting
      final cleanText = text.replaceAll(',', '').replaceAll('₹', '').replaceAll(' ', '').trim();
      final value = double.tryParse(cleanText) ?? 0;
      if (value == 0) return 0; // No valid value
      
      final mode = _fieldModes[fieldName] ?? 'monthly';
      if (mode != 'yearly') return 0; // Not in yearly mode
      
      return value; // Return yearly value (one-time expense)
    }
    
    // Insurance (expenses)
    total += _getYearlyValue(_lifeInsuranceCtrl, 'lifeInsurance');
    total += _getYearlyValue(_healthInsuranceCtrl, 'healthInsurance');
    total += _getYearlyValue(_generalInsuranceCtrl, 'generalInsurance');
    
    // Loans & EMIs (expenses)
    total += _getYearlyValue(_homeEmiCtrl, 'homeEmi');
    total += _getYearlyValue(_vehicleEmiCtrl, 'vehicleEmi');
    total += _getYearlyValue(_otherLoanCtrl, 'otherLoan');
    
    // Essentials
    total += _getYearlyValue(_rationCtrl, 'ration');
    total += _getYearlyValue(_lpgCtrl, 'lpg');
    total += _getYearlyValue(_travellingEssentialsCtrl, 'travellingEssentials');
    total += _getYearlyValue(_petrolCtrl, 'petrol');
    
    // Education
    total += _getYearlyValue(_schoolFeesCtrl, 'schoolFees');
    total += _getYearlyValue(_classesFeesCtrl, 'classesFees');
    total += _getYearlyValue(_foodEducationCtrl, 'foodEducation');
    total += _getYearlyValue(_travelEducationCtrl, 'travelEducation');
    
    // Leisure
    total += _getYearlyValue(_foodLeisureCtrl, 'foodLeisure');
    total += _getYearlyValue(_shoppingCtrl, 'shopping');
    total += _getYearlyValue(_moviesOttCtrl, 'moviesOtt');
    total += _getYearlyValue(_entertainmentCtrl, 'entertainment');
    
    // Vacation
    total += _getYearlyValue(_travelVacationCtrl, 'travelVacation');
    total += _getYearlyValue(_othersVacationCtrl, 'othersVacation');
    
    return total;
  }

  Widget _buildOneTimeExpenses() {
    final oneTimeTotal = _calculateOneTimeExpenses();
    
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: QuickStatsCard(
            label: 'Total One Time Expenses',
            value: CurrencyFormatter.formatIndian(oneTimeTotal),
            icon: Icons.receipt_long,
            color: primaryGold,
            isHighlighted: true,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'This includes only expenses with values entered and yearly toggle enabled.',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildExpenseBifurcations() {
    final monthlyRecurringTotal = _calculateMonthlyRecurringExpenses();
    final oneTimeTotal = _calculateOneTimeExpenses();
    
    return Column(
      children: [
        // Monthly Recurring Expenses Section
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.blue.shade200,
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.trending_up, color: Colors.blue.shade700, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Monthly Recurring Expenses',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: _buildLargeQuickStatsCard(
                  label: 'Total Monthly Recurring Expenses',
                  value: CurrencyFormatter.formatIndian(monthlyRecurringTotal),
                  icon: Icons.receipt_long,
                  color: warningOrange,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Cumulation of expenses with month toggle',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // One Time Expenses Section
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.amber.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.amber.shade200,
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.pie_chart, color: Colors.amber.shade700, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'One Time Expenses',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.amber.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: _buildLargeQuickStatsCard(
                  label: 'Total One Time Expenses',
                  value: CurrencyFormatter.formatIndian(oneTimeTotal),
                  icon: Icons.receipt_long,
                  color: primaryGold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Cumulation of expenses with yearly toggle',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLargeQuickStatsCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLifestyleExpenses(CashSurplusResult result) {
    // Final Lifestyle Expense = All expenses except education (Essentials + Leisure + Vacation)
    // This is already calculated as lifestyleExpenses in the service
    final finalLifestyleExpense = result.lifestyleExpenses;
    
    return Column(
      children: [
        // Show only one box for Final Lifestyle Expense
        QuickStatsCard(
          label: 'Final Lifestyle Expense',
          value: CurrencyFormatter.formatIndian(finalLifestyleExpense),
          icon: Icons.shopping_cart,
          color: warningOrange,
          isHighlighted: finalLifestyleExpense > 50000,
        ),
      ],
    );
  }

  Widget _buildFinancialCommitments(CashSurplusResult result) {
    // Calculate totals based on toggle modes
    final insuranceTotal = _insuranceTotalMode == 'monthly' 
        ? result.totalInsurance 
        : result.totalInsurance * 12;
    
    final investmentTotal = _investmentTotalMode == 'monthly'
        ? result.totalInvestments
        : result.totalInvestments * 12;
    
    final loanEmiTotal = _loanEmiMode == 'monthly'
        ? result.totalLoansEmi
        : result.totalLoansEmi * 12;
    
    return Column(
      children: [
        _buildTotalWithToggle(
          label: 'Insurance total',
          value: insuranceTotal,
          icon: Icons.security,
          color: cashTeal,
          currentMode: _insuranceTotalMode,
          onModeChanged: (mode) => setState(() => _insuranceTotalMode = mode),
        ),
        const SizedBox(height: 8),
        _buildTotalWithToggle(
          label: 'Investment total',
          value: investmentTotal,
          icon: Icons.trending_up,
          color: primaryGold,
          currentMode: _investmentTotalMode,
          onModeChanged: (mode) => setState(() => _investmentTotalMode = mode),
        ),
        const SizedBox(height: 8),
        _buildTotalWithToggle(
          label: 'Loan EMI',
          value: loanEmiTotal,
          icon: Icons.credit_card,
          color: errorRed,
          currentMode: _loanEmiMode,
          onModeChanged: (mode) => setState(() => _loanEmiMode = mode),
        ),
      ],
    );
  }

  Widget _buildTotalWithToggle({
    required String label,
    required double value,
    required IconData icon,
    required Color color,
    required String currentMode,
    required Function(String) onModeChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              color: color,
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  CurrencyFormatter.formatIndian(value),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          // Y/M Toggle buttons
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildFinancialToggleButton('Y', 'yearly', currentMode, onModeChanged),
              const SizedBox(height: 2),
              _buildFinancialToggleButton('M', 'monthly', currentMode, onModeChanged),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialToggleButton(
    String label,
    String value,
    String currentMode,
    Function(String) onModeChanged,
  ) {
    final isSelected = currentMode == value;
    return GestureDetector(
      onTap: () => onModeChanged(value),
      child: Container(
        width: 24,
        height: 20,
        decoration: BoxDecoration(
          color: isSelected ? primaryGold : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected ? primaryGold : Colors.grey.shade300,
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade600,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernResultCard({
    required String title,
    required String mainValue,
    required List<ResultStat> stats,
  }) {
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
                  color: successGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.analytics, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            mainValue,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: deepBlue,
            ),
          ),
          const SizedBox(height: 20),
          ...stats.map((stat) => _buildStatRow(stat.label, stat.value)),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: subtleGrey,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: deepBlue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallToggleButton(String label, String value) {
    final isSelected = _viewMode == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _viewMode = value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? cashTeal : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  Widget _buildToggleButton(String label, String value) {
    final isSelected = _viewMode == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _viewMode = value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? cashTeal : softWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? cashTeal : subtleGrey.withOpacity(0.3),
            width: 2,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: cashTeal.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ] : [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : deepBlue,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryBreakdown(CashSurplusResult result) {
    final breakdown = _viewMode == 'yearly' 
        ? result.yearlyCategoryBreakdown 
        : result.categoryBreakdown;
    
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
                  color: primaryGold,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.pie_chart, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Text(
                _viewMode == 'yearly' ? 'Yearly Category Breakdown' : 'Monthly Category Breakdown',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: deepBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ...breakdown.entries.map((entry) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: softWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: subtleGrey.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    entry.key,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: deepBlue,
                    ),
                  ),
                  Text(
                    CurrencyFormatter.formatIndian(entry.value),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: deepBlue,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }


  Widget _buildInputSections() {
    return Column(
      children: [
        // Insurance Section
        _buildCollapsibleSection(
          title: 'Insurance',
          subtitle: 'Individual field-level monthly/yearly toggles',
          icon: Icons.security,
          fields: [
            TwoFieldRow(
              leftField: _FieldWithToggle(
                label: 'Life Insurance',
                controller: _lifeInsuranceCtrl,
                fieldName: 'lifeInsurance',
                currentMode: _fieldModes['lifeInsurance'] ?? 'monthly',
                onModeChanged: (mode) => setState(() => _fieldModes['lifeInsurance'] = mode),
                onChanged: () => setState(() {}),
              ),
              rightField: _FieldWithToggle(
                label: 'Health Insurance',
                controller: _healthInsuranceCtrl,
                fieldName: 'healthInsurance',
                currentMode: _fieldModes['healthInsurance'] ?? 'monthly',
                onModeChanged: (mode) => setState(() => _fieldModes['healthInsurance'] = mode),
                onChanged: () => setState(() {}),
              ),
            ),
            const SizedBox(height: 8),
            _FieldWithToggle(
              label: 'General Insurance',
              controller: _generalInsuranceCtrl,
              fieldName: 'generalInsurance',
              currentMode: _fieldModes['generalInsurance'] ?? 'monthly',
              onModeChanged: (mode) => setState(() => _fieldModes['generalInsurance'] = mode),
              onChanged: () => setState(() {}),
            ),
          ],
        ),
        const SizedBox(height: 10),
        
        // Investments Section
        _buildCollapsibleSection(
          title: 'Investments',
          subtitle: 'Individual field-level monthly/yearly toggles',
          icon: Icons.trending_up,
          fields: [
            TwoFieldRow(
              leftField: _FieldWithToggle(
                label: 'SIP',
                controller: _sipCtrl,
                fieldName: 'sip',
                currentMode: _fieldModes['sip'] ?? 'monthly',
                onModeChanged: (mode) => setState(() => _fieldModes['sip'] = mode),
                onChanged: () => setState(() {}),
              ),
              rightField: _FieldWithToggle(
                label: 'RD',
                controller: _rdCtrl,
                fieldName: 'rd',
                currentMode: _fieldModes['rd'] ?? 'monthly',
                onModeChanged: (mode) => setState(() => _fieldModes['rd'] = mode),
                onChanged: () => setState(() {}),
              ),
            ),
            const SizedBox(height: 8),
            TwoFieldRow(
              spacing: 12,
              leftField: _FieldWithToggle(
                label: 'PF',
                controller: _pfCtrl,
                fieldName: 'pf',
                currentMode: _fieldModes['pf'] ?? 'monthly',
                onModeChanged: (mode) => setState(() => _fieldModes['pf'] = mode),
                onChanged: () => setState(() {}),
              ),
              rightField: _FieldWithToggle(
                label: 'Other',
                controller: _otherInvestmentsCtrl,
                fieldName: 'otherInvestments',
                currentMode: _fieldModes['otherInvestments'] ?? 'monthly',
                onModeChanged: (mode) => setState(() => _fieldModes['otherInvestments'] = mode),
                onChanged: () => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        // Loans & EMIs Section
        _buildCollapsibleSection(
          title: 'Loans & EMIs',
          subtitle: 'Individual field-level monthly/yearly toggles',
          icon: Icons.credit_card,
          fields: [
            TwoFieldRow(
              leftField: _FieldWithToggle(
                label: 'Home EMI',
                controller: _homeEmiCtrl,
                fieldName: 'homeEmi',
                currentMode: _fieldModes['homeEmi'] ?? 'monthly',
                onModeChanged: (mode) => setState(() => _fieldModes['homeEmi'] = mode),
                onChanged: () => setState(() {}),
              ),
              rightField: _FieldWithToggle(
                label: 'Vehicle EMI',
                controller: _vehicleEmiCtrl,
                fieldName: 'vehicleEmi',
                currentMode: _fieldModes['vehicleEmi'] ?? 'monthly',
                onModeChanged: (mode) => setState(() => _fieldModes['vehicleEmi'] = mode),
                onChanged: () => setState(() {}),
              ),
            ),
            const SizedBox(height: 16),
            _FieldWithToggle(
              label: 'Other Loan',
              controller: _otherLoanCtrl,
              fieldName: 'otherLoan',
              currentMode: _fieldModes['otherLoan'] ?? 'monthly',
              onModeChanged: (mode) => setState(() => _fieldModes['otherLoan'] = mode),
              onChanged: () => setState(() {}),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        // Others Section
        _buildCollapsibleSection(
          title: 'Others',
          subtitle: 'Individual field-level monthly/yearly toggles',
          icon: Icons.shopping_cart,
          fields: [
            // Essentials Subsection
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(Icons.home, color: Colors.blue.shade700, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'Essentials',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TwoFieldRow(
                    spacing: 12,
                    leftField: _FieldWithToggle(
                      label: 'Ration',
                      controller: _rationCtrl,
                      fieldName: 'ration',
                      currentMode: _fieldModes['ration'] ?? 'monthly',
                      onModeChanged: (mode) => setState(() => _fieldModes['ration'] = mode),
                      onChanged: () => setState(() {}),
                    ),
                    rightField: _FieldWithToggle(
                      label: 'LPG',
                      controller: _lpgCtrl,
                      fieldName: 'lpg',
                      currentMode: _fieldModes['lpg'] ?? 'monthly',
                      onModeChanged: (mode) => setState(() => _fieldModes['lpg'] = mode),
                      onChanged: () => setState(() {}),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TwoFieldRow(
                    spacing: 12,
                    leftField: _FieldWithToggle(
                      label: 'Travelling',
                      controller: _travellingEssentialsCtrl,
                      fieldName: 'travellingEssentials',
                      currentMode: _fieldModes['travellingEssentials'] ?? 'monthly',
                      onModeChanged: (mode) => setState(() => _fieldModes['travellingEssentials'] = mode),
                      onChanged: () => setState(() {}),
                    ),
                    rightField: _FieldWithToggle(
                      label: 'Petrol',
                      controller: _petrolCtrl,
                      fieldName: 'petrol',
                      currentMode: _fieldModes['petrol'] ?? 'monthly',
                      onModeChanged: (mode) => setState(() => _fieldModes['petrol'] = mode),
                      onChanged: () => setState(() {}),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            
            // Education Subsection
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(Icons.school, color: Colors.green.shade700, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'Education',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TwoFieldRow(
                    spacing: 12,
                    leftField: _FieldWithToggle(
                      label: 'School Fees',
                      controller: _schoolFeesCtrl,
                      fieldName: 'schoolFees',
                      currentMode: _fieldModes['schoolFees'] ?? 'monthly',
                      onModeChanged: (mode) => setState(() => _fieldModes['schoolFees'] = mode),
                      onChanged: () => setState(() {}),
                    ),
                    rightField: _FieldWithToggle(
                      label: 'Classes Fees',
                      controller: _classesFeesCtrl,
                      fieldName: 'classesFees',
                      currentMode: _fieldModes['classesFees'] ?? 'monthly',
                      onModeChanged: (mode) => setState(() => _fieldModes['classesFees'] = mode),
                      onChanged: () => setState(() {}),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TwoFieldRow(
                    spacing: 12,
                    leftField: _FieldWithToggle(
                      label: 'Food',
                      controller: _foodEducationCtrl,
                      fieldName: 'foodEducation',
                      currentMode: _fieldModes['foodEducation'] ?? 'monthly',
                      onModeChanged: (mode) => setState(() => _fieldModes['foodEducation'] = mode),
                      onChanged: () => setState(() {}),
                    ),
                    rightField: _FieldWithToggle(
                      label: 'Travel',
                      controller: _travelEducationCtrl,
                      fieldName: 'travelEducation',
                      currentMode: _fieldModes['travelEducation'] ?? 'monthly',
                      onModeChanged: (mode) => setState(() => _fieldModes['travelEducation'] = mode),
                      onChanged: () => setState(() {}),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            
            // Leisure Subsection
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(Icons.movie, color: Colors.orange.shade700, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'Leisure',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.orange.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TwoFieldRow(
                    spacing: 12,
                    leftField: _FieldWithToggle(
                      label: 'Food',
                      controller: _foodLeisureCtrl,
                      fieldName: 'foodLeisure',
                      currentMode: _fieldModes['foodLeisure'] ?? 'monthly',
                      onModeChanged: (mode) => setState(() => _fieldModes['foodLeisure'] = mode),
                      onChanged: () => setState(() {}),
                    ),
                    rightField: _FieldWithToggle(
                      label: 'Shopping',
                      controller: _shoppingCtrl,
                      fieldName: 'shopping',
                      currentMode: _fieldModes['shopping'] ?? 'monthly',
                      onModeChanged: (mode) => setState(() => _fieldModes['shopping'] = mode),
                      onChanged: () => setState(() {}),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TwoFieldRow(
                    spacing: 12,
                    leftField: _FieldWithToggle(
                      label: 'Movies/OTT',
                      controller: _moviesOttCtrl,
                      fieldName: 'moviesOtt',
                      currentMode: _fieldModes['moviesOtt'] ?? 'monthly',
                      onModeChanged: (mode) => setState(() => _fieldModes['moviesOtt'] = mode),
                      onChanged: () => setState(() {}),
                    ),
                    rightField: _FieldWithToggle(
                      label: 'Entertainment',
                      controller: _entertainmentCtrl,
                      fieldName: 'entertainment',
                      currentMode: _fieldModes['entertainment'] ?? 'monthly',
                      onModeChanged: (mode) => setState(() => _fieldModes['entertainment'] = mode),
                      onChanged: () => setState(() {}),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            
            // Vacation Subsection
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.purple.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(Icons.flight, color: Colors.purple.shade700, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'Vacation',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.purple.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TwoFieldRow(
                    spacing: 12,
                    leftField: _FieldWithToggle(
                      label: 'Travel',
                      controller: _travelVacationCtrl,
                      fieldName: 'travelVacation',
                      currentMode: _fieldModes['travelVacation'] ?? 'monthly',
                      onModeChanged: (mode) => setState(() => _fieldModes['travelVacation'] = mode),
                      onChanged: () => setState(() {}),
                    ),
                    rightField: _FieldWithToggle(
                      label: 'Others',
                      controller: _othersVacationCtrl,
                      fieldName: 'othersVacation',
                      currentMode: _fieldModes['othersVacation'] ?? 'monthly',
                      onModeChanged: (mode) => setState(() => _fieldModes['othersVacation'] = mode),
                      onChanged: () => setState(() {}),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        
        // Investment Summary Section
        _buildCollapsibleSection(
          title: 'Investment Summary',
          subtitle: 'Individual field-level monthly/yearly toggles',
          icon: Icons.pie_chart,
          fields: [
            TwoFieldRow(
              leftField: _FieldWithToggle(
                label: 'Mutual Funds',
                controller: _mutualFundsCtrl,
                fieldName: 'mutualFunds',
                currentMode: _fieldModes['mutualFunds'] ?? 'monthly',
                onModeChanged: (mode) => setState(() => _fieldModes['mutualFunds'] = mode),
                onChanged: () => setState(() {}),
              ),
              rightField: _FieldWithToggle(
                label: 'Stocks',
                controller: _stocksCtrl,
                fieldName: 'stocks',
                currentMode: _fieldModes['stocks'] ?? 'monthly',
                onModeChanged: (mode) => setState(() => _fieldModes['stocks'] = mode),
                onChanged: () => setState(() {}),
              ),
            ),
            const SizedBox(height: 8),
            TwoFieldRow(
              spacing: 12,
              leftField: _FieldWithToggle(
                label: 'PPF',
                controller: _ppfCtrl,
                fieldName: 'ppf',
                currentMode: _fieldModes['ppf'] ?? 'monthly',
                onModeChanged: (mode) => setState(() => _fieldModes['ppf'] = mode),
                onChanged: () => setState(() {}),
              ),
              rightField: _FieldWithToggle(
                label: 'FD',
                controller: _fdCtrl,
                fieldName: 'fd',
                currentMode: _fieldModes['fd'] ?? 'monthly',
                onModeChanged: (mode) => setState(() => _fieldModes['fd'] = mode),
                onChanged: () => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        
        // Monthly Income Section - Closed by default
        _buildCollapsibleSection(
          title: 'Monthly Income',
          subtitle: 'Enter your monthly income for surplus calculation',
          icon: Icons.account_balance_wallet,
          fields: [
            Center(
              child: SizedBox(
                width: 300,
                child: CurrencyField(
                  label: 'Monthly Income',
                  controller: _monthlyIncomeCtrl,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
          ],
          initiallyExpanded: false, // Closed by default
        ),
      ],
    );
  }

  Widget _buildCollapsibleSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Widget> fields,
    String? mode,
    Function(String)? onModeChanged,
    bool initiallyExpanded = false,
  }) {
    return _CollapsibleSection(
      title: title,
      subtitle: subtitle,
      icon: icon,
      fields: fields,
      mode: mode,
      onModeChanged: onModeChanged,
      initiallyExpanded: initiallyExpanded,
      scrollController: _scrollController,
    );
  }

  Widget _buildInputFieldWithToggle({
    required String label,
    required TextEditingController controller,
    required String mode,
    required Function(String) onModeChanged,
    String? leftLabel,
    String? rightLabel,
  }) {
    return Column(
      children: [
        // Monthly/Yearly Toggle
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildInputToggleButton('Monthly', 'monthly', mode, onModeChanged),
            const SizedBox(width: 8),
            _buildInputToggleButton('Yearly', 'yearly', mode, onModeChanged),
          ],
        ),
        const SizedBox(height: 12),
        // Input Field
        CurrencyField(
          label: mode == 'yearly' ? '$label (Yearly)' : '$label (Monthly)',
          controller: controller,
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }

  Widget _buildInputToggleButton(String label, String value, String currentMode, Function(String) onChanged) {
    final isSelected = currentMode == value;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade600 : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade700,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class _CollapsibleSection extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Widget> fields;
  final String? mode;
  final Function(String)? onModeChanged;
  final bool initiallyExpanded;
  final ScrollController? scrollController;

  const _CollapsibleSection({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.fields,
    this.mode,
    this.onModeChanged,
    this.initiallyExpanded = false,
    this.scrollController,
  });

  @override
  State<_CollapsibleSection> createState() => _CollapsibleSectionState();
}

class _CollapsibleSectionState extends State<_CollapsibleSection> {
  late bool isExpanded;
  final GlobalKey _sectionKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    isExpanded = widget.initiallyExpanded;
  }

  void _scrollToSection() {
    if (widget.scrollController != null && widget.scrollController!.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final context = _sectionKey.currentContext;
        if (context != null) {
          Scrollable.ensureVisible(
            context,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            alignment: 0.1, // Scroll to show content with some padding at top
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Card(
          key: _sectionKey,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              InkWell(
                onTap: () {
                  final wasExpanded = isExpanded;
                  setState(() => isExpanded = !isExpanded);
                  // If expanding (not collapsing), scroll to show content
                  if (!wasExpanded && isExpanded) {
                    _scrollToSection();
                  }
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          widget.icon,
                          color: Theme.of(context).primaryColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1A237E),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.subtitle,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Monthly/Yearly Toggle (if mode is provided)
                      if (widget.mode != null && widget.onModeChanged != null) ...[
                        Row(
                          children: [
                            _buildSectionToggleButton('Monthly', 'monthly'),
                            const SizedBox(width: 8),
                            _buildSectionToggleButton('Yearly', 'yearly'),
                          ],
                        ),
                        const SizedBox(width: 12),
                      ],
                      Icon(
                        isExpanded ? Icons.expand_less : Icons.expand_more,
                        color: Colors.grey.shade600,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              if (isExpanded) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      ...widget.fields,
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            setState(() => isExpanded = false);
                          },
                          icon: const Icon(Icons.check, size: 14),
                          label: const Text('Done', style: TextStyle(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionToggleButton(String label, String value) {
    final isSelected = widget.mode == value;
    return GestureDetector(
      onTap: () => widget.onModeChanged?.call(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade600 : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade700,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

// Widget for individual fields with Y/M toggle
class _FieldWithToggle extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String fieldName;
  final String currentMode;
  final Function(String) onModeChanged;
  final VoidCallback? onChanged;

  const _FieldWithToggle({
    required this.label,
    required this.controller,
    required this.fieldName,
    required this.currentMode,
    required this.onModeChanged,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A237E),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildCompactCurrencyField(setState),
                ),
                const SizedBox(width: 4),
                // Y/M Toggle buttons in up/down style
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildToggleButton('Y', 'yearly'),
                    const SizedBox(height: 2),
                    _buildToggleButton('M', 'monthly'),
                  ],
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildCompactCurrencyField(StateSetter setState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 40,
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Colors.grey.shade300,
              width: 1,
            ),
          ),
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1A237E),
            ),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              IndianCurrencyFormatter(),
            ],
            decoration: InputDecoration(
              hintText: 'Enter amount',
              hintStyle: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade400,
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: Container(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  Icons.account_balance_wallet,
                  size: 18,
                  color: primaryGold,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: primaryGold, width: 2),
              ),
              filled: true,
              fillColor: Colors.transparent,
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              isDense: true,
            ),
            onChanged: (_) {
              onChanged?.call();
              setState(() {}); // Update watermark
            },
          ),
        ),
        // Watermark (number in words)
        if (controller.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              _getWatermarkText(controller.text),
              style: TextStyle(
                color: Colors.grey.shade800,
                fontSize: 11,
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
      ],
    );
  }

  String _getWatermarkText(String value) {
    if (value.isEmpty) return '';
    try {
      // Remove commas and parse
      final cleanValue = value.replaceAll(',', '').trim();
      final num = double.tryParse(cleanValue);
      if (num == null || num == 0) return '';
      return IndianCurrencyUtils.convertToIndianText(num.toInt());
    } catch (e) {
      return '';
    }
  }

  Widget _buildToggleButton(String label, String value) {
    final isSelected = currentMode == value;
    return GestureDetector(
      onTap: () => onModeChanged(value),
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: isSelected ? primaryGold : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected ? primaryGold : Colors.grey.shade300,
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade600,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }
}
