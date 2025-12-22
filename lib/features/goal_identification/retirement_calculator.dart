import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import 'retirement_calculator/models.dart';
import 'retirement_calculator/calculator_service.dart';
import 'retirement_calculator/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/print_service.dart';
import '../../services/goal_calculator_pdf_service.dart';
import '../../services/auto_goal_creator.dart';
import '../../widgets/calculator_disclaimer.dart';
import '../../widgets/goal_importance_info_icon.dart';
import '../../shared/indian_currency_utils.dart';
import '../../shared/indian_currency_formatter.dart';
// import 'package:flutter_animate/flutter_animate.dart';

// Premium color palette
const Color primaryGold = Color(0xFFD4AF37);
const Color deepBlue = Color(0xFF1E3A8A);
const Color softWhite = Color(0xFFF8FAFC);
const Color subtleGrey = Color(0xFF64748B);
const Color successGreen = Color(0xFF10B981);
const Color warningOrange = Color(0xFFF59E0B);
const Color errorRed = Color(0xFFEF4444);
const Color retirementBlue = Color(0xFF3B82F6);

class RetirementCalculatorScreen extends ConsumerStatefulWidget {
  final String? clientId;
  
  const RetirementCalculatorScreen({super.key, this.clientId});

  @override
  ConsumerState<RetirementCalculatorScreen> createState() => _RetirementCalculatorScreenState();
}

class _RetirementCalculatorScreenState extends ConsumerState<RetirementCalculatorScreen> {
  // Inputs - Default values matching NJ Wealth Tool exactly
  final TextEditingController _presentAgeCtrl = TextEditingController(text: '30');
  final TextEditingController _retireAgeCtrl = TextEditingController(text: '60');
  final TextEditingController _monthlyExpenseTodayCtrl = TextEditingController(text: '50000');
  final TextEditingController _existingInvestmentCtrl = TextEditingController(text: '0');
  final TextEditingController _existingReturnCtrl = TextEditingController(text: '12');
  final TextEditingController _preRetReturnCtrl = TextEditingController(text: '12');
  final TextEditingController _inflationCtrl = TextEditingController(text: '6');
  final TextEditingController _postRetInflationCtrl = TextEditingController(text: '6');
  final TextEditingController _postRetReturnCtrl = TextEditingController(text: '8');
  final TextEditingController _lifeExpectancyCtrl = TextEditingController(text: '85');
  final TextEditingController _stepUpPerYearCtrl = TextEditingController(text: '0'); // optional
  final TextEditingController _stepUpPercentCtrl = TextEditingController(text: '0'); // optional
  
  // State
  bool _isSaving = false;
  String? _clientId;
  Client? _selectedClient;
  bool _isAssumptionsExpanded = false;
  bool _isStepUpExpanded = false;
  bool _isExistingInvestmentExpanded = false;
  bool _isSimplifiedView = true; // Toggle for simplified view - DEFAULT TO TRUE
  RetirementResult? _calculatedResult; // Store calculation result
  bool _isCalculating = false; // For button feedback
  
  // Simplified view controllers
  final TextEditingController _simplifiedMonthlyExpenseCtrl = TextEditingController(text: '50000');
  final TextEditingController _simplifiedSavingsIncreaseCtrl = TextEditingController(text: '8');
  final TextEditingController _simplifiedStepUpAmountCtrl = TextEditingController(text: '10');
  final TextEditingController _simplifiedStepUpTypeCtrl = TextEditingController(text: '%'); // '%' or '₹'
  final TextEditingController _simplifiedStepUpFrequencyCtrl = TextEditingController(text: 'One'); // 'Half', 'One', 'Two', 'Three'
  final TextEditingController _simplifiedExistingInvestmentCtrl = TextEditingController(text: '500000');
  final TextEditingController _simplifiedExistingReturnCtrl = TextEditingController(text: '10');
  final TextEditingController _simplifiedLifeExpectancyCtrl = TextEditingController(text: '85');
  final TextEditingController _simplifiedPreRetInflationCtrl = TextEditingController(text: '6');
  final TextEditingController _simplifiedPostRetInflationCtrl = TextEditingController(text: '5');
  final TextEditingController _simplifiedPostRetReturnCtrl = TextEditingController(text: '8');
  
  // Collapsible section states for simplified view
  bool _isSimplifiedStepUpExpanded = false;
  bool _isSimplifiedExistingInvestmentExpanded = false;
  bool _isSimplifiedAssumptionsExpanded = true; // Expanded by default for better UX

