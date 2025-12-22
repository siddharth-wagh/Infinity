import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import 'dart:math' as math;
import 'child_education_calculator/models.dart';
import 'child_education_calculator/calculator_service.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../shared/uppercase_text_formatter.dart';
import '../../shared/indian_currency_formatter.dart';
import '../../shared/formatters/indian_number_formatter.dart' as formatter;
import '../../shared/indian_currency_utils.dart';
import '../../shared/widgets/dynamic_number_highlight.dart';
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
const Color educationIndigo = Color(0xFF6366F1);

class ChildEducationCalculatorNewScreen extends ConsumerStatefulWidget {
  final String? clientId;
  
  const ChildEducationCalculatorNewScreen({super.key, this.clientId});

  @override
  ConsumerState<ChildEducationCalculatorNewScreen> createState() => _ChildEducationCalculatorNewScreenState();
}

// Model to hold controllers for each child
class _ChildDataNew {
  final String id;
  final TextEditingController childNameCtrl;
  final TextEditingController childAgeCtrl;
  final TextEditingController rateOfReturnCtrl;
  final TextEditingController currentValue8th10thCtrl;
  final TextEditingController currentValue11th12thCtrl;
  final TextEditingController currentValueGraduationCtrl;
  final TextEditingController currentValuePostGradCtrl;
  List<Map<String, dynamic>> customGoals;
  Map<String, TextEditingController> customGoalControllers;
  Set<String> removedOriginalGoals;

  _ChildDataNew({
    required this.id,
    required this.childNameCtrl,
    required this.childAgeCtrl,
    required this.rateOfReturnCtrl,
    required this.currentValue8th10thCtrl,
    required this.currentValue11th12thCtrl,
    required this.currentValueGraduationCtrl,
    required this.currentValuePostGradCtrl,
    List<Map<String, dynamic>>? customGoals,
    Map<String, TextEditingController>? customGoalControllers,
    Set<String>? removedOriginalGoals,
  }) : customGoals = customGoals ?? [],
       customGoalControllers = customGoalControllers ?? {},
       removedOriginalGoals = removedOriginalGoals ?? {};

  void dispose() {
    childNameCtrl.dispose();
    childAgeCtrl.dispose();
    rateOfReturnCtrl.dispose();
    currentValue8th10thCtrl.dispose();
    currentValue11th12thCtrl.dispose();
    currentValueGraduationCtrl.dispose();
    currentValuePostGradCtrl.dispose();
    for (var controller in customGoalControllers.values) {
      controller.dispose();
    }
  }
}

