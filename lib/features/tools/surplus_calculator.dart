import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'surplus_calculator/models.dart';
import 'surplus_calculator/calculator_service.dart';
import 'surplus_calculator/widgets.dart';
import '../../shared/section_card.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SurplusCalculatorScreen extends ConsumerStatefulWidget {
  final String? clientId;
  
  const SurplusCalculatorScreen({super.key, this.clientId});

  @override
  ConsumerState<SurplusCalculatorScreen> createState() => _SurplusCalculatorScreenState();
}

class _SurplusCalculatorScreenState extends ConsumerState<SurplusCalculatorScreen> {
  // Inputs
  final TextEditingController _monthlyIncomeCtrl = TextEditingController(text: '100000');
  final TextEditingController _monthlyExpensesCtrl = TextEditingController(text: '50000');
  final TextEditingController _existingEMIsCtrl = TextEditingController(text: '15000');
  final TextEditingController _existingInvestmentsCtrl = TextEditingController(text: '1000000');
  final TextEditingController _taxPaymentsCtrl = TextEditingController(text: '120000');
  final TextEditingController _otherExpensesCtrl = TextEditingController(text: '60000');
  final TextEditingController _inflationCtrl = TextEditingController(text: '6');
  final TextEditingController _projectionYearsCtrl = TextEditingController(text: '10');
  final TextEditingController _investmentReturnCtrl = TextEditingController(text: '12');
  
  // State
  bool _isSaving = false;
  String? _clientId;

  @override
  void initState() {
    super.initState();
    _clientId = widget.clientId;
    _loadSavedData();
  }
  
  @override
  void dispose() {
    _monthlyIncomeCtrl.dispose();
    _monthlyExpensesCtrl.dispose();
    _existingEMIsCtrl.dispose();
    _existingInvestmentsCtrl.dispose();
    _taxPaymentsCtrl.dispose();
    _otherExpensesCtrl.dispose();
    _inflationCtrl.dispose();
    _projectionYearsCtrl.dispose();
    _investmentReturnCtrl.dispose();
    super.dispose();
  }
  
  Future<void> _loadSavedData() async {
    if (_clientId == null) return;
    
    try {
      final clientTools = await ref.read(clientUsedToolsProvider(_clientId!).future);
      
      // Find the most recent surplus calculator tool
      final surplusTools = clientTools.where((tool) => 
        tool.type == ToolType.surplus
      ).toList();
      
      if (surplusTools.isEmpty) return;
      
      // Sort by date (newest first)
      surplusTools.sort((a, b) => b.date.compareTo(a.date));
      final latestTool = surplusTools.first;
      
      // Load data if available
      if (latestTool.results != null) {
        final data = latestTool.results!;
        
        // Load inputs
        if (data['monthlyIncome'] != null) _monthlyIncomeCtrl.text = data['monthlyIncome'].toString();
        if (data['monthlyExpenses'] != null) _monthlyExpensesCtrl.text = data['monthlyExpenses'].toString();
        if (data['existingEMIs'] != null) _existingEMIsCtrl.text = data['existingEMIs'].toString();
        if (data['existingInvestments'] != null) _existingInvestmentsCtrl.text = data['existingInvestments'].toString();
        if (data['taxPayments'] != null) _taxPaymentsCtrl.text = data['taxPayments'].toString();
        if (data['otherExpenses'] != null) _otherExpensesCtrl.text = data['otherExpenses'].toString();
        if (data['inflationPercent'] != null) _inflationCtrl.text = data['inflationPercent'].toString();
        if (data['projectionYears'] != null) _projectionYearsCtrl.text = data['projectionYears'].toString();
        if (data['investmentReturnPercent'] != null) _investmentReturnCtrl.text = data['investmentReturnPercent'].toString();
        
        setState(() {});
      }
    } catch (e) {
      debugPrint('Error loading surplus calculator data: $e');
    }
  }
  
  Future<void> _saveResults(SurplusResult results) async {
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
      final firestoreService = ref.read(firestoreServiceProvider);
      
      // Create a map of inputs and results
      final Map<String, dynamic> data = {
        // Inputs
        'monthlyIncome': _double(_monthlyIncomeCtrl),
        'monthlyExpenses': _double(_monthlyExpensesCtrl),
        'existingEMIs': _double(_existingEMIsCtrl),
        'existingInvestments': _double(_existingInvestmentsCtrl),
        'taxPayments': _double(_taxPaymentsCtrl),
        'otherExpenses': _double(_otherExpensesCtrl),
        'inflationPercent': _double(_inflationCtrl),
        'projectionYears': _int(_projectionYearsCtrl),
        'investmentReturnPercent': _double(_investmentReturnCtrl),
        
        // Results
        'monthlySurplus': results.monthlySurplus,
        'annualSurplus': results.annualSurplus,
        'projectedSavings': results.projectedSavings,
        'totalExpenses': results.totalExpenses,
        'savingsRatio': results.savingsRatio,
        'calculatedAt': DateTime.now().toIso8601String(),
      };
      
      // Save as a used tool
      final usedTool = UsedTool(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: ToolType.surplus,
        date: DateTime.now(),
        notes: 'Cash Surplus Calculator',
        results: data,
      );
      
      await firestoreService.addClientUsedTool(_clientId!, usedTool);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cash surplus calculation saved successfully')),
      );
      