  @override
  void initState() {
    super.initState();
    _clientId = widget.clientId;
    _loadClientData();
    _loadSavedData();
    // Compute initial result on load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _calculatedResult = _compute();
      });
    });
  }
  
  @override
  void dispose() {
    _presentAgeCtrl.dispose();
    _retireAgeCtrl.dispose();
    _monthlyExpenseTodayCtrl.dispose();
    _existingInvestmentCtrl.dispose();
    _existingReturnCtrl.dispose();
    _preRetReturnCtrl.dispose();
    _inflationCtrl.dispose();
    _postRetInflationCtrl.dispose();
    _postRetReturnCtrl.dispose();
    _lifeExpectancyCtrl.dispose();
    _stepUpPerYearCtrl.dispose();
    _stepUpPercentCtrl.dispose();
    _simplifiedMonthlyExpenseCtrl.dispose();
    _simplifiedSavingsIncreaseCtrl.dispose();
    _simplifiedStepUpAmountCtrl.dispose();
    _simplifiedStepUpTypeCtrl.dispose();
    _simplifiedStepUpFrequencyCtrl.dispose();
    _simplifiedExistingInvestmentCtrl.dispose();
    _simplifiedExistingReturnCtrl.dispose();
    _simplifiedLifeExpectancyCtrl.dispose();
    _simplifiedPreRetInflationCtrl.dispose();
    _simplifiedPostRetInflationCtrl.dispose();
    _simplifiedPostRetReturnCtrl.dispose();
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
        
        // Load client's AUM and SIP data into the calculator
        if (client.aum != null && client.aum! > 0) {
          _existingInvestmentCtrl.text = client.aum!.toString();
        }
        if (client.sipAmount != null && client.sipAmount! > 0) {
          _stepUpPerYearCtrl.text = client.sipAmount!.toString();
          // For simplified view, calculate step-up amount
          final annualSip = client.sipAmount! * 12;
          _simplifiedStepUpAmountCtrl.text = (annualSip * 0.1).toStringAsFixed(0); // 10% of annual SIP
        }
        // Load monthly expenses if available
        if (_monthlyExpenseTodayCtrl.text.isNotEmpty && _monthlyExpenseTodayCtrl.text != '0') {
          _simplifiedMonthlyExpenseCtrl.text = _monthlyExpenseTodayCtrl.text;
        }
        // Load existing investments
        if (client.aum != null && client.aum! > 0) {
          _existingInvestmentCtrl.text = client.aum!.toString();
          _simplifiedExistingInvestmentCtrl.text = client.aum!.toString();
        }
        if (client.age > 0) {
          _presentAgeCtrl.text = client.age.toString();
        }
      }
    } catch (e) {
      debugPrint('Error loading client data: $e');
    }
  }

  Future<void> _loadSavedData() async {
    if (_clientId == null) return;
    
    try {
      final firestoreService = ref.read(firestoreServiceProvider);
      final clientTools = await ref.read(clientUsedToolsProvider(_clientId!).future);
      
      // Find the most recent retirement calculator tool
      final retirementTools = clientTools.where((tool) => tool.type == ToolType.risk).toList();
      if (retirementTools.isEmpty) return;
      
      // Sort by date (newest first)
      retirementTools.sort((a, b) => b.date.compareTo(a.date));
      final latestTool = retirementTools.first;
      
      // Load data if available
      if (latestTool.results != null) {
        final data = latestTool.results!;
        
        // Load inputs
        if (data['presentAge'] != null) _presentAgeCtrl.text = data['presentAge'].toString();
        if (data['retireAge'] != null) _retireAgeCtrl.text = data['retireAge'].toString();
        if (data['monthlyExpenseToday'] != null) _monthlyExpenseTodayCtrl.text = data['monthlyExpenseToday'].toString();
        if (data['existingAmount'] != null) _existingInvestmentCtrl.text = data['existingAmount'].toString();
        if (data['existingReturnPercent'] != null) _existingReturnCtrl.text = data['existingReturnPercent'].toString();
        if (data['preRetReturnPercent'] != null) _preRetReturnCtrl.text = data['preRetReturnPercent'].toString();
        if (data['inflationPercent'] != null) _inflationCtrl.text = data['inflationPercent'].toString();
        if (data['postRetReturnPercent'] != null) _postRetReturnCtrl.text = data['postRetReturnPercent'].toString();
        if (data['lifeExpectancy'] != null) _lifeExpectancyCtrl.text = data['lifeExpectancy'].toString();
        if (data['stepUpPerYear'] != null) _stepUpPerYearCtrl.text = data['stepUpPerYear'].toString();
        if (data['stepUpPercent'] != null) _stepUpPercentCtrl.text = data['stepUpPercent'].toString();
        
        setState(() {});
      }
    } catch (e) {
      debugPrint('Error loading retirement calculator data: $e');
    }
  }
  
  Future<void> _showSaveConfirmation(RetirementResult results) async {
    final clientName = _selectedClient?.name ?? 'this client';
    
    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Plan'),
        content: Text('Do you want to save this retirement plan to $clientName\'s profile?'),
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
      await _saveResults(results);
    }
  }

  Future<void> _saveResults(RetirementResult results) async {
    if (_clientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a client to save results')),
      );
      return;
    }
    
    setState(() {
      _isSaving = true;
    });
    
    try {
      // Create a map of inputs and results
      final Map<String, dynamic> data = {
        // Client info
        'clientName': _selectedClient?.name ?? 'Unknown Client',
        'clientId': _clientId,
        
        // Inputs
        'presentAge': _int(_presentAgeCtrl),
        'retireAge': _int(_retireAgeCtrl),
        'monthlyExpenseToday': _double(_monthlyExpenseTodayCtrl),
        'existingAmount': _double(_existingInvestmentCtrl),
        'existingReturnPercent': _double(_existingReturnCtrl),
        'preRetReturnPercent': _double(_preRetReturnCtrl),
        'inflationPercent': _double(_inflationCtrl),
        'postRetReturnPercent': _double(_postRetReturnCtrl),
        'lifeExpectancy': _int(_lifeExpectancyCtrl),
        'stepUpPerYear': _double(_stepUpPerYearCtrl),
        'stepUpPercent': _double(_stepUpPercentCtrl),
        
        // Results
        'corpusNeeded': results.corpusNeeded,
        'monthlyRequired': results.monthlyRequired,
        'yearlyRequired': results.yearlyRequired,
        'lumpSumNow': results.lumpSumNow,
        'shortfall': results.shortfall,
        'fvExisting': results.fvExisting,
        'monthlyExpenseAtRet': results.monthlyExpenseAtRet,
        'yearsToRetire': results.yearsToRetire,
        'calculatedAt': DateTime.now().toIso8601String(),
      };
      
      // Save using Supabase service
      try {
        final supabaseService = ref.read(supabaseDataServiceProvider);
        final usedTool = UsedTool(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          clientId: _clientId!,
          type: ToolType.retirement,
          date: DateTime.now(),
          notes: 'Retirement Calculator - ${_generateRetirementSummary(data)}',
          results: data,
        );
        await supabaseService.addUsedTool(_clientId!, usedTool);
        
        // Automatically create a goal for this retirement plan
        final retireAge = _int(_retireAgeCtrl);
        final presentAge = _int(_presentAgeCtrl);
        final yearsToRetire = retireAge - presentAge;
        final targetDate = DateTime.now().add(Duration(days: yearsToRetire * 365));
        
        await AutoGoalCreator.createGoalFromIdentification(
          clientId: _clientId!,
          goalType: GoalType.retirement,
          goalName: 'Retirement Goal - ${_selectedClient?.name ?? 'Client'}',
          targetAmount: results.corpusNeeded,
          currentAmount: _double(_existingInvestmentCtrl),
          targetDate: targetDate,
          notes: 'Retirement corpus needed at age $retireAge. Monthly SIP: ₹${results.monthlyRequired.toStringAsFixed(0)}',
          context: context,
        );
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Retirement plan saved for ${_selectedClient?.name ?? 'client'}')),
        );
      } catch (saveError) {
        // If saving fails, just show the calculation without saving
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Retirement calculation completed (save failed: ${saveError.toString()})')),
        );
      }
      
      // Refresh client tools and goals
      ref.invalidate(clientUsedToolsProvider(_clientId!));
      ref.invalidate(clientGoalsProvider(_clientId!));
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving retirement calculation: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // Helpers to parse inputs safely
  int _int(TextEditingController c, {int fallback = 0}) {
    return int.tryParse(c.text.replaceAll(',', '').trim()) ?? fallback;
  }

  double _double(TextEditingController c, {double fallback = 0}) {
    return double.tryParse(c.text.replaceAll(',', '').trim()) ?? fallback;
  }

  String _currency(double v) {
    // Indian grouping for readability
    String s = v.abs().toStringAsFixed(0);
    // simple formatter for lakhs/crores
    if (v >= 1e7) {
      return '₹${(v / 10000000).toStringAsFixed(2)} Cr';
    }
    if (v >= 1e5) {
      return '₹${(v / 100000).toStringAsFixed(2)} L';
    }
    return '₹${s}';
  }

  String _currencyFull(double v) {
    // Show full number with proper Indian comma system
    String number = v.toStringAsFixed(0);
    
    // Indian numbering system: first comma after 3 digits from right, then every 2 digits
    // Examples: 1,23,456 or 1,23,45,678
    String formattedNumber = _formatIndianNumber(number);
    return '₹$formattedNumber';
  }
  
  String _formatIndianNumber(String number) {
    if (number.length <= 3) return number;
    
    // Reverse the string to work from right to left
    String reversed = number.split('').reversed.join('');
    List<String> parts = [];
    
    // Take first 3 digits
    parts.add(reversed.substring(0, 3));
    
    // Take remaining digits in groups of 2
    for (int i = 3; i < reversed.length; i += 2) {
      int end = (i + 2 <= reversed.length) ? i + 2 : reversed.length;
      parts.add(reversed.substring(i, end));
    }
    
    // Join with commas and reverse back
    String result = parts.join(',');
    return result.split('').reversed.join('');
  }

  Future<void> _downloadPDF(RetirementResult res) async {
    try {
      final clientName = _selectedClient?.name ?? 'General Client';
      final yearsToRetire = res.yearsToRetire;
      final monthlySip = res.monthlyRequired;
      final yearlySip = res.yearlyRequired;
      
      final inputs = {
        'Present Age': '${_int(_presentAgeCtrl)} years',
        'Retirement Age': '${_int(_retireAgeCtrl)} years',
        'Life Expectancy': '${_int(_lifeExpectancyCtrl)} years',
        'Monthly Expense Today': _currency(_double(_monthlyExpenseTodayCtrl)),
        'Existing Investment': _currency(_double(_existingInvestmentCtrl)),
        'Existing Return Rate': '${_double(_existingReturnCtrl)}% p.a.',
        'Pre-Retirement Return': '${_double(_preRetReturnCtrl)}% p.a.',
        'Pre-Retirement Inflation': '${_double(_inflationCtrl)}% p.a.',
        'Post-Retirement Inflation': '${_double(_postRetInflationCtrl)}% p.a.',
        'Post-Retirement Return': '${_double(_postRetReturnCtrl)}% p.a.',
        'Step Up Amount': _currency(_double(_stepUpPerYearCtrl)),
        'Step Up Percentage': '${_double(_stepUpPercentCtrl)}%',
      };

      final results = {
        'Monthly Expense at Retirement': _currencyFull(res.monthlyExpenseAtRet),
        'Retirement Corpus Needed': _currencyFull(res.corpusNeeded),
        'Future Value of Existing Investments': _currencyFull(res.fvExisting),
        'Shortfall': _currencyFull(res.shortfall),
        'Monthly SIP Required': _currency(monthlySip),
        'Yearly SIP Required': _currency(yearlySip),
        'One Time Investment Now': _currency(res.lumpSumNow),
        'Years to Retirement': '$yearsToRetire years',
        'Years in Retirement': '${_int(_lifeExpectancyCtrl) - _int(_retireAgeCtrl)} years',
      };

      // Calculate comprehensive insights
      final monthlyExpenseToday = _double(_monthlyExpenseTodayCtrl);
      final inflationRate = _double(_inflationCtrl) / 100;
      final expenseIncrease = ((res.monthlyExpenseAtRet / monthlyExpenseToday) - 1) * 100;
      final sipAsPercentOfExpense = (monthlySip / monthlyExpenseToday) * 100;
      final totalSipInvested = monthlySip * 12 * yearsToRetire;
      final corpusGrowth = ((res.corpusNeeded / res.fvExisting) - 1) * 100;

      final insights = {
        'Expense Inflation Impact': 'Your monthly expenses will increase by ${expenseIncrease.toStringAsFixed(1)}% by retirement due to inflation',
        'SIP as % of Current Expense': 'Monthly SIP required is ${sipAsPercentOfExpense.toStringAsFixed(1)}% of your current monthly expenses',
        'Total SIP Investment': 'You will invest ${_currency(totalSipInvested)} over $yearsToRetire years through SIP',
        'Corpus Growth Required': res.fvExisting > 0 
            ? 'Your corpus needs to grow by ${corpusGrowth.toStringAsFixed(1)}% from existing investments'
            : 'Start investing immediately to build your retirement corpus',
        'Monthly Expense Ratio': 'Retirement monthly expense will be ${(res.monthlyExpenseAtRet / monthlyExpenseToday).toStringAsFixed(2)}x your current expenses',
      };

      final summaryStats = {
        'Years Until Retirement': '$yearsToRetire years',
        'Monthly SIP Needed': _currency(monthlySip),
        'Total Corpus Required': _currencyFull(res.corpusNeeded),
        'Current Shortfall': _currencyFull(res.shortfall),
      };

      final keyTakeaways = [
        'Start investing ${_currency(monthlySip)} monthly immediately to achieve your retirement goal',
        'Your expenses will increase significantly due to inflation - plan accordingly',
        res.shortfall > 0 
            ? 'You have a shortfall of ${_currencyFull(res.shortfall)} - increase your SIP or extend retirement age'
            : 'Great! You are on track with your existing investments',
        'Consider increasing SIP by ${_double(_stepUpPercentCtrl)}% annually to account for salary growth',
        'Review and rebalance your portfolio every 6 months',
      ];

      final recommendations = res.shortfall > 0
          ? 'Based on your current financial situation, you need to invest ${_currency(monthlySip)} monthly (${_currency(yearlySip)} yearly) to achieve your retirement goal. Your expenses at retirement will be ${_currencyFull(res.monthlyExpenseAtRet)} per month, requiring a corpus of ${_currencyFull(res.corpusNeeded)}. Consider starting your SIP immediately and increasing it by ${_double(_stepUpPercentCtrl)}% annually. Also review your investment portfolio to ensure it aligns with your risk profile and expected returns.'
          : 'Excellent! Your existing investments are sufficient to meet your retirement goals. Continue monitoring your portfolio and consider increasing your SIP to build additional wealth. Review your investment strategy annually and adjust based on changing market conditions and life circumstances.';

      await GoalCalculatorPdfService.downloadGoalCalculatorPDF(
        calculatorType: 'Retirement Calculator',
        clientName: clientName,
        inputs: inputs,
        results: results,
        additionalData: null,
        description: 'Comprehensive retirement planning analysis including corpus calculation, SIP requirements, and expense projections based on your current financial situation and retirement goals. This calculator helps you plan for a financially secure retirement.',
        recommendations: recommendations,
        insights: insights,
        summaryStats: summaryStats,
        keyTakeaways: keyTakeaways,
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

  Future<void> _printResults(RetirementResult res) async {
    try {
      final clientName = _selectedClient?.name ?? 'General Client';
      
      final inputs = {
        'Present Age': '${_double(_presentAgeCtrl)} years',
        'Retirement Age': '${_double(_retireAgeCtrl)} years',
        'Monthly Expense Today': _currency(_double(_monthlyExpenseTodayCtrl)),
        'Existing Investment': _currency(_double(_existingInvestmentCtrl)),
        'Existing Return Rate': '${_double(_existingReturnCtrl)}% p.a.',
        'Pre-Retirement Return': '${_double(_preRetReturnCtrl)}% p.a.',
        'Inflation Rate': '${_double(_inflationCtrl)}% p.a.',
        'Post-Retirement Inflation': '${_double(_postRetInflationCtrl)}% p.a.',
        'Post-Retirement Return': '${_double(_postRetReturnCtrl)}% p.a.',
        'Life Expectancy': '${_double(_lifeExpectancyCtrl)} years',
        'Step Up Amount': _currency(_double(_stepUpPerYearCtrl)),
        'Step Up Percentage': '${_double(_stepUpPercentCtrl)}%',
      };

      final results = {
        'Retirement Corpus Needed': _currencyFull(res.corpusNeeded),
        'Monthly SIP Required': _currency(res.monthlyRequired),
        'Yearly SIP Required': _currency(res.yearlyRequired),
        'One Time Investment Now': _currency(res.lumpSumNow),
      };

      await PrintService.printCalculatorResults(
        title: 'Retirement Calculator',
        clientName: clientName,
        inputs: inputs,
        results: results,
        additionalData: null,
        description: 'Comprehensive retirement planning analysis including corpus calculation, SIP requirements, and expense projections.',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Retirement calculation results printed successfully!'),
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

  String _generateRetirementSummary(Map<String, dynamic> data) {
    final result = RetirementResult.fromJson(data);
    return '''🏖️ RETIREMENT PLANNING CALCULATOR

📊 ASSESSMENT SUMMARY:
• Retirement Corpus Required: ${_currencyFull(result.corpusNeeded)}
• Current Age: ${_int(_presentAgeCtrl)} years
• Retirement Age: ${_int(_retireAgeCtrl)} years
• Monthly SIP Required: ${_currency(result.monthlyRequired)}
• Existing Investments: ${_currency(_double(_existingInvestmentCtrl))}

💰 FINANCIAL PROJECTIONS:
• Shortfall/Surplus: ${_currencyFull(result.shortfall)}
• Expected Return: ${_double(_preRetReturnCtrl).toStringAsFixed(1)}% p.a.
• Inflation Rate: ${_double(_inflationCtrl).toStringAsFixed(1)}% p.a.
• Monthly Expense Today: ${_currency(_double(_monthlyExpenseTodayCtrl))}

📅 TIMELINE:
• Years to Retirement: ${_int(_retireAgeCtrl) - _int(_presentAgeCtrl)} years
• Life Expectancy: ${_int(_lifeExpectancyCtrl)} years
• Retirement Duration: ${_int(_lifeExpectancyCtrl) - _int(_retireAgeCtrl)} years

💡 RECOMMENDATION:
${result.shortfall > 0 ? 'Start investing ₹${_currency(result.monthlyRequired)} monthly to achieve retirement goal.' : 'Great! You\'re on track for retirement with existing investments.'}''';
  }

  // Core calculations
  RetirementCalculatorService _svc = RetirementCalculatorService();

  RetirementResult _compute() {
    // Map simplified inputs to traditional inputs if in simplified view
    if (_isSimplifiedView) {
      // Use simplified inputs directly
      _monthlyExpenseTodayCtrl.text = _simplifiedMonthlyExpenseCtrl.text;
      _lifeExpectancyCtrl.text = _simplifiedLifeExpectancyCtrl.text;
      _inflationCtrl.text = _simplifiedPreRetInflationCtrl.text;
      _postRetInflationCtrl.text = _simplifiedPostRetInflationCtrl.text;
      _postRetReturnCtrl.text = _simplifiedPostRetReturnCtrl.text;
      _existingInvestmentCtrl.text = _simplifiedExistingInvestmentCtrl.text;
      _existingReturnCtrl.text = _simplifiedExistingReturnCtrl.text;
      
      // Calculate step-up based on simplified inputs
      final stepUpAmount = _double(_simplifiedStepUpAmountCtrl, fallback: 0);
      final stepUpType = _simplifiedStepUpTypeCtrl.text;
      final stepUpFrequency = _simplifiedStepUpFrequencyCtrl.text;
      
      if (stepUpType == '%') {
        // Percentage-based step-up
        _stepUpPercentCtrl.text = stepUpAmount.toStringAsFixed(0);
        _stepUpPerYearCtrl.text = '0';
      } else {
        // Amount-based step-up
        final frequencyMultiplier = _getFrequencyMultiplier(stepUpFrequency);
        _stepUpPerYearCtrl.text = (stepUpAmount * frequencyMultiplier).toStringAsFixed(0);
        _stepUpPercentCtrl.text = '0';
      }
      
      // Savings increase rate maps to pre-retirement return
      _preRetReturnCtrl.text = _simplifiedSavingsIncreaseCtrl.text;
    }
    
    final inputs = RetirementInputs(
      presentAge: _int(_presentAgeCtrl, fallback: 30),
      retireAge: _int(_retireAgeCtrl, fallback: 60),
      lifeExpectancy: _int(_lifeExpectancyCtrl, fallback: 85),
      monthlyExpenseToday: _double(_monthlyExpenseTodayCtrl, fallback: 0),
      inflationPercent: _double(_inflationCtrl, fallback: 6),
      postRetInflationPercent: _double(_postRetInflationCtrl, fallback: 6),
      preRetReturnPercent: _double(_preRetReturnCtrl, fallback: 12),
      existingAmount: _double(_existingInvestmentCtrl, fallback: 0),
      existingReturnPercent: _double(_existingReturnCtrl, fallback: 10),
      postRetReturnPercent: _double(_postRetReturnCtrl, fallback: 6),
      stepUpPerYear: _double(_stepUpPerYearCtrl, fallback: 0),
      stepUpPercent: _double(_stepUpPercentCtrl, fallback: 0),
    );
    return _svc.compute(inputs);
  }
  
  double _getFrequencyMultiplier(String frequency) {
    switch (frequency) {
      case 'Half':
        return 2.0; // Twice per year
      case 'One':
        return 1.0; // Once per year
      case 'Two':
        return 0.5; // Every two years
      case 'Three':
        return 1.0 / 3.0; // Every three years
      default:
        return 1.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Only use computed result if it exists, otherwise compute initial values
    final res = _calculatedResult ?? _compute();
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
        title: Text(
          _selectedClient != null 
            ? '${_selectedClient!.name}\'s Retirement Plan'
              : 'Plan Your Retirement',
          style: const TextStyle(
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
                onPressed: () => context.push('/clients/$_clientId?returnRoute=retirement-calculator'),
                tooltip: 'View Client Profile',
                style: IconButton.styleFrom(
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.only(right: 16),
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : () => _showSaveConfirmation(res),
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
                label: Text(_isSaving ? 'Saving...' : 'Save Plan'),
              ),
            ),
          ],
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 1100;
          
          if (!isWide) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
            child: Column(
                children: [
                  _buildInfinityHeader(),
                  const SizedBox(height: 16),
                  _buildViewToggle(),
                  const SizedBox(height: 16),
                  const CalculatorDisclaimer(),
                  const SizedBox(height: 16),
                  _buildClientHeader(),
                  const SizedBox(height: 24),
                  if (_isSimplifiedView) ...[
                    _buildSimplifiedForm(),
                    const SizedBox(height: 24),
                    _buildSimplifiedResults(res),
                  ] else ...[
                  _buildResultsSection(res),
                  const SizedBox(height: 24),
                  _buildInputSection(),
                  ],
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildInfinityHeader(),
                const SizedBox(height: 16),
                _buildViewToggle(),
                const SizedBox(height: 16),
                const CalculatorDisclaimer(),
                const SizedBox(height: 20),
                if (_isSimplifiedView) ...[
                  _buildSimplifiedForm(),
                  const SizedBox(height: 24),
                  _buildSimplifiedResults(res),
                ] else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left: Inputs
                    Expanded(
                      flex: 3,
                      child: Column(
                        children: [
                          _buildClientHeader(),
                          const SizedBox(height: 24),
                          _buildInputSection(),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    // Right: Results and Details
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          _buildResultsSection(res),
                        ],
                      ),
                    ),
                  ],
                ),
                ],
              ],
            ),
          );
        },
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
          colors: [deepBlue.withOpacity(0.1), retirementBlue.withOpacity(0.1)],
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
    if (_selectedClient == null) return const SizedBox.shrink();
    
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
              color: primaryGold,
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
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: successGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.check_circle,
              color: Colors.white,
              size: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsSection(RetirementResult res) {
    return Column(
      children: [
        // Retirement Corpus Needed - Minimal
        Container(
          padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
            color: deepBlue,
            borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
                padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
            ),
                child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Retirement Corpus Needed',
                  style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                    _currencyFull(math.max(0, res.corpusNeeded)),
                  style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                    color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black26,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                        _buildSimpleStat('Monthly SIP', _currency(math.max(0, res.monthlyRequired)), primaryGold),
                    const SizedBox(width: 12),
                        _buildSimpleStat('Yearly SIP', _currency(math.max(0, res.yearlyRequired)), successGreen),
                    const SizedBox(width: 12),
                        _buildSimpleStat('One Time', _currency(math.max(0, res.lumpSumNow)), Colors.orange),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _printResults(res),
                icon: const Icon(Icons.print, color: Colors.white, size: 20),
                tooltip: 'Print',
              ),
              IconButton(
                onPressed: () => _downloadPDF(res),
                icon: const Icon(Icons.download, color: Colors.white, size: 20),
                tooltip: 'Download',
          ),
              ],
            ),
        ),
        const SizedBox(height: 16),
        // Detailed Analysis - Minimal
        _buildDetailsSection(res),
      ],
          );
  }

  Widget _buildResultStat(String label, String value, Color color, [bool isHighlight = false]) {
    if (isHighlight) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color.withOpacity(0.9),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      );
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildEnhancedResultStat(String label, String value, Color color) {
    return _AnimatedResultStat(label: label, value: value, color: color);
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
                child: const Icon(Icons.settings, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              const Text(
                'Retirement Planning Inputs',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: deepBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Basic Information Row
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  controller: _presentAgeCtrl,
                  label: 'Present Age',
                  hint: 'Enter your current age',
                  icon: Icons.cake,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildInputField(
                  controller: _retireAgeCtrl,
                  label: 'Retirement Age',
                  hint: 'When do you want to retire?',
                  icon: Icons.timeline,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Monthly Expenses Row
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  controller: _monthlyExpenseTodayCtrl,
                  label: 'Monthly Expenses Today',
                  hint: 'Current monthly expenses',
                  icon: Icons.account_balance_wallet,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildInputField(
                    controller: _preRetReturnCtrl,
                  label: 'Expected Returns % (Pre-Retirement)',
                  hint: 'Expected return rate',
                  icon: Icons.trending_up,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Collapsible sections
                _buildCollapsibleExistingInvestment(),
                _buildCollapsibleStepUp(),
                _buildCollapsibleAssumptions(),
              ],
            ),
        ),
        const GoalImportanceInfoIcon(toolName: 'retirement'),
      ],
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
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
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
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
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          onChanged: (value) => setState(() {}),
        ),
      ],
    );
  }

  Widget _buildDetailsSection(RetirementResult res) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
              child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
                children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: warningOrange,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.analytics, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 12),
              const Text(
                'Detailed Analysis',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: deepBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildSimpleDetailRow('Years to Retirement', '${res.yearsToRetire} years', Icons.schedule),
          const SizedBox(height: 12),
          _buildSimpleDetailRow('Monthly expenses in Retirement Year', _currency(res.monthlyExpenseAtRet), Icons.account_balance_wallet),
          const SizedBox(height: 12),
          _buildSimpleDetailRow('Future value of Existing Investment', _currency(res.fvExisting), Icons.trending_up),
          const SizedBox(height: 12),
          _buildSimpleDetailRow('Shortfall / Surplus to Target', _currencyFull(res.shortfall), Icons.balance),
                ],
              ),
            );
          }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return _AnimatedDetailRow(label: label, value: value, icon: icon);
  }

  Widget _buildCollapsibleAssumptions() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          // Assumptions Header
          InkWell(
            onTap: () {
              setState(() {
                _isAssumptionsExpanded = !_isAssumptionsExpanded;
              });
            },
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.settings,
                    color: Colors.grey[600],
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Assumptions',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    _isAssumptionsExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.grey[600],
                  ),
                ],
              ),
            ),
          ),
          // Collapsible Content
          if (_isAssumptionsExpanded)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  _row2(
                    NumberField(label: 'Life Expectancy (years)', controller: _lifeExpectancyCtrl, onChanged: (_) => setState(() {})),
                    PercentSliderField(label: 'Pre-retirement inflation p.a. %', controller: _inflationCtrl, min: 0, max: 10, onChanged: (_) => setState(() {})),
                  ),
                  const SizedBox(height: 12),
                  _row2(
                    PercentSliderField(label: 'Returns on Retirement Kitty %', controller: _postRetReturnCtrl, min: 0, max: 12, onChanged: (_) => setState(() {})),
                    PercentSliderField(label: 'Post-retirement inflation p.a. %', controller: _postRetInflationCtrl, min: 0, max: 10, onChanged: (_) => setState(() {})),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => setState(() => _isAssumptionsExpanded = false),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Done'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCollapsibleExistingInvestment() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          // Existing Investment Header
          InkWell(
            onTap: () {
              setState(() {
                _isExistingInvestmentExpanded = !_isExistingInvestmentExpanded;
              });
            },
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.account_balance,
                    color: Colors.grey[600],
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Existing Investment',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    _isExistingInvestmentExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.grey[600],
                  ),
                ],
              ),
            ),
          ),
          // Collapsible Content
          if (_isExistingInvestmentExpanded)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  _row2(
                    CurrencyField(label: 'Existing Investments', controller: _existingInvestmentCtrl, onChanged: (_) => setState(() {})),
                    PercentSliderField(
                      label: 'Existing Investments Return %',
                      controller: _existingReturnCtrl,
                      min: 0,
                      max: 20,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => setState(() => _isExistingInvestmentExpanded = false),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Done'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCollapsibleStepUp() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          // Step-up Header
          InkWell(
            onTap: () {
              setState(() {
                _isStepUpExpanded = !_isStepUpExpanded;
              });
            },
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.trending_up,
                    color: Colors.grey[600],
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Step-up',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    _isStepUpExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.grey[600],
                  ),
                ],
              ),
            ),
          ),
          // Collapsible Content
          if (_isStepUpExpanded)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  _row2(
                    CurrencyField(label: 'Step-up per Year', controller: _stepUpPerYearCtrl, onChanged: (_) => setState(() {})),
                    SizedBox(
                      width: 120,
                      child: PercentSliderField(
                        label: 'Step-up %',
                        controller: _stepUpPercentCtrl,
                        min: 0,
                        max: 30,
                        fixedDisplayWidth: 80,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => setState(() => _isStepUpExpanded = false),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Done'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _row2(Widget a, Widget b) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 700;
        if (isWide) {
          return Row(children: [Expanded(child: a), const SizedBox(width: 12), Expanded(child: b)]);
        }
        return Column(children: [a, const SizedBox(height: 12), b]);
      },
    );
  }

  Widget _buildViewToggle() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: deepBlue.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Traditional View',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _isSimplifiedView ? subtleGrey : deepBlue,
            ),
          ),
          Switch(
            value: _isSimplifiedView,
            onChanged: (value) {
              setState(() {
                _isSimplifiedView = value;
              });
            },
            activeColor: retirementBlue,
          ),
          Text(
            'Simplified View',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _isSimplifiedView ? deepBlue : subtleGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimplifiedForm() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: deepBlue.withOpacity(0.08),
            blurRadius: 20,
            spreadRadius: 0,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 900;
          
          if (isWide) {
            // Side-by-side layout for wide screens
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Paragraph-style main inputs (now includes assumptions)
                _buildParagraphStyleInputs(),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left: Step-Up Plan
                    Expanded(
                      flex: 1,
                      child: _buildPremiumCollapsibleSection(
                        title: 'Step-Up Plan',
                        icon: Icons.trending_up_rounded,
                        isExpanded: _isSimplifiedStepUpExpanded,
                        onToggle: () => setState(() => _isSimplifiedStepUpExpanded = !_isSimplifiedStepUpExpanded),
                        child: _buildStepUpContent(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Right: Current Investments
                    Expanded(
                      flex: 1,
                      child: _buildPremiumCollapsibleSection(
                        title: 'Current Investments',
                        icon: Icons.account_balance_wallet_rounded,
                        isExpanded: _isSimplifiedExistingInvestmentExpanded,
                        onToggle: () => setState(() => _isSimplifiedExistingInvestmentExpanded = !_isSimplifiedExistingInvestmentExpanded),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCompactInputRow(
                              'Investment Value',
                              _simplifiedExistingInvestmentCtrl,
                              '₹',
                              isCurrency: true,
                            ),
                            const SizedBox(height: 12),
                            _buildCompactInputRow(
                              'Annual Return',
                              _simplifiedExistingReturnCtrl,
                              '%',
                              isPercent: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: _PremiumButton(
                    onPressed: () async {
                      setState(() {
                        _isCalculating = true;
                      });
                      // Add a small delay for visual feedback
                      await Future.delayed(const Duration(milliseconds: 300));
                      setState(() {
                        _calculatedResult = _compute();
                        _isCalculating = false;
                      });
                    },
                    label: _isCalculating ? 'CALCULATING...' : 'CALCULATE RETIREMENT PLAN',
                  ),
                ),
              ],
            );
          } else {
            // Stacked layout for narrow screens
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildParagraphStyleInputs(),
                const SizedBox(height: 16),
                _buildPremiumCollapsibleSection(
                  title: 'Step-Up Plan',
                  icon: Icons.trending_up_rounded,
                  isExpanded: _isSimplifiedStepUpExpanded,
                  onToggle: () => setState(() => _isSimplifiedStepUpExpanded = !_isSimplifiedStepUpExpanded),
                  child: _buildStepUpContent(),
                ),
                const SizedBox(height: 16),
                _buildPremiumCollapsibleSection(
                  title: 'Current Investments',
                  icon: Icons.account_balance_wallet_rounded,
                  isExpanded: _isSimplifiedExistingInvestmentExpanded,
                  onToggle: () => setState(() => _isSimplifiedExistingInvestmentExpanded = !_isSimplifiedExistingInvestmentExpanded),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCompactInputRow(
                        'Investment Value',
                        _simplifiedExistingInvestmentCtrl,
                        '₹',
                        isCurrency: true,
                      ),
                      const SizedBox(height: 12),
                      _buildCompactInputRow(
                        'Annual Return',
                        _simplifiedExistingReturnCtrl,
                        '%',
                        isPercent: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: _PremiumButton(
                    onPressed: () async {
                      setState(() {
                        _isCalculating = true;
                      });
                      // Add a small delay for visual feedback
                      await Future.delayed(const Duration(milliseconds: 300));
                      setState(() {
                        _calculatedResult = _compute();
                        _isCalculating = false;
                      });
                    },
                    label: _isCalculating ? 'CALCULATING...' : 'CALCULATE RETIREMENT PLAN',
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildParagraphStyleInputs() {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 12,
      children: [
        // First sentence
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 4,
          children: [
            Text(
              'I am',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade700,
                height: 1.6,
                letterSpacing: 0,
              ),
            ),
            _buildInlineInput(_presentAgeCtrl, width: 75, isAge: true),
            Text(
              'years old. My monthly lifestyle expenses today are',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade700,
                height: 1.6,
                letterSpacing: 0,
              ),
            ),
            _buildInlineInput(_simplifiedMonthlyExpenseCtrl, width: 110, isCurrency: true),
            Text(
              'rupees.',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade700,
                height: 1.6,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
        // Second sentence
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 4,
          children: [
            Text(
              'I want to retire at',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade700,
                height: 1.6,
                letterSpacing: 0,
              ),
            ),
            _buildInlineInput(_retireAgeCtrl, width: 75, isAge: true),
            Text(
              'years of age, and my investment will grow at',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade700,
                height: 1.6,
                letterSpacing: 0,
              ),
            ),
            _buildInlineInput(_simplifiedSavingsIncreaseCtrl, width: 75, isPercent: true),
            Text(
              '% per year.',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade700,
                height: 1.6,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
        // Third sentence
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 4,
          children: [
            Text(
              'I will live till',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade700,
                height: 1.6,
                letterSpacing: 0,
              ),
            ),
            _buildInlineInput(_simplifiedLifeExpectancyCtrl, width: 75, isAge: true),
            Text(
              'years. The inflation now is',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade700,
                height: 1.6,
                letterSpacing: 0,
              ),
            ),
            _buildInlineInput(_simplifiedPreRetInflationCtrl, width: 70, isPercent: true),
            Text(
              '%.',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade700,
                height: 1.6,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
        // Fourth sentence
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 4,
          children: [
            Text(
              'After my retirement it will be',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade700,
                height: 1.6,
                letterSpacing: 0,
              ),
            ),
            _buildInlineInput(_simplifiedPostRetInflationCtrl, width: 70, isPercent: true),
            Text(
              '%. The return on my Retirement Kitty will be',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade700,
                height: 1.6,
                letterSpacing: 0,
              ),
            ),
            _buildInlineInput(_simplifiedPostRetReturnCtrl, width: 70, isPercent: true),
            Text(
              '%.',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade700,
                height: 1.6,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInlineInput(TextEditingController controller, {required double width, bool isAge = false, bool isCurrency = false, bool isPercent = false}) {
    return Container(
      width: width,
      height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1,
        ),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        inputFormatters: isCurrency
            ? [IndianCurrencyFormatter()] // For currency, use IndianCurrencyFormatter
            : (isAge || isPercent)
                ? [_IndianNumberFormatter()] // For ages and percentages, use simple comma formatter
                : [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: deepBlue,
          letterSpacing: 0,
          fontFamily: 'SF Pro Display',
        ),
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: retirementBlue.withOpacity(0.4), width: 1.5),
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          isDense: true,
          prefixText: isCurrency ? '₹' : null, // Rupee symbol at the start
          prefixStyle: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: subtleGrey,
            fontFamily: 'SF Pro Display',
          ),
          // No suffixText for percent - it's already in the paragraph text
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _buildStepUpContent() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text(
            'I will increase my SIP by',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: Colors.grey.shade700,
              height: 1.5,
              fontFamily: 'SF Pro Display',
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 80,
          child: TextField(
            controller: _simplifiedStepUpAmountCtrl,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: deepBlue,
              fontFamily: 'SF Pro Display',
            ),
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: retirementBlue.withOpacity(0.3), width: 1.5),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: retirementBlue.withOpacity(0.3), width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: retirementBlue, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              filled: true,
              fillColor: Colors.white,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 45,
          child: DropdownButton<String>(
            value: _simplifiedStepUpTypeCtrl.text,
            isExpanded: true,
            underline: Container(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: deepBlue,
              fontFamily: 'SF Pro Display',
            ),
            items: ['%', '₹'].map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  _simplifiedStepUpTypeCtrl.text = newValue;
                });
              }
            },
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'every',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: Colors.grey.shade700,
            fontFamily: 'SF Pro Display',
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 80,
          child: DropdownButton<String>(
            value: _simplifiedStepUpFrequencyCtrl.text,
            isExpanded: true,
            underline: Container(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: deepBlue,
              fontFamily: 'SF Pro Display',
            ),
            items: ['Half', 'One', 'Two', 'Three'].map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  _simplifiedStepUpFrequencyCtrl.text = newValue;
                });
              }
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'year(s).',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: Colors.grey.shade700,
              height: 1.5,
              fontFamily: 'SF Pro Display',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactInputRow(String label, TextEditingController controller, String suffix, {bool isAge = false, bool isCurrency = false, bool isPercent = false}) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade700,
              fontFamily: 'SF Pro Display',
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 1,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: retirementBlue.withOpacity(0.2),
                width: 1.5,
              ),
              color: Colors.white,
            ),
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              inputFormatters: isCurrency
                  ? [IndianCurrencyFormatter()]
                  : [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: deepBlue,
                fontFamily: 'SF Pro Display',
              ),
              decoration: InputDecoration(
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
                  borderSide: BorderSide(color: retirementBlue, width: 2),
                ),
                filled: true,
                fillColor: Colors.transparent,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                suffixText: suffix,
                suffixStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: retirementBlue,
                  fontFamily: 'SF Pro Display',
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildPremiumCollapsibleSection({
    required String title,
    required IconData icon,
    required bool isExpanded,
    required VoidCallback onToggle,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isExpanded 
            ? [Colors.grey.shade50, Colors.white]
            : [Colors.grey.shade50, Colors.grey.shade50],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isExpanded ? retirementBlue.withOpacity(0.3) : Colors.grey.shade200,
          width: isExpanded ? 1.5 : 1,
        ),
        boxShadow: isExpanded ? [
          BoxShadow(
            color: retirementBlue.withOpacity(0.08),
            blurRadius: 12,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
        ] : null,
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [retirementBlue.withOpacity(0.15), retirementBlue.withOpacity(0.08)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: retirementBlue.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      icon,
                      color: retirementBlue,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade900,
                        letterSpacing: -0.3,
                        fontFamily: 'SF Pro Display',
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      color: Colors.grey.shade700,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            Divider(height: 1, color: Colors.grey.shade200, indent: 16, endIndent: 16),
            Padding(
              padding: const EdgeInsets.all(18),
              child: child,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPremiumInputRow(String prefix, TextEditingController controller, String suffix, {bool isAge = false, bool isCurrency = false, bool isPercent = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            prefix,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade800,
              letterSpacing: -0.2,
              height: 1.3,
              fontFamily: 'SF Pro Display',
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: isAge ? 85 : isPercent ? 85 : 170,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: retirementBlue.withOpacity(0.2),
              width: 1.5,
            ),
            color: Colors.grey.shade50,
          ),
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: isCurrency
                ? [IndianCurrencyFormatter()]
                : [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: deepBlue,
              letterSpacing: -0.4,
              fontFamily: 'SF Pro Display',
            ),
            decoration: InputDecoration(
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
                borderSide: BorderSide(color: retirementBlue, width: 2),
              ),
              filled: true,
              fillColor: Colors.transparent,
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        if (isCurrency) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: retirementBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '₹',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: retirementBlue,
                fontFamily: 'SF Pro Display',
              ),
            ),
          ),
        ],
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: Text(
            suffix,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade800,
              letterSpacing: -0.2,
              height: 1.3,
              fontFamily: 'SF Pro Display',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSimplifiedResults(RetirementResult res) {
    return Column(
      children: [
        // Retirement Corpus Needed - Minimal
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: deepBlue,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Retirement Corpus Needed',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        _currencyFull(math.max(0, res.corpusNeeded)),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black26,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildSimpleStat('Monthly SIP', _currency(math.max(0, res.monthlyRequired)), primaryGold),
                        const SizedBox(width: 12),
                        _buildSimpleStat('Yearly SIP', _currency(math.max(0, res.yearlyRequired)), successGreen),
                        const SizedBox(width: 12),
                        _buildSimpleStat('One Time', _currency(math.max(0, res.lumpSumNow)), Colors.orange),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _printResults(res),
                icon: const Icon(Icons.print, color: Colors.white, size: 20),
                tooltip: 'Print',
              ),
              IconButton(
                onPressed: () => _downloadPDF(res),
                icon: const Icon(Icons.download, color: Colors.white, size: 20),
                tooltip: 'Download',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Detailed Analysis - Minimal
        _buildDetailsSection(res),
      ],
    );
  }
  
  Widget _buildSimpleStat(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.black26,
                      blurRadius: 3,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSimpleDetailRow(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, color: primaryGold, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: deepBlue,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: deepBlue,
                shadows: [
                  Shadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildTableCell(String text, {bool isHeader = false}) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        style: TextStyle(
          fontSize: isHeader ? 14 : 13,
          fontWeight: isHeader ? FontWeight.w600 : FontWeight.normal,
          color: isHeader ? deepBlue : Colors.grey.shade800,
        ),
      ),
    );
  }

  Map<int, double> _calculateAccountBalances(RetirementResult res, double returnRate, int startAge, int retireAge) {
    final Map<int, double> balances = {};
    final monthlySip = res.monthlyRequired;
    final existingAmount = _double(_existingInvestmentCtrl, fallback: 0);
    final existingReturn = _double(_existingReturnCtrl, fallback: returnRate);
    
    double balance = existingAmount;
    final monthlyReturn = math.pow(1 + returnRate / 100, 1.0/12.0) - 1;
    
    for (int age = startAge; age <= retireAge; age++) {
      if (age == startAge) {
        balances[age] = balance;
        continue;
      }
      
      // Add 12 monthly SIPs for this year
      for (int month = 0; month < 12; month++) {
        balance = balance * (1 + monthlyReturn) + monthlySip;
      }
      
      balances[age] = balance;
    }
    
    return balances;
  }

  Widget _buildSimplifiedGraph(Map<int, double> baseline, Map<int, double> scenario50, Map<int, double> scenario100, int startAge, int retireAge) {
    final ages = List.generate(retireAge - startAge + 1, (i) => startAge + i);
    
    // Find max value for Y-axis
    final allValues = [...baseline.values, ...scenario50.values, ...scenario100.values];
    final maxValue = allValues.isEmpty ? 1000000.0 : allValues.reduce((a, b) => a > b ? a : b);
    final minValue = 0.0;
    
    // Create spots for each scenario
    final baselineSpots = ages.map((age) => FlSpot((age - startAge).toDouble(), baseline[age] ?? 0)).toList();
    final scenario50Spots = ages.map((age) => FlSpot((age - startAge).toDouble(), scenario50[age] ?? 0)).toList();
    final scenario100Spots = ages.map((age) => FlSpot((age - startAge).toDouble(), scenario100[age] ?? 0)).toList();
    
    return SizedBox(
      height: 300,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: (maxValue - minValue) / 4,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Colors.grey.withOpacity(0.2),
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 60,
                getTitlesWidget: (value, meta) {
                  return Text(
                    IndianCurrencyUtils.formatCurrencyFull(value).replaceAll('₹', ''),
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[600],
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: 5,
                getTitlesWidget: (value, meta) {
                  final age = startAge + value.toInt();
                  if (age % 5 == 0) {
                    return Text(
                      '$age',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[600],
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: true),
          lineBarsData: [
            // Baseline
            LineChartBarData(
              spots: baselineSpots,
              isCurved: true,
              color: retirementBlue,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: retirementBlue.withOpacity(0.1),
              ),
            ),
            // +50 BPS
            LineChartBarData(
              spots: scenario50Spots,
              isCurved: true,
              color: const Color(0xFF6366F1),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: const Color(0xFF6366F1).withOpacity(0.1),
              ),
            ),
            // +100 BPS
            LineChartBarData(
              spots: scenario100Spots,
              isCurved: true,
              color: const Color(0xFF8B5CF6),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: const Color(0xFF8B5CF6).withOpacity(0.1),
              ),
            ),
          ],
          minX: 0,
          maxX: (retireAge - startAge).toDouble(),
          minY: minValue,
          maxY: maxValue * 1.1,
          // Add vertical line at retirement age
          lineTouchData: LineTouchData(enabled: false),
          extraLinesData: ExtraLinesData(
            verticalLines: [
              VerticalLine(
                x: (retireAge - startAge).toDouble(),
                color: retirementBlue.withOpacity(0.5),
                strokeWidth: 2,
                dashArray: [5, 5],
                label: VerticalLineLabel(
                  show: true,
                  alignment: Alignment.topRight,
                  padding: const EdgeInsets.only(right: 4),
                  style: TextStyle(
                    color: retirementBlue,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceRow(String label, double balance, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: deepBlue,
          ),
        ),
        const Spacer(),
        Text(
          IndianCurrencyUtils.formatCurrencyFull(balance),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: deepBlue,
          ),
        ),
      ],
    );
  }
}

/// Animated result stat widget with dynamic highlighting
class _AnimatedResultStat extends StatefulWidget {
  final String label;
  final String value;
  final Color color;

  const _AnimatedResultStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  State<_AnimatedResultStat> createState() => _AnimatedResultStatState();
}

class _AnimatedResultStatState extends State<_AnimatedResultStat>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;
  String _previousValue = '';

  @override
  void initState() {
    super.initState();
    _previousValue = widget.value;
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );

    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    // Start animation loop
    _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_AnimatedResultStat oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _previousValue = oldWidget.value;
      _controller.forward(from: 0).then((_) {
        _controller.reverse();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.4 * _glowAnimation.value),
                blurRadius: 20 * _glowAnimation.value,
                spreadRadius: 3 * _glowAnimation.value,
              ),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  widget.color.withOpacity(0.25 * _glowAnimation.value),
                  widget.color.withOpacity(0.15),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: widget.color.withOpacity(0.6 + (0.4 * _glowAnimation.value)),
                width: 2.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: widget.color.withOpacity(0.95),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Text(
                    widget.value,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: widget.color,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Animated container for Detailed Analysis card
class _AnimatedDetailsCard extends StatefulWidget {
  final Widget child;

  const _AnimatedDetailsCard({required this.child});

  @override
  State<_AnimatedDetailsCard> createState() => _AnimatedDetailsCardState();
}

class _AnimatedDetailsCardState extends State<_AnimatedDetailsCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _shimmerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    // Start subtle shimmer animation
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white,
                primaryGold.withOpacity(0.02 + (0.03 * _shimmerAnimation.value)),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: primaryGold.withOpacity(0.2 + (0.1 * _shimmerAnimation.value)),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: primaryGold.withOpacity(0.15 + (0.1 * _shimmerAnimation.value)),
                blurRadius: 20,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: widget.child,
        );
      },
    );
  }
}

/// Animated detail row with pulsing effects for Detailed Analysis
class _AnimatedDetailRow extends StatefulWidget {
  final String label;
  final String value;
  final IconData icon;

  const _AnimatedDetailRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  State<_AnimatedDetailRow> createState() => _AnimatedDetailRowState();
}

class _AnimatedDetailRowState extends State<_AnimatedDetailRow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _shimmerAnimation;
  String _previousValue = '';

  @override
  void initState() {
    super.initState();
    _previousValue = widget.value;
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _shimmerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    // Start subtle pulsing animation
    _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_AnimatedDetailRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _previousValue = oldWidget.value;
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white,
                  primaryGold.withOpacity(0.03 * _shimmerAnimation.value),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: primaryGold.withOpacity(0.2 + (0.1 * _shimmerAnimation.value)),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: primaryGold.withOpacity(0.1 * _shimmerAnimation.value),
                  blurRadius: 12 * _shimmerAnimation.value,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        primaryGold.withOpacity(0.2),
                        primaryGold.withOpacity(0.1),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: primaryGold.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    widget.icon,
                    color: primaryGold,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: deepBlue.withOpacity(0.9),
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          deepBlue.withOpacity(0.1),
                          deepBlue.withOpacity(0.05),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: deepBlue.withOpacity(0.2),
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      widget.value,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: deepBlue,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Premium button widget with elegant design
class _PremiumButton extends StatefulWidget {
  final VoidCallback onPressed;
  final String label;

  const _PremiumButton({
    required this.onPressed,
    required this.label,
  });

  @override
  State<_PremiumButton> createState() => _PremiumButtonState();
}

class _PremiumButtonState extends State<_PremiumButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isPressed = true);
        _controller.forward();
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        _controller.reverse();
        widget.onPressed();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
        _controller.reverse();
      },
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    retirementBlue,
                    deepBlue,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: retirementBlue.withOpacity(0.35),
                    blurRadius: 16,
                    spreadRadius: 0,
                    offset: const Offset(0, 6),
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                    spreadRadius: 0,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 1.0,
                      fontFamily: 'SF Pro Display',
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// Simple formatter for numbers (ages, percentages) that adds Indian comma formatting
class _IndianNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Remove all non-digit characters
    String newText = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    
    if (newText.isEmpty) {
      return const TextEditingValue(text: '');
    }
    
    // Convert to number
    final number = int.tryParse(newText) ?? 0;
    
    // Format with Indian comma system
    String formatted;
    if (number >= 10000000) {
      // For crores: 1,23,45,678
      formatted = number.toString().replaceAllMapped(
        RegExp(r'(\d{2})(\d{2})(\d{2})(\d{3})'),
        (Match m) => '${m[1]},${m[2]},${m[3]},${m[4]}',
      );
    } else if (number >= 100000) {
      // For lakhs: 12,34,567
      formatted = number.toString().replaceAllMapped(
        RegExp(r'(\d{2})(\d{2})(\d{3})'),
        (Match m) => '${m[1]},${m[2]},${m[3]}',
      );
    } else if (number >= 1000) {
      // For thousands: 1,234
      formatted = number.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
      );
    } else {
      formatted = number.toString();
    }
    
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