class _ChildEducationCalculatorNewScreenState extends ConsumerState<ChildEducationCalculatorNewScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  String? _clientId;
  Client? _selectedClient;
  
  // List of children
  List<_ChildDataNew> _children = [];

  @override
  void initState() {
    super.initState();
    _clientId = widget.clientId;
    _addChild(); // Add first child by default
    _loadClientData();
    _setupAutoCalculations();
  }

  @override
  void dispose() {
    for (var child in _children) {
      child.dispose();
    }
    super.dispose();
  }

  void _addChild() {
    setState(() {
      final childId = DateTime.now().millisecondsSinceEpoch.toString();
      final newChild = _ChildDataNew(
        id: childId,
        childNameCtrl: TextEditingController(text: 'Child ${_children.length + 1}'),
        childAgeCtrl: TextEditingController(),
        rateOfReturnCtrl: TextEditingController(),
        currentValue8th10thCtrl: TextEditingController(),
        currentValue11th12thCtrl: TextEditingController(),
        currentValueGraduationCtrl: TextEditingController(),
        currentValuePostGradCtrl: TextEditingController(),
      );
      
      // Set default values for the new child
      newChild.childAgeCtrl.text = '1';
      newChild.rateOfReturnCtrl.text = '15';
      newChild.currentValue8th10thCtrl.text = '300000';
      newChild.currentValue11th12thCtrl.text = '500000';
      newChild.currentValueGraduationCtrl.text = '1600000';
      newChild.currentValuePostGradCtrl.text = '2000000';
      
      // Setup listeners
      newChild.childAgeCtrl.addListener(() => _calculateResults());
      newChild.rateOfReturnCtrl.addListener(() => _calculateResults());
      newChild.currentValue8th10thCtrl.addListener(() => _calculateResults());
      newChild.currentValue11th12thCtrl.addListener(() => _calculateResults());
      newChild.currentValueGraduationCtrl.addListener(() => _calculateResults());
      newChild.currentValuePostGradCtrl.addListener(() => _calculateResults());
      
      _children.add(newChild);
    });
  }

  void _removeChild(String childId) {
    setState(() {
      final index = _children.indexWhere((c) => c.id == childId);
      if (index != -1) {
        _children[index].dispose();
        _children.removeAt(index);
      }
      _calculateResults();
    });
  }

  void _setupAutoCalculations() {
    // Setup auto-calculations for each child
    // Individual rate of return listeners are set up in _addChild()
  }

  void _setDefaultValues() {
    // Default values are set per child in _addChild()
  }

  void _onAgeChanged(String goal, int age) {
    // Update the appropriate age based on goal
    setState(() {
      // Recalculate with new age
      _calculateResults();
    });
  }

  void _onCurrentValueChanged(String goal, double currentValue, _ChildDataNew child) {
    // Update the appropriate current value based on goal
    setState(() {
      if (goal.contains('8th') || goal.contains('10th')) {
        child.currentValue8th10thCtrl.text = currentValue.toString();
      } else if (goal.contains('11th') || goal.contains('12th')) {
        child.currentValue11th12thCtrl.text = currentValue.toString();
      } else if (goal.contains('Graduation')) {
        child.currentValueGraduationCtrl.text = currentValue.toString();
      } else if (goal.contains('Post')) {
        child.currentValuePostGradCtrl.text = currentValue.toString();
      }
      // Recalculate with new current value
      _calculateResults();
    });
  }

  void _calculateResults() {
    // This method triggers a rebuild by calling setState
    // The _compute() method will be called in the build method
    setState(() {});
  }

  void _addNewGoal(_ChildDataNew child) {
    showDialog(
      context: context,
      builder: (context) {
        final nameController = TextEditingController();
        final startAgeController = TextEditingController();
        final endAgeController = TextEditingController();
        final costController = TextEditingController();
        
        return AlertDialog(
          title: const Text('Add New Education Goal'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Goal Name',
                    hintText: 'e.g., PhD, MBA, Professional Course',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: startAgeController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Start Age',
                          hintText: 'e.g., 22',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: endAgeController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'End Age',
                          hintText: 'e.g., 28',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: costController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    IndianCurrencyFormatter(),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Current Cost (₹)',
                    hintText: 'e.g., 500000',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty && 
                    startAgeController.text.isNotEmpty && 
                    endAgeController.text.isNotEmpty &&
                    costController.text.isNotEmpty) {
                  final startAge = int.tryParse(startAgeController.text) ?? 25;
                  final endAge = int.tryParse(endAgeController.text) ?? 25;
                  
                  // Validate that end age is greater than start age
                  if (endAge <= startAge) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('End age must be greater than start age'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }
                  
                  final goalId = DateTime.now().millisecondsSinceEpoch.toString();
                  // Remove commas before parsing (IndianCurrencyFormatter adds commas)
                  final costText = costController.text.replaceAll(',', '');
                  final currentCost = double.tryParse(costText) ?? 500000;
                  
                  setState(() {
                    // Create controller for this goal
                    final controller = TextEditingController(text: currentCost.toStringAsFixed(0));
                    child.customGoalControllers[goalId] = controller;
                    
                    child.customGoals.add({
                      'id': goalId,
                      'name': nameController.text,
                      'startAge': startAge,
                      'endAge': endAge,
                      'age': endAge, // Keep for backward compatibility with calculations
                      'currentCost': currentCost,
                      'controller': controller, // Add controller directly to goal
                    });
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Add Goal'),
            ),
          ],
        );
      },
    );
  }

  void _removeGoal(String goalId, _ChildDataNew child) {
    setState(() {
      child.customGoals.removeWhere((goal) => goal['id'] == goalId);
      
      // Dispose and remove the controller
      if (child.customGoalControllers.containsKey(goalId)) {
        child.customGoalControllers[goalId]!.dispose();
        child.customGoalControllers.remove(goalId);
      }
    });
  }

  void _removeOriginalGoal(String goalId, _ChildDataNew child) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Goal'),
        content: Text('Are you sure you want to remove this education goal?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                child.removedOriginalGoals.add(goalId);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Goal removed successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  // Removed - use _addNewGoal(child) instead

  void _removeCustomGoal(String goalId, _ChildDataNew child) {
    setState(() {
      child.customGoals.removeWhere((goal) => goal['id'] == goalId);
      
      // Dispose and remove the controller
      if (child.customGoalControllers.containsKey(goalId)) {
        child.customGoalControllers[goalId]!.dispose();
        child.customGoalControllers.remove(goalId);
      }
    });
  }

  double _calculateCustomGoalMonthlySip(Map<String, dynamic> goal, _ChildDataNew child) {
    final childAge = int.tryParse(child.childAgeCtrl.text.trim()) ?? 1;
    final rateOfReturn = double.tryParse(child.rateOfReturnCtrl.text.trim()) ?? 15.0;
    final goalAge = int.tryParse(goal['age'].toString()) ?? 0;
    // Remove commas before parsing (IndianCurrencyFormatter adds commas)
    final costText = goal['controller'].text.trim().replaceAll(',', '');
    final currentCost = double.tryParse(costText) ?? 0.0;
    final remainingYears = goalAge - childAge;
    
    // Calculate future value using 10% education inflation (same as original calculator)
    // Excel Formula: =FV(10%, remainingYears, , -currentCost)
    final double educationInflation = 0.10;
    final double futureCost = _calculateFV(educationInflation, remainingYears, 0, -currentCost);
    
    // Calculate monthly SIP using Excel PMT formula
    // Excel Formula: =PMT(rate%/12, remainingYears*12, , -futureCost, 0)
    final double monthlyRate = rateOfReturn / 12 / 100;
    final double monthlySip = _calculatePMT(monthlyRate, remainingYears * 12, 0, -futureCost, 0);
    
    return monthlySip.abs();
  }
  
  // Helper method to calculate Future Value (Excel FV function)
  double _calculateFV(double rate, int nper, double pmt, double pv) {
    if (rate == 0) {
      return -(pv + pmt * nper);
    }
    final double futureValue = -pv * math.pow(1 + rate, nper) - pmt * ((math.pow(1 + rate, nper) - 1) / rate);
    return futureValue;
  }
  
  // Helper method to calculate Payment (Excel PMT function)
  double _calculatePMT(double rate, int nper, double pv, double fv, int type) {
    if (rate == 0) {
      return -(pv + fv) / nper;
    }
    final double pmt = -(pv * math.pow(1 + rate, nper) + fv) / (((math.pow(1 + rate, nper) - 1) / rate) * (1 + rate * type));
    return pmt;
  }

  double _calculateTotalMonthlySip(ChildEducationResult result, _ChildDataNew child) {
    double total = 0.0;
    
    // Add original goals monthly SIP (only if not removed)
    if (!child.removedOriginalGoals.contains('8th10th')) {
      total += result.stage8th10th.monthlySip;
    }
    if (!child.removedOriginalGoals.contains('11th12th')) {
      total += result.stage11th12th.monthlySip;
    }
    if (!child.removedOriginalGoals.contains('graduation')) {
      total += result.stageGraduation.monthlySip;
    }
    if (!child.removedOriginalGoals.contains('postgrad')) {
      total += result.stagePostGrad.monthlySip;
    }
    
    // Add custom goals monthly SIP
    for (var goal in child.customGoals) {
      total += _calculateCustomGoalMonthlySip(goal, child);
    }
    
    return total;
  }

  Widget _buildCustomGoalEnhancedRow(Map<String, dynamic> goal, _ChildDataNew child) {
    final childAge = int.tryParse(child.childAgeCtrl.text.trim()) ?? 1;
    final goalAge = int.tryParse(goal['age'].toString()) ?? 0;
    // Remove commas before parsing (IndianCurrencyFormatter adds commas)
    final costText = goal['controller'].text.trim().replaceAll(',', '');
    final currentCost = double.tryParse(costText) ?? 0.0;
    final remainingYears = goalAge - childAge;
    
    // Calculate future value using 10% education inflation
    final double educationInflation = 0.10;
    final double futureCost = _calculateFV(educationInflation, remainingYears, 0, -currentCost);
    final monthlySip = _calculateCustomGoalMonthlySip(goal, child);
    
    // Display age range if both start and end ages exist
    final startAge = goal['startAge'];
    final endAge = goal['endAge'];
    final ageDisplay = (startAge != null && endAge != null && startAge != endAge)
        ? '$startAge-$endAge'
        : goalAge.toString();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: subtleGrey.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: primaryGold,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    goal['name'],
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: deepBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              ageDisplay,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: subtleGrey,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: TextField(
              controller: goal['controller'],
              keyboardType: TextInputType.number,
              inputFormatters: [
                IndianCurrencyFormatter(),
              ],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: deepBlue,
              ),
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide(color: subtleGrey.withOpacity(0.3)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide(color: subtleGrey.withOpacity(0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide(color: primaryGold, width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                hintText: 'Enter amount',
                hintStyle: TextStyle(
                  fontSize: 14,
                  color: subtleGrey,
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              formatter.IndianNumberFormatter.formatReadable(futureCost),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: deepBlue,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              formatter.IndianNumberFormatter.formatReadable(monthlySip),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: successGreen,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 1,
            child: IconButton(
              onPressed: () => _removeCustomGoal(goal['id'], child),
              icon: Icon(Icons.close, size: 16, color: errorRed),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomGoalRow(Map<String, dynamic> goal, _ChildDataNew child) {
    final childAge = int.tryParse(child.childAgeCtrl.text.trim()) ?? 1;
    final rateOfReturn = double.tryParse(child.rateOfReturnCtrl.text.trim()) ?? 15.0;
    final goalAge = goal['age'] as int;
    final currentCost = goal['currentCost'] as double;
    final remainingYears = goalAge - childAge;
    
    // Calculate future value using 10% education inflation (same as original calculator)
    final double educationInflation = 0.10;
    final double futureCost = _calculateFV(educationInflation, remainingYears, 0, -currentCost);
    final monthlySip = _calculateCustomGoalMonthlySip(goal, child);
    
    // Display age range if both start and end ages exist
    final startAge = goal['startAge'];
    final endAge = goal['endAge'];
    final ageDisplay = (startAge != null && endAge != null && startAge != endAge)
        ? '$startAge-$endAge'
        : goalAge.toString();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFFE0E0E0),
            width: 0.3,
          ),
        ),
      ),
      child: Row(
        children: [
          // Goal column - Match original styling exactly
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: const Color(0xFFE0E0E0),
                    width: 0.3,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      goal['name'],
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _removeCustomGoal(goal['id'], child),
                    icon: const Icon(Icons.close, size: 18, color: Colors.red),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ),
          
          // Age column - Match original styling exactly
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: const Color(0xFFE0E0E0),
                    width: 0.3,
                  ),
                ),
              ),
              child: Text(
                ageDisplay,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5F6368),
                  letterSpacing: 0.2,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          
          // Current Value column - Make it editable like original rows
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: const Color(0xFFE0E0E0),
                    width: 0.3,
                  ),
                ),
              ),
              child: TextField(
                controller: child.customGoalControllers[goal['id']],
                keyboardType: TextInputType.number,
                inputFormatters: [
                  IndianCurrencyFormatter(),
                ],
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5F6368),
                  letterSpacing: 0.2,
                ),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 0.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 0.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFF1A73E8), width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  hintText: 'Enter amount',
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF9AA0A6),
                  ),
                ),
                onChanged: (value) {
                  final newValue = IndianCurrencyFormatter.extractValue(value);
                  setState(() {
                    goal['currentCost'] = newValue;
                  });
                },
              ),
            ),
          ),
          
          // Future Value column - Match original styling exactly
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: const Color(0xFFE0E0E0),
                    width: 0.3,
                  ),
                ),
              ),
              child: Text(
                _formatCurrency(futureCost),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5F6368),
                  letterSpacing: 0.2,
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ),
          
          // SIP Monthly column - Match original styling exactly with blue accent
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFFF8F9FA),
                    const Color(0xFFF1F3F4),
                  ],
                ),
                border: Border(
                  left: BorderSide(
                    color: const Color(0xFF1A73E8),
                    width: 2,
                  ),
                ),
              ),
              child: Text(
                _formatCurrency(monthlySip),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A73E8),
                  letterSpacing: 0.4,
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ),
        ],
      ),
    );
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
      }
    } catch (e) {
      debugPrint('Error loading client data: $e');
    }
  }

  ChildEducationInputs _getInputsForChild(_ChildDataNew child) {
    return ChildEducationInputs(
      childName: child.childNameCtrl.text.trim(),
      childAge: int.tryParse(child.childAgeCtrl.text.trim()) ?? 1,
      rateOfReturn: double.tryParse(child.rateOfReturnCtrl.text.trim()) ?? 15.0,
      // Goal ages (hard-coded as per Excel)
      age8th10th: 13,
      age11th12th: 16,
      ageGraduation: 18,
      agePostGrad: 22,
      // Current costs from text controllers - use 0 if empty instead of defaults
      currentCost8th10th: _parseAmount(child.currentValue8th10thCtrl.text.trim()),
      currentCost11th12th: _parseAmount(child.currentValue11th12thCtrl.text.trim()),
      currentCostGraduation: _parseAmount(child.currentValueGraduationCtrl.text.trim()),
      currentCostPostGrad: _parseAmount(child.currentValuePostGradCtrl.text.trim()),
    );
  }

  double _parseAmount(String text) {
    if (text.isEmpty) return 0.0;
    // Remove currency formatting and parse
    final cleanText = text.replaceAll(RegExp(r'[₹,\s]'), '');
    return double.tryParse(cleanText) ?? 0.0;
  }

  List<ChildEducationResult> _computeAllChildren() {
    final service = ChildEducationCalculatorService();
    return _children.map((child) => service.compute(_getInputsForChild(child))).toList();
  }

  ChildEducationResult _compute() {
    // For backward compatibility, return first child's result
    if (_children.isEmpty) {
      // Return empty result if no children
      return ChildEducationResult(
        childName: '',
        childAge: 1,
        rateOfReturn: 15.0,
        stage8th10th: EducationStageResult(stageName: '8th-10th', age: 13, currentCost: 0, futureCost: 0, monthlySip: 0, remainingYears: 0),
        stage11th12th: EducationStageResult(stageName: '11th-12th', age: 16, currentCost: 0, futureCost: 0, monthlySip: 0, remainingYears: 0),
        stageGraduation: EducationStageResult(stageName: 'Graduation', age: 18, currentCost: 0, futureCost: 0, monthlySip: 0, remainingYears: 0),
        stagePostGrad: EducationStageResult(stageName: 'Post-Graduation', age: 22, currentCost: 0, futureCost: 0, monthlySip: 0, remainingYears: 0),
        totalMonthlySip: 0,
      );
    }
    return _computeAllChildren().first;
  }

  double _getTotalMonthlySip() {
    final results = _computeAllChildren();
    return results.fold(0.0, (sum, result) => sum + result.totalMonthlySip);
  }

  double _getTotalFutureValue() {
    final results = _computeAllChildren();
    return results.fold(0.0, (sum, result) => 
      sum + result.stage8th10th.futureCost + 
      result.stage11th12th.futureCost + 
      result.stageGraduation.futureCost + 
      result.stagePostGrad.futureCost
    );
  }

  // Helper to get first child for backward compatibility
  _ChildDataNew? get _firstChild => _children.isNotEmpty ? _children.first : null;

  Future<void> _showSaveConfirmation(ChildEducationResult result) async {
    final clientName = _selectedClient?.name ?? 'this client';
    final allResults = _computeAllChildren();
    final totalChildren = allResults.length;
    
    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Plan'),
        content: Text('Do you want to save education plans for $totalChildren ${totalChildren == 1 ? 'child' : 'children'} to $clientName\'s profile?'),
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
      await _saveAllChildrenResults(allResults);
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

  String _generateChildEducationSummary(ChildEducationResult result) {
    return '''🎓 CHILD EDUCATION CALCULATOR

📊 EDUCATION FUND REQUIREMENTS:
• Child's Name: ${result.childName}
• Child's Current Age: ${result.childAge} years
• Expected Return: ${result.rateOfReturn.toStringAsFixed(1)}% p.a.
• Total Monthly SIP Required: ₹${_formatCurrency(result.totalMonthlySip)}

📚 EDUCATION STAGE BREAKDOWN:
• 8th-10th Standard: ₹${_formatCurrency(result.stage8th10th.futureCost)} (Age ${result.stage8th10th.age})
• 11th-12th Standard: ₹${_formatCurrency(result.stage11th12th.futureCost)} (Age ${result.stage11th12th.age})
• Graduation: ₹${_formatCurrency(result.stageGraduation.futureCost)} (Age ${result.stageGraduation.age})
• Post-Graduation: ₹${_formatCurrency(result.stagePostGrad.futureCost)} (Age ${result.stagePostGrad.age})

💰 MONTHLY INVESTMENT REQUIREMENTS:
• 8th-10th SIP: ₹${_formatCurrency(result.stage8th10th.monthlySip)} (${result.stage8th10th.remainingYears} years)
• 11th-12th SIP: ₹${_formatCurrency(result.stage11th12th.monthlySip)} (${result.stage11th12th.remainingYears} years)
• Graduation SIP: ₹${_formatCurrency(result.stageGraduation.monthlySip)} (${result.stageGraduation.remainingYears} years)
• Post-Grad SIP: ₹${_formatCurrency(result.stagePostGrad.monthlySip)} (${result.stagePostGrad.remainingYears} years)

📅 TIMELINE:
• Years to 10th: ${result.stage8th10th.remainingYears} years
• Years to 12th: ${result.stage11th12th.remainingYears} years
• Years to Graduation: ${result.stageGraduation.remainingYears} years
• Years to Post-Grad: ${result.stagePostGrad.remainingYears} years

💡 RECOMMENDATION:
Start investing ₹${_formatCurrency(result.totalMonthlySip)} monthly across all education stages to secure your child's educational future.''';
  }

  String _formatCurrency(double amount) {
    if (amount >= 10000000) {
      return '${(amount / 10000000).toStringAsFixed(2)} Cr';
    } else if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(2)} L';
    } else if (amount >= 1000) {
      // Use Indian comma system (no K suffix)
      return IndianCurrencyUtils.formatNumberFull(amount);
    } else {
      return amount.toStringAsFixed(0);
    }
  }

  Future<void> _downloadPDF(ChildEducationResult result) async {
    if (_firstChild == null) return;
    final child = _firstChild!;
    try {
      final clientName = _selectedClient?.name ?? 'General Client';
      
      final inputs = {
        'Child Name': child.childNameCtrl.text.isNotEmpty ? child.childNameCtrl.text : 'Child',
        'Child Age': '${child.childAgeCtrl.text} years',
        'Rate of Return': '${child.rateOfReturnCtrl.text}% p.a.',
        'Current Value (8th-10th)': '₹${NumberFormat('#,##0').format(double.tryParse(child.currentValue8th10thCtrl.text.replaceAll(',', '')) ?? 0)}',
        'Current Value (11th-12th)': '₹${NumberFormat('#,##0').format(double.tryParse(child.currentValue11th12thCtrl.text.replaceAll(',', '')) ?? 0)}',
        'Current Value (Graduation)': '₹${NumberFormat('#,##0').format(double.tryParse(child.currentValueGraduationCtrl.text.replaceAll(',', '')) ?? 0)}',
        'Current Value (Post Grad)': '₹${NumberFormat('#,##0').format(double.tryParse(child.currentValuePostGradCtrl.text.replaceAll(',', '')) ?? 0)}',
      };

      final results = {
        'Total Monthly SIP': '₹${NumberFormat('#,##0').format(_calculateTotalMonthlySip(result, child))}',
        'Total Future Cost': '₹${NumberFormat('#,##0').format(_calculateTotalFutureCost(result, child))}',
        'Number of Goals': '${child.customGoals.length + 4}',
      };

      // Create goals breakdown data
      final goalsData = <Map<String, dynamic>>[];
      goalsData.addAll([
        {
          'Goal': '8th-10th Standard',
          'Current Age': '${child.childAgeCtrl.text} years',
          'Target Age': '${result.stage8th10th.age} years',
          'Current Cost': '₹${NumberFormat('#,##0').format(result.stage8th10th.currentCost)}',
          'Future Cost': '₹${NumberFormat('#,##0').format(result.stage8th10th.futureCost)}',
          'Monthly SIP': '₹${NumberFormat('#,##0').format(result.stage8th10th.monthlySip)}',
        },
        {
          'Goal': '11th-12th Standard',
          'Current Age': '${child.childAgeCtrl.text} years',
          'Target Age': '${result.stage11th12th.age} years',
          'Current Cost': '₹${NumberFormat('#,##0').format(result.stage11th12th.currentCost)}',
          'Future Cost': '₹${NumberFormat('#,##0').format(result.stage11th12th.futureCost)}',
          'Monthly SIP': '₹${NumberFormat('#,##0').format(result.stage11th12th.monthlySip)}',
        },
        {
          'Goal': 'Graduation',
          'Current Age': '${child.childAgeCtrl.text} years',
          'Target Age': '${result.stageGraduation.age} years',
          'Current Cost': '₹${NumberFormat('#,##0').format(result.stageGraduation.currentCost)}',
          'Future Cost': '₹${NumberFormat('#,##0').format(result.stageGraduation.futureCost)}',
          'Monthly SIP': '₹${NumberFormat('#,##0').format(result.stageGraduation.monthlySip)}',
        },
        {
          'Goal': 'Post Graduation',
          'Current Age': '${child.childAgeCtrl.text} years',
          'Target Age': '${result.stagePostGrad.age} years',
          'Current Cost': '₹${NumberFormat('#,##0').format(result.stagePostGrad.currentCost)}',
          'Future Cost': '₹${NumberFormat('#,##0').format(result.stagePostGrad.futureCost)}',
          'Monthly SIP': '₹${NumberFormat('#,##0').format(result.stagePostGrad.monthlySip)}',
        },
      ]);
      
      // Add custom goals
      for (final goal in child.customGoals) {
        final startAge = goal['startAge'];
        final endAge = goal['endAge'];
        final ageRange = (startAge != null && endAge != null && startAge != endAge)
            ? '$startAge-$endAge years'
            : '${goal['age']} years';
        
        goalsData.add({
          'Goal': goal['name'],
          'Current Age': ageRange,
          'Target Age': ageRange,
          'Current Cost': '₹${NumberFormat('#,##0').format(goal['currentCost'])}',
          'Future Cost': '₹${NumberFormat('#,##0').format(goal['futureCost'])}',
          'Monthly SIP': '₹${NumberFormat('#,##0').format(goal['monthlySip'])}',
        });
      }

      final recommendations = 'Start investing ₹${NumberFormat('#,##0').format(_calculateTotalMonthlySip(result, child))} monthly to meet all education goals. Consider increasing SIP by 5-10% annually to account for inflation and salary growth.';

      await GoalCalculatorPdfService.downloadGoalCalculatorPDF(
        calculatorType: 'Child Education Calculator',
        clientName: clientName,
        inputs: inputs,
        results: results,
        additionalData: goalsData.isNotEmpty ? goalsData : null,
        description: 'Comprehensive child education planning analysis including future cost calculations and SIP requirements for multiple education goals. This calculator helps plan for your child\'s educational expenses systematically.',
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

  Future<void> _printResults(ChildEducationResult result) async {
    if (_firstChild == null) return;
    final child = _firstChild!;
    try {
      final clientName = _selectedClient?.name ?? 'General Client';
      
      final inputs = {
        'Child Name': child.childNameCtrl.text.isNotEmpty ? child.childNameCtrl.text : 'Child',
        'Child Age': '${child.childAgeCtrl.text} years',
        'Rate of Return': '${child.rateOfReturnCtrl.text}% p.a.',
        'Current Value (8th-10th)': '₹${NumberFormat('#,##0').format(double.tryParse(child.currentValue8th10thCtrl.text.replaceAll(',', '')) ?? 0)}',
        'Current Value (11th-12th)': '₹${NumberFormat('#,##0').format(double.tryParse(child.currentValue11th12thCtrl.text.replaceAll(',', '')) ?? 0)}',
        'Current Value (Graduation)': '₹${NumberFormat('#,##0').format(double.tryParse(child.currentValueGraduationCtrl.text.replaceAll(',', '')) ?? 0)}',
        'Current Value (Post Grad)': '₹${NumberFormat('#,##0').format(double.tryParse(child.currentValuePostGradCtrl.text.replaceAll(',', '')) ?? 0)}',
      };

      final results = {
        'Total Monthly SIP': '₹${NumberFormat('#,##0').format(_calculateTotalMonthlySip(result, child))}',
        'Total Future Cost': '₹${NumberFormat('#,##0').format(_calculateTotalFutureCost(result, child))}',
        'Number of Goals': '${child.customGoals.length + 4}', // 4 original goals + custom goals
      };

      // Create goals breakdown data
      final goalsData = <Map<String, dynamic>>[];
      // Add original goals using the actual result structure
      goalsData.addAll([
        {
          'Goal': '8th-10th Standard',
          'Current Age': '${child.childAgeCtrl.text} years',
          'Target Age': '${result.stage8th10th.age} years',
          'Current Cost': '₹${NumberFormat('#,##0').format(result.stage8th10th.currentCost)}',
          'Future Cost': '₹${NumberFormat('#,##0').format(result.stage8th10th.futureCost)}',
          'Monthly SIP': '₹${NumberFormat('#,##0').format(result.stage8th10th.monthlySip)}',
        },
        {
          'Goal': '11th-12th Standard',
          'Current Age': '${child.childAgeCtrl.text} years',
          'Target Age': '${result.stage11th12th.age} years',
          'Current Cost': '₹${NumberFormat('#,##0').format(result.stage11th12th.currentCost)}',
          'Future Cost': '₹${NumberFormat('#,##0').format(result.stage11th12th.futureCost)}',
          'Monthly SIP': '₹${NumberFormat('#,##0').format(result.stage11th12th.monthlySip)}',
        },
        {
          'Goal': 'Graduation',
          'Current Age': '${child.childAgeCtrl.text} years',
          'Target Age': '${result.stageGraduation.age} years',
          'Current Cost': '₹${NumberFormat('#,##0').format(result.stageGraduation.currentCost)}',
          'Future Cost': '₹${NumberFormat('#,##0').format(result.stageGraduation.futureCost)}',
          'Monthly SIP': '₹${NumberFormat('#,##0').format(result.stageGraduation.monthlySip)}',
        },
        {
          'Goal': 'Post Graduation',
          'Current Age': '${child.childAgeCtrl.text} years',
          'Target Age': '${result.stagePostGrad.age} years',
          'Current Cost': '₹${NumberFormat('#,##0').format(result.stagePostGrad.currentCost)}',
          'Future Cost': '₹${NumberFormat('#,##0').format(result.stagePostGrad.futureCost)}',
          'Monthly SIP': '₹${NumberFormat('#,##0').format(result.stagePostGrad.monthlySip)}',
        },
      ]);
      
      // Add custom goals
      for (final goal in child.customGoals) {
        final startAge = goal['startAge'];
        final endAge = goal['endAge'];
        final ageRange = (startAge != null && endAge != null && startAge != endAge)
            ? '$startAge-$endAge years'
            : '${goal['age']} years';
        
        goalsData.add({
          'Goal': goal['name'],
          'Current Age': ageRange,
          'Target Age': ageRange,
          'Current Cost': '₹${NumberFormat('#,##0').format(goal['currentCost'])}',
          'Future Cost': '₹${NumberFormat('#,##0').format(goal['futureCost'])}',
          'Monthly SIP': '₹${NumberFormat('#,##0').format(goal['monthlySip'])}',
        });
      }

      await PrintService.printCalculatorResults(
        title: 'Child Education Calculator',
        clientName: clientName,
        inputs: inputs,
        results: results,
        additionalData: goalsData,
        description: 'Comprehensive child education planning analysis including future cost calculations and SIP requirements for multiple education goals.',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Child education calculation results printed successfully!'),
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

  String _generateChildrenNames(List<ChildEducationResult> allResults) {
    if (allResults.isEmpty) return '';
    if (allResults.length == 1) {
      return '${allResults.first.childName}\'s Education';
    }
    
    // For multiple children, format as "Child1 and Child2's Education" or "Child1, Child2, and Child3's Education"
    final names = allResults.map((r) => r.childName.isEmpty ? 'Child' : r.childName).toList();
    if (names.length == 2) {
      return '${names[0]} and ${names[1]}\'s Education';
    } else {
      final allButLast = names.sublist(0, names.length - 1).join(', ');
      return '$allButLast, and ${names.last}\'s Education';
    }
  }

  String _generateCombinedSummary(List<ChildEducationResult> allResults) {
    final buffer = StringBuffer();
    final childrenNames = _generateChildrenNames(allResults);
    buffer.writeln('🎓 $childrenNames\n');
    buffer.writeln('📊 TOTAL EDUCATION FUND REQUIREMENTS:');
    buffer.writeln('• Number of Children: ${allResults.length}');
    buffer.writeln('• Total Monthly SIP Required: ₹${_formatCurrency(_getTotalMonthlySip())}');
    buffer.writeln('• Total Future Value Required: ₹${_formatCurrency(_getTotalFutureValue())}\n');
    
    for (int i = 0; i < allResults.length; i++) {
      final result = allResults[i];
      buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      buffer.writeln('👶 CHILD ${i + 1}: ${result.childName}');
      buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      buffer.writeln('• Child\'s Current Age: ${result.childAge} years');
      buffer.writeln('• Expected Return: ${result.rateOfReturn.toStringAsFixed(1)}% p.a.');
      buffer.writeln('• Monthly SIP Required: ₹${_formatCurrency(result.totalMonthlySip)}\n');
      buffer.writeln('📚 EDUCATION STAGE BREAKDOWN:');
      buffer.writeln('• 8th-10th Standard: ₹${_formatCurrency(result.stage8th10th.futureCost)} (Age ${result.stage8th10th.age})');
      buffer.writeln('• 11th-12th Standard: ₹${_formatCurrency(result.stage11th12th.futureCost)} (Age ${result.stage11th12th.age})');
      buffer.writeln('• Graduation: ₹${_formatCurrency(result.stageGraduation.futureCost)} (Age ${result.stageGraduation.age})');
      buffer.writeln('• Post-Graduation: ₹${_formatCurrency(result.stagePostGrad.futureCost)} (Age ${result.stagePostGrad.age})\n');
    }
    
    buffer.writeln('💡 RECOMMENDATION:');
    buffer.writeln('Start investing ₹${_formatCurrency(_getTotalMonthlySip())} monthly across all children\'s education stages to secure their educational future.');
    
    return buffer.toString();
  }

  Future<void> _saveAllChildrenResults(List<ChildEducationResult> allResults) async {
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
      
      // Generate combined summary for all children
      final combinedSummary = _generateCombinedSummary(allResults);
      
      // Debug: Log all children's names before saving
      print('DEBUG SAVE: Total children to save: ${allResults.length}');
      for (int i = 0; i < allResults.length; i++) {
        final result = allResults[i];
        final child = _children[i];
        print('DEBUG SAVE: Child $i - Name from result: "${result.childName}", Name from controller: "${child.childNameCtrl.text.trim()}"');
      }
      
      final combinedResults = {
        'children': allResults.map((r) {
          final json = r.toJson();
          print('DEBUG SAVE: Child JSON - childName: "${json['childName']}"');
          return json;
        }).toList(),
        'totalMonthlySip': _getTotalMonthlySip(),
        'totalFutureValue': _getTotalFutureValue(),
      };
      
      // Save to used_tools for history
      final usedTool = UsedTool(
        id: now.millisecondsSinceEpoch.toString(),
        clientId: _clientId!,
        type: ToolType.childEducation,
        date: now,
        notes: combinedSummary,
        results: combinedResults,
      );
      await supabaseService.addUsedTool(_clientId!, usedTool);
      
      // Helper functions
      String getStageIcon(String stage) {
        if (stage.contains('8th') || stage.contains('10th')) return '🎒';
        if (stage.contains('11th') || stage.contains('12th')) return '🏫';
        if (stage.contains('Graduation') || stage.contains('Un-Graduation')) return '🎓';
        if (stage.contains('Post')) return '🎯';
        return '📚';
      }
      
      String getStageName(String stage) {
        if (stage.contains('8th') || stage.contains('10th')) return '8th-10th Grade';
        if (stage.contains('11th') || stage.contains('12th')) return '11th-12th Grade';
        if (stage.contains('Graduation') && !stage.contains('Post')) return 'Graduation';
        if (stage.contains('Post')) return 'Post Graduation';
        return stage;
      }
      
      String getAgeRange(String stage, int age) {
        if (stage.contains('8th') || stage.contains('10th')) return '13-15';
        if (stage.contains('11th') || stage.contains('12th')) return '16-17';
        if (stage.contains('Graduation') && !stage.contains('Post')) return '18-21';
        if (stage.contains('Post')) return '22-24';
        return '$age-${age + 2}';
      }
      
      final currentYear = DateTime.now().year;
      final createdGoals = <Goal>[];
      int goalIndex = 0;
      
      // Process each child
      for (int childIndex = 0; childIndex < allResults.length; childIndex++) {
        final result = allResults[childIndex];
        final child = _children[childIndex];
        final childAge = result.childAge;
        final educationPlanUuid = const Uuid().v4(); // Generate proper UUID for each child's plan
        
        // Create goals for standard stages (only if not removed)
        final standardStages = <Map<String, dynamic>>[];
        
        if (!child.removedOriginalGoals.contains('8th10th')) {
          standardStages.add({
            'stage': getStageName(result.stage8th10th.stageName),
            'result': result.stage8th10th,
          });
        }
        if (!child.removedOriginalGoals.contains('11th12th')) {
          standardStages.add({
            'stage': getStageName(result.stage11th12th.stageName),
            'result': result.stage11th12th,
          });
        }
        if (!child.removedOriginalGoals.contains('graduation')) {
          standardStages.add({
            'stage': getStageName(result.stageGraduation.stageName),
            'result': result.stageGraduation,
          });
        }
        if (!child.removedOriginalGoals.contains('postgrad')) {
          standardStages.add({
            'stage': getStageName(result.stagePostGrad.stageName),
            'result': result.stagePostGrad,
          });
        }
        
        // Save standard stages
        for (final stageData in standardStages) {
          final stage = stageData['stage'] as String;
          final stageResult = stageData['result'] as EducationStageResult;
          final stageStartAge = stageResult.age;
          final targetYear = currentYear + (stageStartAge - childAge);
          final targetDate = DateTime(targetYear, 1, 1);
          
          final goal = Goal(
            id: '${now.millisecondsSinceEpoch}_${goalIndex++}',
            clientId: _clientId!,
            name: '${result.childName}\'s ${stage}',
            type: GoalType.education,
            targetDate: targetDate,
            targetAmount: stageResult.futureCost,
            monthlySip: stageResult.monthlySip,
            stage: stage,
            timelineGroup: educationPlanUuid,
            targetYear: targetYear,
            parentGoal: '${result.childName}\'s Child Education Plan',
            icon: getStageIcon(stageResult.stageName),
            targetAgeRange: getAgeRange(stageResult.stageName, stageStartAge),
            notes: 'Future Cost: ₹${_formatCurrency(stageResult.futureCost)} | SIP: ₹${_formatCurrency(stageResult.monthlySip)} | Target Age: ${getAgeRange(stageResult.stageName, stageStartAge)}',
          );
          
          await supabaseService.addGoal(goal);
          createdGoals.add(goal);
        }
        
        // Save custom goals for this child
        for (final customGoal in child.customGoals) {
          final goalAge = int.tryParse(customGoal['age'].toString()) ?? 0;
          final costText = customGoal['controller'].text.trim().replaceAll(',', '');
          final currentCost = double.tryParse(costText) ?? 0.0;
          final remainingYears = goalAge - childAge;
          
          if (remainingYears > 0) {
            final double educationInflation = 0.10;
            final double futureCost = _calculateFV(educationInflation, remainingYears, 0, -currentCost);
            final monthlySip = _calculateCustomGoalMonthlySip(customGoal, child);
            final targetYear = currentYear + remainingYears;
            final targetDate = DateTime(targetYear, 1, 1);
            
            final startAge = customGoal['startAge'];
            final endAge = customGoal['endAge'];
            final ageRange = (startAge != null && endAge != null && startAge != endAge)
                ? '$startAge-$endAge'
                : '$goalAge';
            
            final goal = Goal(
              id: '${now.millisecondsSinceEpoch}_${goalIndex++}',
              clientId: _clientId!,
              name: '${result.childName}\'s ${customGoal['name']}',
              type: GoalType.education,
              targetDate: targetDate,
              targetAmount: futureCost,
              monthlySip: monthlySip,
              stage: customGoal['name'],
              timelineGroup: educationPlanUuid,
              targetYear: targetYear,
              parentGoal: '${result.childName}\'s Child Education Plan',
              icon: '📚',
              targetAgeRange: ageRange,
              notes: 'Future Cost: ₹${_formatCurrency(futureCost)} | SIP: ₹${_formatCurrency(monthlySip)} | Target Age: $ageRange',
            );
            
            await supabaseService.addGoal(goal);
            createdGoals.add(goal);
          }
        }
      }
      
      // Invalidate goals provider to refresh UI
      ref.invalidate(clientGoalsProvider(_clientId!));
      ref.invalidate(clientUsedToolsProvider(_clientId!));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('🎯 Education plans saved — ${allResults.length} ${allResults.length == 1 ? 'child' : 'children'}, ${createdGoals.length} milestones added to timeline.'),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving plan: $e')),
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
              child: const Icon(Icons.school, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            const Text(
              'Child Education Calculator',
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
                onPressed: () => context.push('/clients/$_clientId?returnRoute=child-education-calculator'),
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
                  final text = _generateChildEducationSummary(result);
                  await _shareOnWhatsApp(text);
                },
                tooltip: 'Share on WhatsApp',
                style: IconButton.styleFrom(padding: const EdgeInsets.all(10)),
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildInfinityHeader(),
                  const SizedBox(height: 16),
                  const CalculatorDisclaimer(),
                  const SizedBox(height: 24),
                  _buildClientInfo(),
                  const SizedBox(height: 24),
                  // Add Another Child Button - Subtle
                  _buildAddChildButton(),
                  const SizedBox(height: 24),
                  // Investment Summary at the top
                  _buildResultsSection(result),
                  const SizedBox(height: 20),
                  // Children Forms - One table per child
                  ..._children.asMap().entries.map((entry) {
                    final index = entry.key;
                    final child = entry.value;
                    final childResult = _computeAllChildren()[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: _buildIntegratedEducationTable(childResult, child, index + 1),
                    );
                  }),
                  const SizedBox(height: 100), // Space for floating action buttons
                ],
              ),
            ),
          ),
          const GoalImportanceInfoIcon(toolName: 'child_education'),
        ],
      ),
      floatingActionButton: _clientId != null
          ? FloatingActionButton.extended(
              onPressed: _isSaving ? null : () => _showSaveConfirmation(result),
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
              label: Text(_isSaving ? 'Saving...' : 'Save Plan'),
              heroTag: "save_plan",
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildInfinityHeader() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [deepBlue.withOpacity(0.1), educationIndigo.withOpacity(0.1)],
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

  Widget _buildClientInfo() {
    if (_selectedClient == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: warningOrange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: warningOrange.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: warningOrange.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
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
              child: const Icon(Icons.info_outline, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                'No client selected. Please select a client from the Goal Identification screen to save results.',
                style: TextStyle(
                  color: warningOrange,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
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
          colors: [successGreen.withOpacity(0.1), successGreen.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: successGreen.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: successGreen.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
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

  Widget _buildInputSection() {
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: subtleGrey.withOpacity(0.1)),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildCompactInputField(
                  controller: _firstChild?.childNameCtrl ?? TextEditingController(),
                  hint: 'Child Name',
                  icon: Icons.child_care,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildCompactInputField(
                  controller: _firstChild?.childAgeCtrl ?? TextEditingController(),
                  hint: 'Age',
                  icon: Icons.cake,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildCompactInputField(
                  controller: _firstChild?.rateOfReturnCtrl ?? TextEditingController(),
                  hint: 'Return %',
                  icon: Icons.trending_up,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                ),
              ),
            ],
          ),
        ),
        const GoalImportanceInfoIcon(toolName: 'child_education'),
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
          onChanged: (value) => _calculateResults(),
        ),
      ],
    );
  }

  Widget _buildCompactInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: primaryGold, size: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: subtleGrey.withOpacity(0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: subtleGrey.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: primaryGold, width: 1.5),
        ),
        filled: true,
        fillColor: softWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        isDense: true,
      ),
      style: const TextStyle(fontSize: 13),
      onChanged: (value) {
        setState(() {
          _calculateResults();
        });
      },
    );
  }

  Widget _buildResultsSection(ChildEducationResult result) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Container(
        key: ValueKey(result.totalMonthlySip),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [deepBlue, deepBlue.withOpacity(0.9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: deepBlue.withOpacity(0.2),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon and title
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: primaryGold,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.analytics, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            const Text(
              'Investment Summary',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            // Summary cards in a more compact layout
            Row(
              children: [
                _buildCompactSummaryCard(
                  'Monthly SIP',
                  formatter.IndianNumberFormatter.formatReadable(_firstChild != null ? _calculateTotalMonthlySip(result, _firstChild!) : 0),
                  Icons.savings,
                  primaryGold,
                ),
                const SizedBox(width: 12),
                _buildCompactSummaryCard(
                  'Future Cost',
                  formatter.IndianNumberFormatter.formatReadable(_calculateTotalFutureCost(result, _firstChild)),
                  Icons.account_balance_wallet,
                  successGreen,
                ),
                const SizedBox(width: 12),
                // WhatsApp share button
                Tooltip(
                  message: 'Share on WhatsApp',
                  child: IconButton(
                    onPressed: () async {
                      final text = _generateChildEducationSummary(result);
                      await _shareOnWhatsApp(text);
                    },
                    icon: const Icon(Icons.send, color: Colors.white, size: 20),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  onPressed: () => _printResults(result),
                  icon: const Icon(Icons.print, color: Colors.white, size: 20),
                  tooltip: 'Print Results',
                ),
                IconButton(
                  onPressed: () => _downloadPDF(result),
                  icon: const Icon(Icons.download, color: Colors.white, size: 20),
                  tooltip: 'Download PDF',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactSummaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white70,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEducationTable(ChildEducationResult result, _ChildDataNew child) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
        border: Border.all(
          color: subtleGrey.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Enhanced header section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  primaryGold.withOpacity(0.12),
                  primaryGold.withOpacity(0.08),
                  primaryGold.withOpacity(0.04),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryGold, primaryGold.withOpacity(0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: primaryGold.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.school, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Education Goals & Investment Plan',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: deepBlue,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Comprehensive financial planning for your child\'s education',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: subtleGrey,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: successGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: successGreen.withOpacity(0.3)),
                  ),
                  child: Text(
                    'Active Plan',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: successGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Enhanced main table with editing functionality
          if (_firstChild != null) _buildEnhancedEditableTable(result, _firstChild!),
        ],
      ),
    );
  }


  Widget _buildInputParametersRow(_ChildDataNew child) {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFAFBFC),
            const Color(0xFFF8F9FA),
          ],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFFE0E0E0),
            width: 0.3,
          ),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Input fields with sleek layout
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  controller: child.childNameCtrl,
                  label: 'Child Name',
                  hint: 'Enter child\'s name',
                  icon: Icons.child_care,
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                child: _buildInputField(
                  controller: child.childAgeCtrl,
                  label: 'Child Age',
                  hint: 'Enter age in years',
                  icon: Icons.cake,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                child: _buildInputField(
                  controller: child.rateOfReturnCtrl,
                  label: 'Rate of Return (%)',
                  hint: 'Expected return rate',
                  icon: Icons.trending_up,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  Widget _buildAddChildButton() {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton.icon(
        onPressed: _addChild,
        icon: Icon(Icons.add_circle_outline, size: 18, color: primaryGold),
        label: Text(
          'Add Another Child',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: primaryGold,
          ),
        ),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: primaryGold.withOpacity(0.3), width: 1),
          ),
        ),
      ),
    );
  }


  Widget _buildIntegratedEducationTable(ChildEducationResult result, _ChildDataNew child, int childNumber) {
    return Container(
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
          // Ultra-thin header with Basic Info integrated
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryGold.withOpacity(0.08), primaryGold.withOpacity(0.03)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                // Title Row with Remove Button
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryGold,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.school, color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Child $childNumber: ${child.childNameCtrl.text.isEmpty ? "Unnamed" : child.childNameCtrl.text}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: deepBlue,
                        ),
                      ),
                    ),
                    if (_children.length > 1)
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                        onPressed: () => _removeChild(child.id),
                        tooltip: 'Remove Child',
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                // Basic Info Row - Ultra Compact
                Row(
                  children: [
                    Expanded(
                      child: _buildCompactInputField(
                        controller: child.childNameCtrl,
                        hint: 'Child Name',
                        icon: Icons.child_care,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildCompactInputField(
                        controller: child.childAgeCtrl,
                        hint: 'Age',
                        icon: Icons.cake,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildCompactInputField(
                        controller: child.rateOfReturnCtrl,
                        hint: 'Return %',
                        icon: Icons.trending_up,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Table Content
          _buildEnhancedEditableTable(result, child),
        ],
      ),
    );
  }

  Widget _buildEnhancedEditableTable(ChildEducationResult result, _ChildDataNew child) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
      children: [
          // Table header
        Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [softWhite, softWhite.withOpacity(0.5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: subtleGrey.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _buildTableHeader('Education Stage'),
                ),
                Expanded(
                  flex: 1,
                  child: _buildTableHeader('Age'),
                ),
                Expanded(
                  flex: 1,
                  child: _buildTableHeader('Current Cost'),
                ),
                Expanded(
                  flex: 1,
                  child: _buildTableHeader('Future Cost'),
                ),
                Expanded(
                  flex: 1,
                  child: _buildTableHeader('Monthly SIP'),
                ),
                Expanded(
                  flex: 1,
                  child: _buildTableHeader('Actions'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          
          // Original education stages with delete buttons
          if (!child.removedOriginalGoals.contains('8th10th'))
            _buildEnhancedEditableRow(
              '8th-10th Grade',
              '13-15',
              '₹${formatter.IndianNumberFormatter.formatReadable(300000)}',
              formatter.IndianNumberFormatter.formatReadable(result.stage8th10th.futureCost),
              formatter.IndianNumberFormatter.formatReadable(result.stage8th10th.monthlySip),
              primaryGold,
              child.currentValue8th10thCtrl,
              '8th10th',
              child,
            ),
          if (!child.removedOriginalGoals.contains('8th10th'))
            const SizedBox(height: 8),
            
          if (!child.removedOriginalGoals.contains('11th12th'))
            _buildEnhancedEditableRow(
              '11th-12th Grade',
              '16-17',
              '₹${formatter.IndianNumberFormatter.formatReadable(500000)}',
              formatter.IndianNumberFormatter.formatReadable(result.stage11th12th.futureCost),
              formatter.IndianNumberFormatter.formatReadable(result.stage11th12th.monthlySip),
              successGreen,
              child.currentValue11th12thCtrl,
              '11th12th',
              child,
            ),
          if (!child.removedOriginalGoals.contains('11th12th'))
            const SizedBox(height: 8),
            
          if (!child.removedOriginalGoals.contains('graduation'))
            _buildEnhancedEditableRow(
              'Graduation',
              '18-21',
              '₹${formatter.IndianNumberFormatter.formatReadable(1600000)}',
              formatter.IndianNumberFormatter.formatReadable(result.stageGraduation.futureCost),
              formatter.IndianNumberFormatter.formatReadable(result.stageGraduation.monthlySip),
              deepBlue,
              child.currentValueGraduationCtrl,
              'graduation',
              child,
            ),
          if (!child.removedOriginalGoals.contains('graduation'))
            const SizedBox(height: 8),
            
          if (!child.removedOriginalGoals.contains('postgrad'))
            _buildEnhancedEditableRow(
              'Post Graduation',
              '22-24',
              '₹${formatter.IndianNumberFormatter.formatReadable(2000000)}',
              formatter.IndianNumberFormatter.formatReadable(result.stagePostGrad.futureCost),
              formatter.IndianNumberFormatter.formatReadable(result.stagePostGrad.monthlySip),
              warningOrange,
              child.currentValuePostGradCtrl,
              'postgrad',
              child,
            ),
          if (!child.removedOriginalGoals.contains('postgrad'))
            const SizedBox(height: 8),
          
          // Custom goals rows
          ...child.customGoals.map((goal) => _buildCustomGoalEnhancedRow(goal, child)).toList(),
          
          // Add Goal Button (Google Colab style)
          if (child.customGoals.isNotEmpty) const SizedBox(height: 12),
          _buildAddGoalButton(child),
          
          const SizedBox(height: 20),
          
          // Total row
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [deepBlue.withOpacity(0.05), deepBlue.withOpacity(0.02)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: deepBlue.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
          child: Text(
                    'TOTAL',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: deepBlue,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    '-',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
              fontWeight: FontWeight.w600,
                      color: subtleGrey,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    '-',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: subtleGrey,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Center(
                    child: DynamicCurrencyHighlight(
                      amount: _firstChild != null ? _calculateTotalFutureCost(result, _firstChild!) : 0,
                      isImportant: true,
                      showAnimation: true,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Center(
                    child: DynamicCurrencyHighlight(
                      amount: _firstChild != null ? _calculateTotalMonthlySip(result, _firstChild!) : 0,
                      isImportant: true,
                      showAnimation: true,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Container(), // Empty space for actions column
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedTable(ChildEducationResult result, _ChildDataNew child) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Table header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [softWhite, softWhite.withOpacity(0.5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: subtleGrey.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _buildTableHeader('Education Stage'),
                ),
                Expanded(
                  flex: 1,
                  child: _buildTableHeader('Age'),
                ),
                Expanded(
                  flex: 1,
                  child: _buildTableHeader('Current Cost'),
                ),
                Expanded(
                  flex: 1,
                  child: _buildTableHeader('Future Cost'),
                ),
                Expanded(
                  flex: 1,
                  child: _buildTableHeader('Monthly SIP'),
                ),
              ],
          ),
        ),
        const SizedBox(height: 12),
          
          // Table rows
          _buildEnhancedTableRow(
            '8th-10th Grade',
            '13-15',
            '₹${NumberFormat('#,##0').format(300000)}',
            '₹${NumberFormat('#,##0').format(result.stage8th10th.futureCost)}',
            '₹${NumberFormat('#,##0').format(result.stage8th10th.monthlySip)}',
            primaryGold,
          ),
          const SizedBox(height: 8),
          _buildEnhancedTableRow(
            '11th-12th Grade',
            '16-17',
            '₹${NumberFormat('#,##0').format(500000)}',
            '₹${NumberFormat('#,##0').format(result.stage11th12th.futureCost)}',
            '₹${NumberFormat('#,##0').format(result.stage11th12th.monthlySip)}',
            successGreen,
          ),
          const SizedBox(height: 8),
          _buildEnhancedTableRow(
            'Graduation',
            '18-21',
            '₹${NumberFormat('#,##0').format(1600000)}',
            '₹${NumberFormat('#,##0').format(result.stageGraduation.futureCost)}',
            '₹${NumberFormat('#,##0').format(result.stageGraduation.monthlySip)}',
            deepBlue,
          ),
          const SizedBox(height: 8),
          _buildEnhancedTableRow(
            'Post Graduation',
            '22-24',
            '₹${NumberFormat('#,##0').format(2000000)}',
            '₹${NumberFormat('#,##0').format(result.stagePostGrad.futureCost)}',
            '₹${NumberFormat('#,##0').format(result.stagePostGrad.monthlySip)}',
            warningOrange,
          ),
          
          const SizedBox(height: 20),
          
          // Total row
        Container(
            padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [deepBlue.withOpacity(0.05), deepBlue.withOpacity(0.02)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            borderRadius: BorderRadius.circular(12),
              border: Border.all(color: deepBlue.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'TOTAL',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: deepBlue,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    '-',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: subtleGrey,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    '-',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: subtleGrey,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    '₹${NumberFormat('#,##0').format(result.stage8th10th.futureCost + result.stage11th12th.futureCost + result.stageGraduation.futureCost + result.stagePostGrad.futureCost)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: deepBlue,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    '₹${NumberFormat('#,##0').format(result.totalMonthlySip)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: successGreen,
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

  Widget _buildTableHeader(String title) {
    return Text(
      title,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: deepBlue,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildEnhancedEditableRow(String stage, String age, String currentCost, String futureCost, String monthlySip, Color accentColor, TextEditingController? controller, String? goalId, _ChildDataNew child) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: subtleGrey.withOpacity(0.1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    stage,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: deepBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              age,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: subtleGrey,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: controller != null
                ? TextField(
            controller: controller,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      IndianCurrencyFormatter(),
                    ],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: deepBlue,
                    ),
            decoration: InputDecoration(
              border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide(color: subtleGrey.withOpacity(0.3)),
              ),
              enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide(color: subtleGrey.withOpacity(0.3)),
              ),
              focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide(color: accentColor, width: 1.5),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      hintText: 'Enter amount',
                      hintStyle: TextStyle(
                        fontSize: 14,
                        color: subtleGrey,
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  )
                : Text(
                    currentCost,
                    style: TextStyle(
                      fontSize: 16,
                fontWeight: FontWeight.w600,
                      color: deepBlue,
                    ),
                    textAlign: TextAlign.center,
                  ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              futureCost,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: deepBlue,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              monthlySip,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: successGreen,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 1,
            child: goalId != null
                ? IconButton(
                    onPressed: () => _removeOriginalGoal(goalId, child),
                    icon: Icon(Icons.close, size: 16, color: errorRed),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  )
                : Container(),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedTableRow(String stage, String age, String currentCost, String futureCost, String monthlySip, Color accentColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: subtleGrey.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  stage,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              age,
              style: TextStyle(
                fontSize: 16,
              fontWeight: FontWeight.w500,
                color: subtleGrey,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              currentCost,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: subtleGrey,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              futureCost,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: deepBlue,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              monthlySip,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: successGreen,
              ),
          ),
        ),
      ],
      ),
    );
  }

  Widget _buildCrispTable(ChildEducationResult result) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: const Color(0xFFE0E0E0),
          width: 0.3,
        ),
      ),
      child: Column(
        children: [
          // Table Header - Sleek modern design
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1A1A1A),
                  const Color(0xFF2D2D2D),
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'GOAL',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'AGE',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'CURRENT VALUE',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'FUTURE VALUE',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'SIP MONTHLY',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
        
          // Data Rows with grid lines - only show non-removed goals
          if (_firstChild != null) ...[
            if (!_firstChild!.removedOriginalGoals.contains('8th10th'))
              _buildDataRow(
                goal: result.stage8th10th.stageName,
                age: result.stage8th10th.age.toString(),
                currentValue: _formatCurrency(result.stage8th10th.currentCost),
                futureValue: _formatCurrency(result.stage8th10th.futureCost),
                sipMonthly: _formatCurrency(result.stage8th10th.monthlySip),
                isGoalRow: true,
                isFirstRow: true,
                currentValueController: _firstChild!.currentValue8th10thCtrl,
                goalId: '8th10th',
                child: _firstChild!,
              ),
            
            if (!_firstChild!.removedOriginalGoals.contains('11th12th'))
              _buildDataRow(
                goal: result.stage11th12th.stageName,
                age: result.stage11th12th.age.toString(),
                currentValue: _formatCurrency(result.stage11th12th.currentCost),
                futureValue: _formatCurrency(result.stage11th12th.futureCost),
                sipMonthly: _formatCurrency(result.stage11th12th.monthlySip),
                isGoalRow: true,
                isFirstRow: false,
                currentValueController: _firstChild!.currentValue11th12thCtrl,
                goalId: '11th12th',
                child: _firstChild!,
              ),
            
            if (!_firstChild!.removedOriginalGoals.contains('graduation'))
              _buildDataRow(
                goal: result.stageGraduation.stageName,
                age: result.stageGraduation.age.toString(),
                currentValue: _formatCurrency(result.stageGraduation.currentCost),
                futureValue: _formatCurrency(result.stageGraduation.futureCost),
                sipMonthly: _formatCurrency(result.stageGraduation.monthlySip),
                isGoalRow: true,
                isFirstRow: false,
                currentValueController: _firstChild!.currentValueGraduationCtrl,
                goalId: 'graduation',
                child: _firstChild!,
              ),
            
            if (!_firstChild!.removedOriginalGoals.contains('postgrad'))
              _buildDataRow(
                goal: result.stagePostGrad.stageName,
                age: result.stagePostGrad.age.toString(),
                currentValue: _formatCurrency(result.stagePostGrad.currentCost),
                futureValue: _formatCurrency(result.stagePostGrad.futureCost),
                sipMonthly: _formatCurrency(result.stagePostGrad.monthlySip),
                isGoalRow: true,
                isFirstRow: false,
                currentValueController: _firstChild!.currentValuePostGradCtrl,
                goalId: 'postgrad',
                child: _firstChild!,
              ),
            
            // Custom goals rows
            ..._firstChild!.customGoals.map((goal) => _buildCustomGoalRow(goal, _firstChild!)).toList(),
          ],
          
          // Total Row - Sleek luxury design (thinner)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32), // Reduced from 28 to 16
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1A1A1A),
                  const Color(0xFF2D2D2D),
                ],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Container(),
                ),
                Expanded(
                  flex: 1,
                  child: Container(),
                ),
                Expanded(
                  flex: 2,
                  child: Container(),
                ),
                Expanded(
                  flex: 2,
                  child: Container(),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'TOTAL',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 2.0,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatCurrency(_firstChild != null ? _calculateTotalMonthlySip(result, _firstChild!) : 0),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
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

  Widget _buildDataRow({
    required String goal,
    required String age,
    required String currentValue,
    required String futureValue,
    required String sipMonthly,
    required bool isGoalRow,
    required bool isFirstRow,
    TextEditingController? currentValueController,
    String? goalId,
    required _ChildDataNew child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFFE0E0E0),
            width: 0.3,
          ),
        ),
      ),
      child: Row(
        children: [
          // Goal column - Sleek modern design
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: const Color(0xFFE0E0E0),
                    width: 0.3,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      goal,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  if (goalId != null)
                    IconButton(
                      onPressed: () => _removeOriginalGoal(goalId, child),
                      icon: const Icon(Icons.close, size: 18, color: Colors.red),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
            ),
          ),
          
          // Age column - Sleek modern design
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: const Color(0xFFE0E0E0),
                    width: 0.3,
                  ),
                ),
              ),
              child: Text(
                age,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5F6368),
                  letterSpacing: 0.2,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          
          // Current Value column - Editable field
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: const Color(0xFFE0E0E0),
                    width: 0.3,
                  ),
                ),
              ),
              child: currentValueController != null
                  ? TextField(
                      controller: currentValueController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        IndianCurrencyFormatter(),
                      ],
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5F6368),
                        letterSpacing: 0.2,
                      ),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 0.5),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 0.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFF1A73E8), width: 1.5),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        hintText: 'Enter amount',
                        hintStyle: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF9AA0A6),
                        ),
                      ),
                      onChanged: (_) => setState(() {}),
                    )
                  : Text(
                      currentValue,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5F6368),
                        letterSpacing: 0.2,
                      ),
                      textAlign: TextAlign.right,
                    ),
            ),
          ),
          
          // Future Value column - Sleek modern design
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: const Color(0xFFE0E0E0),
                    width: 0.3,
                  ),
                ),
              ),
              child: Text(
                futureValue,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5F6368),
                  letterSpacing: 0.2,
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ),
          
          // SIP Monthly column - Sleek luxury accent
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFFF8F9FA),
                    const Color(0xFFF1F3F4),
                  ],
                ),
                border: Border(
                  left: BorderSide(
                    color: const Color(0xFF1A73E8),
                    width: 2,
                  ),
                ),
              ),
              child: Text(
                sipMonthly,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A73E8),
                  letterSpacing: 0.4,
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to calculate total future cost including custom goals
  double _calculateTotalFutureCost(ChildEducationResult result, _ChildDataNew? child) {
    if (child == null) return 0.0;
    double total = 0.0;
    
    // Add original goals future cost (only if not removed)
    if (!child.removedOriginalGoals.contains('8th10th')) {
      total += result.stage8th10th.futureCost;
    }
    if (!child.removedOriginalGoals.contains('11th12th')) {
      total += result.stage11th12th.futureCost;
    }
    if (!child.removedOriginalGoals.contains('graduation')) {
      total += result.stageGraduation.futureCost;
    }
    if (!child.removedOriginalGoals.contains('postgrad')) {
      total += result.stagePostGrad.futureCost;
    }
    
    // Add custom goals future costs
    for (var goal in child.customGoals) {
      final childAge = int.tryParse(child.childAgeCtrl.text.trim()) ?? 1;
      final goalAge = int.tryParse(goal['age'].toString()) ?? 0;
      final costText = goal['controller'].text.trim().replaceAll(',', '');
      final currentCost = double.tryParse(costText) ?? 0.0;
      final remainingYears = goalAge - childAge;
      
      if (remainingYears > 0) {
        final double educationInflation = 0.10;
        final double futureCost = _calculateFV(educationInflation, remainingYears, 0, -currentCost);
        total += futureCost;
      }
    }
    
    return total;
  }


  Widget _buildAddGoalButton(_ChildDataNew child) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: () => _addNewGoal(child),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: Colors.grey[300]!,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.add,
                size: 16,
                color: Colors.grey[600],
              ),
              const SizedBox(width: 6),
              Text(
                'Add Goal',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}
