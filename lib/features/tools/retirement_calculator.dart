import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'retirement_calculator/models.dart';
import 'retirement_calculator/calculator_service.dart';
import 'retirement_calculator/widgets.dart';
import '../../shared/section_card.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'package:flutter_animate/flutter_animate.dart';

class RetirementCalculatorScreen extends ConsumerStatefulWidget {
  final String? clientId;
  
  const RetirementCalculatorScreen({super.key, this.clientId});

  @override
  ConsumerState<RetirementCalculatorScreen> createState() => _RetirementCalculatorScreenState();
}

class _RetirementCalculatorScreenState extends ConsumerState<RetirementCalculatorScreen> {
  // Inputs
  final TextEditingController _presentAgeCtrl = TextEditingController(text: '40');
  final TextEditingController _retireAgeCtrl = TextEditingController(text: '60');
  final TextEditingController _monthlyExpenseTodayCtrl = TextEditingController(text: '58000');
  final TextEditingController _existingInvestmentCtrl = TextEditingController(text: '1000000');
  final TextEditingController _existingReturnCtrl = TextEditingController(text: '12.5');
  final TextEditingController _preRetReturnCtrl = TextEditingController(text: '15');
  final TextEditingController _inflationCtrl = TextEditingController(text: '6');
  final TextEditingController _postRetReturnCtrl = TextEditingController(text: '8');
  final TextEditingController _lifeExpectancyCtrl = TextEditingController(text: '85');
  final TextEditingController _stepUpPerYearCtrl = TextEditingController(text: '0'); // optional
  final TextEditingController _stepUpPercentCtrl = TextEditingController(text: '0'); // optional
  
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
    _presentAgeCtrl.dispose();
    _retireAgeCtrl.dispose();
    _monthlyExpenseTodayCtrl.dispose();
    _existingInvestmentCtrl.dispose();
    _existingReturnCtrl.dispose();
    _preRetReturnCtrl.dispose();
    _inflationCtrl.dispose();
    _postRetReturnCtrl.dispose();
    _lifeExpectancyCtrl.dispose();
    _stepUpPerYearCtrl.dispose();
    _stepUpPercentCtrl.dispose();
    super.dispose();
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
      final firestoreService = ref.read(firestoreServiceProvider);
      
      // Create a map of inputs and results
      final Map<String, dynamic> data = {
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
      
      // Save as a used tool
      final usedTool = UsedTool(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: ToolType.risk,
        date: DateTime.now(),
        notes: 'Retirement Calculator',
        results: data,
      );
      
      await firestoreService.addClientUsedTool(_clientId!, usedTool);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Retirement calculation saved successfully')),
      );
      
      // Refresh client tools
      ref.invalidate(clientUsedToolsProvider(_clientId!));
      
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

  // Core calculations
  RetirementCalculatorService _svc = RetirementCalculatorService();

  RetirementResult _compute() {
    final inputs = RetirementInputs(
      presentAge: _int(_presentAgeCtrl, fallback: 30),
      retireAge: _int(_retireAgeCtrl, fallback: 60),
      lifeExpectancy: _int(_lifeExpectancyCtrl, fallback: 85),
      monthlyExpenseToday: _double(_monthlyExpenseTodayCtrl, fallback: 0),
      inflationPercent: _double(_inflationCtrl, fallback: 6),
      preRetReturnPercent: _double(_preRetReturnCtrl, fallback: 12),
      existingAmount: _double(_existingInvestmentCtrl, fallback: 0),
      existingReturnPercent: _double(_existingReturnCtrl, fallback: 10),
      postRetReturnPercent: _double(_postRetReturnCtrl, fallback: 6),
      stepUpPerYear: _double(_stepUpPerYearCtrl, fallback: 0),
      stepUpPercent: _double(_stepUpPercentCtrl, fallback: 0),
    );
    return _svc.compute(inputs);
  }

  @override
  Widget build(BuildContext context) {
    final res = _compute();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plan Your Retirement'),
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
            title: 'Recommended Retirement Kitty',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currency(math.max(0, res.corpusNeeded)),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  SummaryStat(label: 'Monthly', value: _currency(math.max(0, res.monthlyRequired))),
                  const SizedBox(width: 12),
                  SummaryStat(label: 'Yearly', value: _currency(math.max(0, res.yearlyRequired))),
                  const SizedBox(width: 12),
                  SummaryStat(label: 'One Time', value: _currency(math.max(0, res.lumpSumNow))),
                ]),
              ],
            ),
          );

          final inputs = SectionCard(
            title: 'Life Goal • Retirement',
            subtitle: 'Inputs to estimate your retirement corpus and required savings',
            child: Column(
              children: [
                _row2(
                  NumberField(label: 'Present Age', controller: _presentAgeCtrl, onChanged: (_) => setState(() {})),
                  NumberField(label: 'Retirement Age', controller: _retireAgeCtrl, onChanged: (_) => setState(() {})),
                ),
                const SizedBox(height: 12),
                _row2(
                  CurrencyField(label: 'Monthly Expenses Today', controller: _monthlyExpenseTodayCtrl, onChanged: (_) => setState(() {})),
                  PercentSliderField(
                    label: 'Expected Returns % (Pre-Retirement)',
                    controller: _preRetReturnCtrl,
                    min: 0,
                    max: 20,
                    divisions: 40,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 12),
                _row2(
                  CurrencyField(label: 'Existing Investments', controller: _existingInvestmentCtrl, onChanged: (_) => setState(() {})),
                  PercentSliderField(
                    label: 'Existing Investments Return %',
                    controller: _existingReturnCtrl,
                    min: 0,
                    max: 20,
                    divisions: 40,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 12),
                _row2(
                  PercentSliderField(label: 'Inflation %', controller: _inflationCtrl, min: 0, max: 10, divisions: 40, onChanged: (_) => setState(() {})),
                  PercentSliderField(label: 'Post-Retirement Return %', controller: _postRetReturnCtrl, min: 0, max: 12, divisions: 48, onChanged: (_) => setState(() {})),
                ),
                const SizedBox(height: 12),
                _row2(
                  NumberField(label: 'Life Expectancy (years)', controller: _lifeExpectancyCtrl, onChanged: (_) => setState(() {})),
                  Row(children: [
                    Expanded(child: CurrencyField(label: 'Step-up per Year', controller: _stepUpPerYearCtrl, onChanged: (_) => setState(() {}))),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 120,
                      child: PercentSliderField(
                        label: 'Step-up %',
                        controller: _stepUpPercentCtrl,
                        min: 0,
                        max: 30,
                        divisions: 60,
                        fixedDisplayWidth: 80,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ]),
                ),
              ],
            ),
          );

          final details = SectionCard(
            title: 'Details',
            child: Column(
              children: [
                KeyValueTile(label: 'Years to Retirement', value: '${res.yearsToRetire} years'),
                KeyValueTile(label: 'Monthly expenses in Retirement Year', value: _currency(res.monthlyExpenseAtRet)),
                KeyValueTile(label: 'Future value of Existing Investment', value: _currency(res.fvExisting)),
                KeyValueTile(label: 'Shortfall / Surplus to Target', value: _currency(res.shortfall)),
              ],
            ),
          );

          if (!isWide) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  summary.animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, curve: Curves.easeOut),
                  const SizedBox(height: 16),
                  details.animate().fadeIn(duration: 350.ms, delay: 100.ms).slideY(begin: 0.05),
                  const SizedBox(height: 16),
                  inputs,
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

}


