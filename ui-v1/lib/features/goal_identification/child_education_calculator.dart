import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'child_education_calculator/models.dart';
import 'child_education_calculator/calculator_service.dart';
import 'shared/calculator_widgets.dart';
import '../../shared/section_card.dart';
import '../../shared/indian_currency_utils.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

// Premium color palette
const Color primaryGold = Color(0xFFD4AF37);
const Color deepBlue = Color(0xFF1E3A8A);
const Color softWhite = Color(0xFFF8FAFC);
const Color subtleGrey = Color(0xFF64748B);
const Color successGreen = Color(0xFF10B981);
const Color warningOrange = Color(0xFFF59E0B);
const Color errorRed = Color(0xFFEF4444);

class ChildEducationCalculatorScreen extends ConsumerStatefulWidget {
  final String? clientId;
  
  const ChildEducationCalculatorScreen({super.key, this.clientId});

  @override
  ConsumerState<ChildEducationCalculatorScreen> createState() => _ChildEducationCalculatorScreenState();
}

// Model to hold controllers for each child
class _ChildData {
  final String id;
  final TextEditingController childNameCtrl;
  final TextEditingController childAgeCtrl;
  final TextEditingController rateOfReturnCtrl;
  final TextEditingController cost8th10thCtrl;
  final TextEditingController cost11th12thCtrl;
  final TextEditingController graduationCostCtrl;
  final TextEditingController postGradCostCtrl;
  final TextEditingController remainingYears10thCtrl;
  final TextEditingController remainingYears12thCtrl;
  final TextEditingController remainingYearsGradCtrl;
  final TextEditingController remainingYearsPostGradCtrl;

  _ChildData({
    required this.id,
    required this.childNameCtrl,
    required this.childAgeCtrl,
    required this.rateOfReturnCtrl,
    required this.cost8th10thCtrl,
    required this.cost11th12thCtrl,
    required this.graduationCostCtrl,
    required this.postGradCostCtrl,
    required this.remainingYears10thCtrl,
    required this.remainingYears12thCtrl,
    required this.remainingYearsGradCtrl,
    required this.remainingYearsPostGradCtrl,
  });

  void dispose() {
    childNameCtrl.dispose();
    childAgeCtrl.dispose();
    rateOfReturnCtrl.dispose();
    cost8th10thCtrl.dispose();
    cost11th12thCtrl.dispose();
    graduationCostCtrl.dispose();
    postGradCostCtrl.dispose();
    remainingYears10thCtrl.dispose();
    remainingYears12thCtrl.dispose();
    remainingYearsGradCtrl.dispose();
    remainingYearsPostGradCtrl.dispose();
  }
}

