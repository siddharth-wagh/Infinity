import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../shared/indian_currency_utils.dart';
import '../../widgets/calculator_disclaimer.dart';
import 'shared/futuristic_calculator_widgets.dart';

const Color childMarriagePurple = Color(0xFFA855F7);
const Color softWhite = Color(0xFFF8FAFC);

class ChildMarriageCalculatorScreen extends ConsumerStatefulWidget {
  final String? clientId;
  
  const ChildMarriageCalculatorScreen({super.key, this.clientId});

  @override
  ConsumerState<ChildMarriageCalculatorScreen> createState() => _ChildMarriageCalculatorScreenState();
}

class _ChildMarriageCalculatorScreenState extends ConsumerState<ChildMarriageCalculatorScreen> {
  // Input Controllers
  final TextEditingController _currentAgeCtrl = TextEditingController(text: '35');
  final TextEditingController _childCurrentAgeCtrl = TextEditingController(text: '5');
  final TextEditingController _childMarriageAgeCtrl = TextEditingController(text: '25');
  final TextEditingController _currentExpenseCtrl = TextEditingController(text: '1000000');
  final TextEditingController _inflationCtrl = TextEditingController(text: '6');
  final TextEditingController _expectedReturnCtrl = TextEditingController(text: '12');
  final TextEditingController _existingInvestmentCtrl = TextEditingController(text: '0');
  final TextEditingController _existingReturnCtrl = TextEditingController(text: '12');
  
  // Results
  double? _requiredCorpus;
  double? _monthlySIP;
  double? _futureExpense;
  double? _existingInvestmentValue;
  double? _yearsToMarriage;
  double? _totalInvestment;
  double? _totalReturns;
  
  String? _clientId;
  Client? _selectedClient;

  @override
  void initState() {
    super.initState();
    _clientId = widget.clientId;
    _loadClientData();
    _compute();
  }

  Future<void> _loadClientData() async {
    if (_clientId != null) {
      try {
        final clients = await ref.read(clientsProvider.future);
        final client = clients.firstWhere(
          (c) => c.id == _clientId,
          orElse: () => clients.first,
        );
        if (mounted) {
          setState(() {
            _selectedClient = client;
          });
        }
      } catch (e) {
        print('Error loading client: $e');
      }
    }
  }

  @override
  void dispose() {
    _currentAgeCtrl.dispose();
    _childCurrentAgeCtrl.dispose();
    _childMarriageAgeCtrl.dispose();
    _currentExpenseCtrl.dispose();
    _inflationCtrl.dispose();
    _expectedReturnCtrl.dispose();
    _existingInvestmentCtrl.dispose();
    _existingReturnCtrl.dispose();
    super.dispose();
  }