      // Refresh client tools
      ref.invalidate(clientUsedToolsProvider(_clientId!));
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving cash surplus calculation: $e')),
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

  String _percent(double v) {
    return '${v.toStringAsFixed(1)}%';
  }

  // Core calculations
  SurplusCalculatorService _svc = SurplusCalculatorService();

  SurplusResult _compute() {
    final inputs = SurplusInputs(
      monthlyIncome: _double(_monthlyIncomeCtrl, fallback: 0),
      monthlyExpenses: _double(_monthlyExpensesCtrl, fallback: 0),
      existingEMIs: _double(_existingEMIsCtrl, fallback: 0),
      existingInvestments: _double(_existingInvestmentsCtrl, fallback: 0),
      taxPayments: _double(_taxPaymentsCtrl, fallback: 0),
      otherExpenses: _double(_otherExpensesCtrl, fallback: 0),
      inflationPercent: _double(_inflationCtrl, fallback: 6),
      projectionYears: _int(_projectionYearsCtrl, fallback: 10),
      investmentReturnPercent: _double(_investmentReturnCtrl, fallback: 12),
    );
    return _svc.compute(inputs);
  }

  @override
  Widget build(BuildContext context) {
    final res = _compute();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cash Surplus Calculator'),
        actions: [
          if (_clientId != null)
            _isSaving
              ? const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.save),
                  tooltip: 'Save Results',
                  onPressed: () => _saveResults(res),
                ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 1100;
          final summary = SectionCard(
            title: 'Monthly Cash Surplus',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currency(math.max(0, res.monthlySurplus)),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  SummaryStat(label: 'Annual', value: _currency(res.annualSurplus)),
                  const SizedBox(width: 12),
                  SummaryStat(label: 'Savings Ratio', value: _percent(res.savingsRatio * 100)),
                  const SizedBox(width: 12),
                  SummaryStat(label: '${_int(_projectionYearsCtrl)}yr Projection', value: _currency(res.projectedSavings)),
                ]),
              ],
            ),
          );

          final inputs = SectionCard(
            title: 'Cash Flow Analysis',
            subtitle: 'Analyze your income, expenses and surplus',
            child: Column(
              children: [
                _row2(
                  CurrencyField(label: 'Monthly Income', controller: _monthlyIncomeCtrl, onChanged: (_) => setState(() {})),
                  CurrencyField(label: 'Monthly Expenses', controller: _monthlyExpensesCtrl, onChanged: (_) => setState(() {})),
                ),
                const SizedBox(height: 12),
                _row2(
                  CurrencyField(label: 'Existing EMIs', controller: _existingEMIsCtrl, onChanged: (_) => setState(() {})),
                  CurrencyField(label: 'Existing Investments', controller: _existingInvestmentsCtrl, onChanged: (_) => setState(() {})),
                ),
                const SizedBox(height: 12),
                _row2(
                  CurrencyField(label: 'Annual Tax Payments', controller: _taxPaymentsCtrl, onChanged: (_) => setState(() {})),
                  CurrencyField(label: 'Annual Other Expenses', controller: _otherExpensesCtrl, onChanged: (_) => setState(() {})),
                ),
                const SizedBox(height: 12),
                _row2(
                  PercentSliderField(
                    label: 'Inflation %',
                    controller: _inflationCtrl,
                    min: 0,
                    max: 10,
                    divisions: 40,
                    onChanged: (_) => setState(() {}),
                  ),
                  PercentSliderField(
                    label: 'Investment Return %',
                    controller: _investmentReturnCtrl,
                    min: 0,
                    max: 20,
                    divisions: 40,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 12),
                _row2(
                  NumberField(label: 'Projection Years', controller: _projectionYearsCtrl, onChanged: (_) => setState(() {})),
                  const SizedBox.shrink(),
                ),
              ],
            ),
          );

          final details = SectionCard(
            title: 'Yearly Projections',
            child: ProjectionTable(
              projections: res.yearlyProjections,
              formatCurrency: _currency,
            ),
          );

          if (!isWide) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  summary.animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, curve: Curves.easeOut),
                  const SizedBox(height: 16),
                  inputs,
                  const SizedBox(height: 16),
                  details.animate().fadeIn(duration: 350.ms, delay: 100.ms).slideY(begin: 0.05),
                ],
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left: Inputs only (scrollable)
                Expanded(
                  flex: 3,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [inputs],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Right: Summary + Details stacked (scrollable)
                Expanded(
                  flex: 2,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        summary.animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, curve: Curves.easeOut),
                        const SizedBox(height: 16),
                        details.animate().fadeIn(duration: 350.ms, delay: 100.ms).slideY(begin: 0.05),
                      ],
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
}