class _ChildEducationCalculatorScreenState extends ConsumerState<ChildEducationCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  String? _clientId;
  Client? _selectedClient;
  
  // Global rate of return (shared across all children)
  final _globalRateOfReturnCtrl = TextEditingController();
  
  // List of children
  List<_ChildData> _children = [];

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
    _globalRateOfReturnCtrl.dispose();
    for (var child in _children) {
      child.dispose();
    }
    super.dispose();
  }

  void _addChild() {
    setState(() {
      final childId = DateTime.now().millisecondsSinceEpoch.toString();
      _children.add(_ChildData(
        id: childId,
        childNameCtrl: TextEditingController(text: 'Child ${_children.length + 1}'),
        childAgeCtrl: TextEditingController(),
        rateOfReturnCtrl: TextEditingController(),
        cost8th10thCtrl: TextEditingController(),
        cost11th12thCtrl: TextEditingController(),
        graduationCostCtrl: TextEditingController(),
        postGradCostCtrl: TextEditingController(),
        remainingYears10thCtrl: TextEditingController(),
        remainingYears12thCtrl: TextEditingController(),
        remainingYearsGradCtrl: TextEditingController(),
        remainingYearsPostGradCtrl: TextEditingController(),
      ));
      
      // Sync rate of return from global controller
      final lastChild = _children.last;
      lastChild.rateOfReturnCtrl.text = _globalRateOfReturnCtrl.text;
      
      // Setup listeners for auto-calculation
      lastChild.childAgeCtrl.addListener(() => _updateRemainingYearsForChild(lastChild));
      _globalRateOfReturnCtrl.addListener(() {
        lastChild.rateOfReturnCtrl.text = _globalRateOfReturnCtrl.text;
      });
    });
  }

  void _removeChild(String childId) {
    setState(() {
      final index = _children.indexWhere((c) => c.id == childId);
      if (index != -1) {
        _children[index].dispose();
        _children.removeAt(index);
      }
    });
  }

  void _setupAutoCalculations() {
    // Setup global rate of return listener
    _globalRateOfReturnCtrl.addListener(() {
      for (var child in _children) {
        child.rateOfReturnCtrl.text = _globalRateOfReturnCtrl.text;
      }
      if (mounted) setState(() {});
    });
  }

  void _updateRemainingYearsForChild(_ChildData child) {
    final childAge = int.tryParse(child.childAgeCtrl.text) ?? 5;
    
    // Auto calculate remaining years based on typical education timeline
    child.remainingYears10thCtrl.text = (15 - childAge).toString().replaceAll('-', '0');
    child.remainingYears12thCtrl.text = (17 - childAge).toString().replaceAll('-', '0');
    child.remainingYearsGradCtrl.text = (18 - childAge).toString().replaceAll('-', '0');
    child.remainingYearsPostGradCtrl.text = (22 - childAge).toString().replaceAll('-', '0');
    
    if (mounted) setState(() {});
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
        
        // Load client data if available
        if (client.sipAmount != null && client.sipAmount! > 0 && _children.isNotEmpty) {
          // Use SIP amount as reference for education cost scaling
          final sipAmount = client.sipAmount!.toDouble();
          if (sipAmount > 10000) {
            // Scale education costs based on SIP capacity for first child
            final scale = sipAmount / 25000; // Base scale
            final firstChild = _children.first;
            firstChild.cost8th10thCtrl.text = (200000 * scale).toStringAsFixed(0);
            firstChild.cost11th12thCtrl.text = (300000 * scale).toStringAsFixed(0);
            firstChild.graduationCostCtrl.text = (1000000 * scale).toStringAsFixed(0);
            firstChild.postGradCostCtrl.text = (1500000 * scale).toStringAsFixed(0);
          }
        }
        
        // Auto-calculate remaining years after loading client data
        for (var child in _children) {
          _updateRemainingYearsForChild(child);
        }
      }
    } catch (e) {
      debugPrint('Error loading client data: $e');
    }
  }

  int _parseInt(TextEditingController controller) {
    return int.tryParse(controller.text.trim()) ?? 0;
  }

  double _parseDouble(TextEditingController controller) {
    return double.tryParse(controller.text.replaceAll(',', '').trim()) ?? 0;
  }

  ChildEducationInputs _getInputsForChild(_ChildData child) {
    return ChildEducationInputs(
      childName: child.childNameCtrl.text.trim().isEmpty ? 'Child' : child.childNameCtrl.text.trim(),
      childAge: _parseInt(child.childAgeCtrl),
      rateOfReturn: _parseDouble(child.rateOfReturnCtrl),
      age8th10th: 15,
      age11th12th: 17,
      ageGraduation: 18,
      agePostGrad: 22,
      currentCost8th10th: _parseDouble(child.cost8th10thCtrl),
      currentCost11th12th: _parseDouble(child.cost11th12thCtrl),
      currentCostGraduation: _parseDouble(child.graduationCostCtrl),
      currentCostPostGrad: _parseDouble(child.postGradCostCtrl),
    );
  }

  List<ChildEducationResult> _computeAllChildren() {
    final service = ChildEducationCalculatorService();
    return _children.map((child) => service.compute(_getInputsForChild(child))).toList();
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

  String _generateCombinedSummary(List<ChildEducationResult> results) {
    final buffer = StringBuffer();
    buffer.writeln('🎓 CHILD EDUCATION CALCULATOR - MULTIPLE CHILDREN\n');
    buffer.writeln('📊 TOTAL EDUCATION FUND REQUIREMENTS:');
    buffer.writeln('• Number of Children: ${results.length}');
    buffer.writeln('• Total Monthly SIP Required: ₹${_formatCurrency(_getTotalMonthlySip())}');
    buffer.writeln('• Total Future Value Required: ₹${_formatCurrency(_getTotalFutureValue())}\n');
    
    for (int i = 0; i < results.length; i++) {
      final result = results[i];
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

  Future<void> _saveResults(List<ChildEducationResult> results) async {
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
      final combinedSummary = _generateCombinedSummary(results);
      final combinedResults = {
        'children': results.map((r) => r.toJson()).toList(),
        'totalMonthlySip': _getTotalMonthlySip(),
        'totalFutureValue': _getTotalFutureValue(),
      };
      
      final usedTool = UsedTool(
        id: now.millisecondsSinceEpoch.toString(),
        clientId: _clientId!,
        type: ToolType.childEducation,
        date: now,
        notes: combinedSummary,
        results: combinedResults,
      );
      
      await supabaseService.addUsedTool(_clientId!, usedTool);
      ref.invalidate(clientUsedToolsProvider(_clientId!));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Child education plan saved successfully')),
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
    final allResults = _computeAllChildren();
    final totalMonthlySip = _getTotalMonthlySip();
    final totalFutureValue = _getTotalFutureValue();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Child Education Calculator'),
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
                onPressed: () => context.push('/clients/$_clientId?returnRoute=child-education-calculator-old'),
                tooltip: 'View Client Profile',
                style: IconButton.styleFrom(
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ),
            _isSaving
              ? const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.save),
                  tooltip: 'Save Plan',
                  onPressed: () => _saveResults(allResults),
                ),
          ],
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 1200;
          
          if (isWide) {
            return _buildWideLayout(allResults, totalMonthlySip, totalFutureValue);
          } else {
            return _buildNarrowLayout(allResults, totalMonthlySip, totalFutureValue);
          }
        },
      ),
    );
  }

  Widget _buildWideLayout(List<ChildEducationResult> allResults, double totalMonthlySip, double totalFutureValue) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left side - Inputs (2/3 width)
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildClientInfo(),
                  const SizedBox(height: 24),
                  _buildInputSections(),
                ],
              ),
            ),
          ),
        ),
        const VerticalDivider(),
        // Right side - Results (1/3 width)
        Expanded(
          flex: 1,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _buildResultsSection(allResults, totalMonthlySip, totalFutureValue),
          ),
        ),
      ],
    );
  }

  Widget _buildNarrowLayout(List<ChildEducationResult> allResults, double totalMonthlySip, double totalFutureValue) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _buildClientInfo(),
            const SizedBox(height: 24),
            _buildResultsSection(allResults, totalMonthlySip, totalFutureValue).animate().fadeIn().slideY(begin: -0.1),
            const SizedBox(height: 24),
            _buildInputSections(),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsSection(List<ChildEducationResult> allResults, double totalMonthlySip, double totalFutureValue) {
    return Column(
      children: [
        // Combined Total Card
        CalculatorResultCard(
          title: 'Total Education Fund Required (All Children)',
          mainValue: CurrencyFormatter.formatIndian(totalFutureValue),
          stats: [
            ResultStat(
              label: 'Total Monthly SIP',
              value: CurrencyFormatter.formatIndian(totalMonthlySip),
            ),
            ResultStat(
              label: 'Number of Children',
              value: '${allResults.length}',
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Individual child results
        ...allResults.asMap().entries.map((entry) {
          final index = entry.key;
          final result = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildChildResultCard(result, index + 1),
          );
        }),
      ],
    );
  }

  Widget _buildChildResultCard(ChildEducationResult result, int childNumber) {
    return SectionCard(
      title: '${result.childName} (Child $childNumber)',
      child: Column(
        children: [
          CalculatorResultCard(
            title: 'Monthly SIP Required',
            mainValue: CurrencyFormatter.formatIndian(result.totalMonthlySip),
            stats: [
              ResultStat(
                label: 'Age',
                value: '${result.childAge} years',
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildEducationStagesBreakdown(result),
        ],
      ),
    );
  }

  Widget _buildEducationStagesBreakdown(ChildEducationResult result) {
    return SectionCard(
      title: 'Education Stages Breakdown',
      child: Column(
        children: [
          _buildStageCard('10th Standard', result.stage8th10th),
          const SizedBox(height: 12),
          _buildStageCard('12th Standard', result.stage11th12th),
          const SizedBox(height: 12),
          _buildStageCard('Graduation', result.stageGraduation),
          const SizedBox(height: 12),
          _buildStageCard('Post-Graduation', result.stagePostGrad),
        ],
      ),
    );
  }

  Widget _buildStageCard(String title, EducationStageResult stage) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '${stage.remainingYears} years',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Future Cost',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatIndian(stage.futureCost),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Monthly SIP',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatIndian(stage.monthlySip),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientInfo() {
    if (_selectedClient == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.orange.shade200, width: 1),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.orange.shade700, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'No client selected. Please select a client from the Goal Identification screen to save results.',
                style: TextStyle(color: Colors.orange.shade700, fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.blue.shade100,
            child: Text(
              _selectedClient!.name.isNotEmpty 
                  ? _selectedClient!.name[0].toUpperCase()
                  : 'C',
              style: TextStyle(
                color: Colors.blue.shade800,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedClient!.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (_selectedClient!.email != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    _selectedClient!.email!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
                if (_selectedClient!.phone != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    _selectedClient!.phone!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Icon(
            Icons.check_circle,
            color: Colors.green.shade600,
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildInputSections() {
    return Column(
      children: [
        // Add Child Button - HIGHLY VISIBLE with gradient and animation
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [deepBlue.withOpacity(0.2), deepBlue.withOpacity(0.05)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: deepBlue.withOpacity(0.5),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: deepBlue.withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ElevatedButton.icon(
            onPressed: _addChild,
            icon: const Icon(Icons.add_circle, size: 28),
            label: Text(
              _children.isEmpty 
                  ? '➕ ADD YOUR FIRST CHILD' 
                  : 'ADD ANOTHER CHILD (${_children.length} ${_children.length == 1 ? 'child' : 'children'})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: deepBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
            ),
          ),
        ),
        const SizedBox(height: 24),
        
        // Global Rate of Return Section
        _buildCollapsibleSection(
          title: 'Global Settings',
          subtitle: 'Rate of return applied to all children',
          icon: Icons.settings,
          fields: [
            PercentField(
              label: 'Rate of Return (%)',
              controller: _globalRateOfReturnCtrl,
              onChanged: (_) => setState(() {}),
              min: 5,
              max: 25,
            ),
          ],
        ),
        const SizedBox(height: 24),
        
        // Children Forms
        ..._children.asMap().entries.map((entry) {
          final index = entry.key;
          final child = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: _buildChildForm(child, index + 1),
          );
        }),
        
        const SizedBox(height: 16),
        
        // Excel Formulas Information
        _buildFormulasInfo(),
      ],
    );
  }

  Widget _buildChildForm(_ChildData child, int childNumber) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: primaryGold.withOpacity(0.3), width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with child name and remove button
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: child.childNameCtrl,
                    decoration: InputDecoration(
                      labelText: 'Child Name',
                      hintText: 'Enter child name',
                      prefixIcon: const Icon(Icons.person),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                if (_children.length > 1) ...[
                  const SizedBox(width: 12),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _removeChild(child.id),
                    tooltip: 'Remove Child',
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            
            // Setup Section
            TwoFieldRow(
              leftField: NumberField(
                label: 'Child Age',
                controller: child.childAgeCtrl,
                onChanged: (_) => setState(() {}),
                suffix: 'years',
              ),
              rightField: PercentField(
                label: 'Rate of Return',
                controller: child.rateOfReturnCtrl,
                onChanged: (_) => setState(() {}),
                min: 5,
                max: 25,
              ),
            ),
            const SizedBox(height: 16),
            
            // Education Stages Section
            const SectionDivider(title: 'Education Costs'),
            CurrencyField(
              label: '8th-10th Std Cost',
              controller: child.cost8th10thCtrl,
              onChanged: (_) => setState(() {}),
              helperText: 'Total cost for 8th to 10th standard',
            ),
            const SizedBox(height: 12),
            CurrencyField(
              label: '11th-12th Std Cost',
              controller: child.cost11th12thCtrl,
              onChanged: (_) => setState(() {}),
              helperText: 'Total cost for 11th to 12th standard',
            ),
            const SizedBox(height: 12),
            CurrencyField(
              label: 'Graduation Cost',
              controller: child.graduationCostCtrl,
              onChanged: (_) => setState(() {}),
              helperText: 'Total graduation/bachelor degree cost',
            ),
            const SizedBox(height: 12),
            CurrencyField(
              label: 'Post-Graduation Cost',
              controller: child.postGradCostCtrl,
              onChanged: (_) => setState(() {}),
              helperText: 'Total master\'s/professional degree cost',
            ),
            const SizedBox(height: 16),
            
            // Remaining Years Section (read-only, auto-calculated)
            const SectionDivider(title: 'Remaining Years (Auto-calculated)'),
            TwoFieldRow(
              leftField: NumberField(
                label: 'Remaining years for 10th',
                controller: child.remainingYears10thCtrl,
                onChanged: (_) => setState(() {}),
                suffix: 'years',
                enabled: false,
              ),
              rightField: NumberField(
                label: 'Remaining years for 12th',
                controller: child.remainingYears12thCtrl,
                onChanged: (_) => setState(() {}),
                suffix: 'years',
                enabled: false,
              ),
            ),
            const SizedBox(height: 12),
            TwoFieldRow(
              leftField: NumberField(
                label: 'Remaining years for Graduation',
                controller: child.remainingYearsGradCtrl,
                onChanged: (_) => setState(() {}),
                suffix: 'years',
                enabled: false,
              ),
              rightField: NumberField(
                label: 'Remaining years for Post-Graduation',
                controller: child.remainingYearsPostGradCtrl,
                onChanged: (_) => setState(() {}),
                suffix: 'years',
                enabled: false,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormulasInfo() {
    return SectionCard(
      title: 'Excel Formulas Used',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This calculator mirrors Excel financial functions:',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          const Text('• Future Value = FV(rate, years, -cost)'),
          const Text('• Monthly SIP = PMT(rate/12, years*12, -cost)'),
          const Text('• Inflation adjusted at 6% per annum'),
          const SizedBox(height: 8),
          Text(
            'All calculations use the exact same logic as Excel spreadsheets.',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollapsibleSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Widget> fields,
  }) {
    return _CollapsibleSection(
      title: title,
      subtitle: subtitle,
      icon: icon,
      fields: fields,
    );
  }
}

class _CollapsibleSection extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Widget> fields;

  const _CollapsibleSection({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.fields,
  });

  @override
  State<_CollapsibleSection> createState() => _CollapsibleSectionState();
}

class _CollapsibleSectionState extends State<_CollapsibleSection> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => isExpanded = !isExpanded),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    widget.icon,
                    color: Theme.of(context).primaryColor,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          widget.subtitle,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.grey.shade600,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: widget.fields,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