  void _compute() {
    try {
      final currentAge = double.tryParse(_currentAgeCtrl.text) ?? 35;
      final childCurrentAge = double.tryParse(_childCurrentAgeCtrl.text) ?? 5;
      final childMarriageAge = double.tryParse(_childMarriageAgeCtrl.text) ?? 25;
      final currentExpense = double.tryParse(_currentExpenseCtrl.text.replaceAll(',', '')) ?? 1000000;
      final inflation = (double.tryParse(_inflationCtrl.text) ?? 6) / 100;
      final expectedReturn = (double.tryParse(_expectedReturnCtrl.text) ?? 12) / 100;
      final existingInvestment = double.tryParse(_existingInvestmentCtrl.text.replaceAll(',', '')) ?? 0;
      final existingReturn = (double.tryParse(_existingReturnCtrl.text) ?? 12) / 100;
      
      final yearsToMarriage = childMarriageAge - childCurrentAge;
      
      if (yearsToMarriage <= 0) {
        setState(() {
          _requiredCorpus = null;
          _monthlySIP = null;
          _futureExpense = null;
          _existingInvestmentValue = null;
        });
        return;
      }
      
      // Future expense at child's marriage age
      final futureExpense = currentExpense * math.pow(1 + inflation, yearsToMarriage);
      
      // Value of existing investment at child's marriage age
      final existingInvestmentValue = existingInvestment * math.pow(1 + existingReturn, yearsToMarriage);
      
      // Required corpus (one-time expense for child's marriage)
      final requiredCorpus = futureExpense;
      
      // Monthly SIP needed (PMT formula)
      final monthlyReturn = expectedReturn / 12;
      final monthsToMarriage = yearsToMarriage * 12;
      
      double monthlySIP = 0;
      double totalInvestment = 0;
      double totalReturns = 0;
      
      if (requiredCorpus > existingInvestmentValue) {
        final shortfall = requiredCorpus - existingInvestmentValue;
        if (monthlyReturn > 0 && monthsToMarriage > 0) {
          monthlySIP = shortfall * monthlyReturn / (math.pow(1 + monthlyReturn, monthsToMarriage) - 1);
        } else {
          monthlySIP = shortfall / monthsToMarriage;
        }
        
        // Calculate total investment and returns
        totalInvestment = monthlySIP * monthsToMarriage;
        totalReturns = requiredCorpus - totalInvestment - existingInvestmentValue;
      }
      
      setState(() {
        _futureExpense = futureExpense;
        _existingInvestmentValue = existingInvestmentValue;
        _requiredCorpus = requiredCorpus;
        _monthlySIP = monthlySIP;
        _yearsToMarriage = yearsToMarriage;
        _totalInvestment = totalInvestment;
        _totalReturns = totalReturns;
      });
    } catch (e) {
      print('Error computing: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.grey.shade800),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Child\'s Marriage Calculator',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Colors.grey.shade900,
            fontFamily: 'SF Pro Display',
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 1000) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CalculatorDisclaimer(),
                          const SizedBox(height: 16),
                          FuturisticInputSection(
                            title: 'Inputs',
                            accentColor: childMarriagePurple,
                            icon: Icons.celebration,
                            fields: [
                              FuturisticNumberField(
                                label: 'Your Current Age',
                                controller: _currentAgeCtrl,
                                suffix: 'years',
                                onChanged: (_) => _compute(),
                                accentColor: childMarriagePurple,
                              ),
                              FuturisticTwoFieldRow(
                                leftField: FuturisticNumberField(
                                  label: 'Child\'s Current Age',
                                  controller: _childCurrentAgeCtrl,
                                  suffix: 'years',
                                  onChanged: (_) => _compute(),
                                  accentColor: childMarriagePurple,
                                ),
                                rightField: FuturisticNumberField(
                                  label: 'Planned Marriage Age',
                                  controller: _childMarriageAgeCtrl,
                                  suffix: 'years',
                                  onChanged: (_) => _compute(),
                                  accentColor: childMarriagePurple,
                                ),
                              ),
                              FuturisticCurrencyField(
                                label: 'Current Marriage Expense Estimate',
                                controller: _currentExpenseCtrl,
                                onChanged: (_) => _compute(),
                                accentColor: childMarriagePurple,
                              ),
                              FuturisticTwoFieldRow(
                                leftField: FuturisticPercentField(
                                  label: 'Expected Inflation Rate',
                                  controller: _inflationCtrl,
                                  onChanged: (_) => _compute(),
                                  accentColor: childMarriagePurple,
                                ),
                                rightField: FuturisticPercentField(
                                  label: 'Expected Return on Investment',
                                  controller: _expectedReturnCtrl,
                                  onChanged: (_) => _compute(),
                                  accentColor: childMarriagePurple,
                                ),
                              ),
                              FuturisticAccordion(
                                title: 'Existing Investment (Optional)',
                                icon: Icons.account_balance_wallet,
                                accentColor: childMarriagePurple,
                                child: Column(
                                  children: [
                                    FuturisticCurrencyField(
                                      label: 'Existing Investment',
                                      controller: _existingInvestmentCtrl,
                                      onChanged: (_) => _compute(),
                                      accentColor: childMarriagePurple,
                                    ),
                                    FuturisticPercentField(
                                      label: 'Return on Existing Investment',
                                      controller: _existingReturnCtrl,
                                      onChanged: (_) => _compute(),
                                      accentColor: childMarriagePurple,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 3,
                    child: _buildResultsSection(),
                  ),
                ],
              ),
            );
          } else {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CalculatorDisclaimer(),
                  const SizedBox(height: 12),
                  FuturisticInputSection(
                    title: 'Inputs',
                    accentColor: childMarriagePurple,
                    icon: Icons.celebration,
                    fields: [
                      FuturisticNumberField(
                        label: 'Your Current Age',
                        controller: _currentAgeCtrl,
                        suffix: 'years',
                        onChanged: (_) => _compute(),
                        accentColor: childMarriagePurple,
                      ),
                      FuturisticTwoFieldRow(
                        leftField: FuturisticNumberField(
                          label: 'Child\'s Current Age',
                          controller: _childCurrentAgeCtrl,
                          suffix: 'years',
                          onChanged: (_) => _compute(),
                          accentColor: childMarriagePurple,
                        ),
                        rightField: FuturisticNumberField(
                          label: 'Planned Marriage Age',
                          controller: _childMarriageAgeCtrl,
                          suffix: 'years',
                          onChanged: (_) => _compute(),
                          accentColor: childMarriagePurple,
                        ),
                      ),
                      FuturisticCurrencyField(
                        label: 'Current Marriage Expense Estimate',
                        controller: _currentExpenseCtrl,
                        onChanged: (_) => _compute(),
                        accentColor: childMarriagePurple,
                      ),
                      FuturisticTwoFieldRow(
                        leftField: FuturisticPercentField(
                          label: 'Expected Inflation Rate',
                          controller: _inflationCtrl,
                          onChanged: (_) => _compute(),
                          accentColor: childMarriagePurple,
                        ),
                        rightField: FuturisticPercentField(
                          label: 'Expected Return on Investment',
                          controller: _expectedReturnCtrl,
                          onChanged: (_) => _compute(),
                          accentColor: childMarriagePurple,
                        ),
                      ),
                      FuturisticAccordion(
                        title: 'Existing Investment (Optional)',
                        icon: Icons.account_balance_wallet,
                        accentColor: childMarriagePurple,
                        child: Column(
                          children: [
                            FuturisticCurrencyField(
                              label: 'Existing Investment',
                              controller: _existingInvestmentCtrl,
                              onChanged: (_) => _compute(),
                              accentColor: childMarriagePurple,
                            ),
                            FuturisticPercentField(
                              label: 'Return on Existing Investment',
                              controller: _existingReturnCtrl,
                              onChanged: (_) => _compute(),
                              accentColor: childMarriagePurple,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (_requiredCorpus != null && _monthlySIP != null) ...[
                    const SizedBox(height: 12),
                    _buildResultsSection(),
                  ],
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildResultsSection() {
    if (_requiredCorpus == null || _monthlySIP == null) {
      return const SizedBox.shrink();
    }
    
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [childMarriagePurple.withOpacity(0.1), childMarriagePurple.withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: childMarriagePurple.withOpacity(0.3), width: 1),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: childMarriagePurple.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.celebration, color: childMarriagePurple, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Child\'s Marriage Planning Results',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_yearsToMarriage!.toStringAsFixed(0)} years to achieve your goal',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          
          // Primary Result Card - Monthly SIP
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [childMarriagePurple, childMarriagePurple.withOpacity(0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: childMarriagePurple.withOpacity(0.4),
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
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.trending_up, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Monthly SIP Required',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                          Text(
                            'Start investing today',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  IndianCurrencyUtils.formatCurrencyFull(_monthlySIP!),
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Annual SIP: ${IndianCurrencyUtils.formatCurrencyFull(_monthlySIP! * 12)}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          // Secondary Cards Row
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.account_balance_wallet, color: childMarriagePurple, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Required Corpus',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        IndianCurrencyUtils.formatCurrencyFull(_requiredCorpus!),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Total amount needed',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.attach_money, color: childMarriagePurple, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Future Expense',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        IndianCurrencyUtils.formatCurrencyFull(_futureExpense!),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'At child\'s marriage age',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Investment Breakdown Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.pie_chart, color: childMarriagePurple, size: 24),
                    const SizedBox(width: 12),
                    Text(
                      'Investment Breakdown',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildBreakdownRow('Total Investment', _totalInvestment ?? 0, childMarriagePurple),
                const SizedBox(height: 12),
                _buildBreakdownRow('Existing Investment Value', _existingInvestmentValue ?? 0, Colors.blue),
                if (_totalReturns != null && _totalReturns! > 0) ...[
                  const SizedBox(height: 12),
                  _buildBreakdownRow('Expected Returns', _totalReturns!, Colors.green),
                ],
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: childMarriagePurple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: childMarriagePurple, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'You need to invest ${IndianCurrencyUtils.formatCurrencyFull(_monthlySIP!)} monthly for ${_yearsToMarriage!.toStringAsFixed(0)} years to achieve your goal.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                            height: 1.4,
                          ),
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
    );
  }
  
  Widget _buildBreakdownRow(String label, double value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),
        Text(
          IndianCurrencyUtils.formatCurrencyFull(value),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

