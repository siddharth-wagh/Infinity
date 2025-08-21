import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'education_calculator/models.dart';
import 'education_calculator/calculator_service.dart';
import 'education_calculator/widgets.dart';
import '../../shared/section_card.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'package:flutter_animate/flutter_animate.dart';

class EducationCalculatorScreen extends ConsumerStatefulWidget {
  final String? clientId;
  
  const EducationCalculatorScreen({super.key, this.clientId});

  @override
  ConsumerState<EducationCalculatorScreen> createState() => _EducationCalculatorScreenState();
}

class _EducationCalculatorScreenState extends ConsumerState<EducationCalculatorScreen> {
  // Inputs
  final TextEditingController _childAgeCtrl = TextEditingController(text: '10');
  final TextEditingController _educationStartAgeCtrl = TextEditingController(text: '18');
  final TextEditingController _annualCostTodayCtrl = TextEditingController(text: '300000');
  final TextEditingController _existingInvestmentCtrl = TextEditingController(text: '500000');
  final TextEditingController _existingReturnCtrl = TextEditingController(text: '12.5');
  final TextEditingController _preEduReturnCtrl = TextEditingController(text: '15');
  final TextEditingController _inflationCtrl = TextEditingController(text: '6');
  final TextEditingController _educationDurationCtrl = TextEditingController(text: '4');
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
    _childAgeCtrl.dispose();
    _educationStartAgeCtrl.dispose();
    _annualCostTodayCtrl.dispose();
    _existingInvestmentCtrl.dispose();
    _existingReturnCtrl.dispose();
    _preEduReturnCtrl.dispose();
    _inflationCtrl.dispose();
    _educationDurationCtrl.dispose();
    _stepUpPerYearCtrl.dispose();
    _stepUpPercentCtrl.dispose();
    super.dispose();
  }
  
  Future<void> _loadSavedData() async {
    if (_clientId == null) return;
    
    try {
      final clientTools = await ref.read(clientUsedToolsProvider(_clientId!).future);
      
      // Find the most recent education calculator tool
      final educationTools = clientTools.where((tool) => 
        tool.type == ToolType.other && 
        (tool.notes?.contains('Education Calculator') ?? false)
      ).toList();
      
      if (educationTools.isEmpty) return;
      
      // Sort by date (newest first)
      educationTools.sort((a, b) => b.date.compareTo(a.date));
      final latestTool = educationTools.first;
      
      // Load data if available
      if (latestTool.results != null) {
        final data = latestTool.results!;
        
        // Load inputs
        if (data['childAge'] != null) _childAgeCtrl.text = data['childAge'].toString();
        if (data['educationStartAge'] != null) _educationStartAgeCtrl.text = data['educationStartAge'].toString();
        if (data['annualCostToday'] != null) _annualCostTodayCtrl.text = data['annualCostToday'].toString();
        if (data['existingAmount'] != null) _existingInvestmentCtrl.text = data['existingAmount'].toString();
        if (data['existingReturnPercent'] != null) _existingReturnCtrl.text = data['existingReturnPercent'].toString();
        if (data['preEduReturnPercent'] != null) _preEduReturnCtrl.text = data['preEduReturnPercent'].toString();
        if (data['inflationPercent'] != null) _inflationCtrl.text = data['inflationPercent'].toString();
        if (data['educationDurationYears'] != null) _educationDurationCtrl.text = data['educationDurationYears'].toString();
        if (data['stepUpPerYear'] != null) _stepUpPerYearCtrl.text = data['stepUpPerYear'].toString();
        if (data['stepUpPercent'] != null) _stepUpPercentCtrl.text = data['stepUpPercent'].toString();
        
        setState(() {});
      }
    } catch (e) {
      debugPrint('Error loading education calculator data: $e');
    }
  }
  
  Future<void> _saveResults(EducationResult results) async {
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
        'childAge': _int(_childAgeCtrl),
        'educationStartAge': _int(_educationStartAgeCtrl),
        'annualCostToday': _double(_annualCostTodayCtrl),
        'existingAmount': _double(_existingInvestmentCtrl),
        'existingReturnPercent': _double(_existingReturnCtrl),
        'preEduReturnPercent': _double(_preEduReturnCtrl),
        'inflationPercent': _double(_inflationCtrl),
        'educationDurationYears': _int(_educationDurationCtrl),
        'stepUpPerYear': _double(_stepUpPerYearCtrl),
        'stepUpPercent': _double(_stepUpPercentCtrl),
        
        // Results
        'totalCostOverDuration': results.totalCostOverDuration,
        'annualCostAtStart': results.annualCostAtStart,
        'monthlyRequired': results.monthlyRequired,
        'yearlyRequired': results.yearlyRequired,
        'lumpSumNow': results.lumpSumNow,
        'shortfall': results.shortfall,
        'fvExisting': results.fvExisting,
        'yearsToStart': results.yearsToStart,
        'calculatedAt': DateTime.now().toIso8601String(),
      };
      
      // Save as a used tool
      final usedTool = UsedTool(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: ToolType.other, // Using 'other' since there's no specific education type
        date: DateTime.now(),
        notes: 'Education Calculator',
        results: data,
      );
      
      await firestoreService.addClientUsedTool(_clientId!, usedTool);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Education calculation saved successfully')),
      );
      
      // Refresh client tools
      ref.invalidate(clientUsedToolsProvider(_clientId!));
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving education calculation: $e')),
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
  EducationCalculatorService _svc = EducationCalculatorService();

  EducationResult _compute() {
    final inputs = EducationInputs(
      childAge: _int(_childAgeCtrl, fallback: 10),
      educationStartAge: _int(_educationStartAgeCtrl, fallback: 18),
      annualCostToday: _double(_annualCostTodayCtrl, fallback: 0),
      inflationPercent: _double(_inflationCtrl, fallback: 6),
      preEduReturnPercent: _double(_preEduReturnCtrl, fallback: 12),
      existingAmount: _double(_existingInvestmentCtrl, fallback: 0),
      existingReturnPercent: _double(_existingReturnCtrl, fallback: 10),
      educationDurationYears: _int(_educationDurationCtrl, fallback: 4),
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
        title: const Text('Child Education Planning'),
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
            title: 'Education Fund Required',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currency(math.max(0, res.totalCostOverDuration)),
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
            title: 'Life Goal • Child Education',
            subtitle: 'Inputs to estimate education costs and required savings',
            child: Column(
              children: [
                _row2(
                  NumberField(label: 'Child\'s Age', controller: _childAgeCtrl, onChanged: (_) => setState(() {})),
                  NumberField(label: 'Education Start Age', controller: _educationStartAgeCtrl, onChanged: (_) => setState(() {})),
                ),
                const SizedBox(height: 12),
                _row2(
                  CurrencyField(label: 'Annual Cost Today', controller: _annualCostTodayCtrl, onChanged: (_) => setState(() {})),
                  NumberField(label: 'Education Duration (Years)', controller: _educationDurationCtrl, onChanged: (_) => setState(() {})),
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
                  PercentSliderField(
                    label: 'Pre-Education Return %',
                    controller: _preEduReturnCtrl,
                    min: 0,
                    max: 20,
                    divisions: 40,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 12),
                _row2(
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
                  const SizedBox.shrink(),
                ),
              ],
            ),
          );

          final details = SectionCard(
            title: 'Details',
            child: Column(
              children: [
                KeyValueTile(label: 'Years to Education Start', value: '${res.yearsToStart} years'),
                KeyValueTile(label: 'Annual Cost at Start', value: _currency(res.annualCostAtStart)),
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
