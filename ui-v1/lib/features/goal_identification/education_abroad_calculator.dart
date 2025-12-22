import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../shared/indian_currency_utils.dart';
import '../../widgets/calculator_disclaimer.dart';
import 'shared/futuristic_calculator_widgets.dart';

const Color educationIndigo = Color(0xFF6366F1);
const Color softWhite = Color(0xFFF8FAFC);

class EducationAbroadCalculatorScreen extends ConsumerStatefulWidget {
  final String? clientId;
  
  const EducationAbroadCalculatorScreen({super.key, this.clientId});

  @override
  ConsumerState<EducationAbroadCalculatorScreen> createState() => _EducationAbroadCalculatorScreenState();
}

class _EducationAbroadCalculatorScreenState extends ConsumerState<EducationAbroadCalculatorScreen> {
  // Input Controllers
  final TextEditingController _childAgeCtrl = TextEditingController(text: '10');
  final TextEditingController _educationAgeCtrl = TextEditingController(text: '18');
  final TextEditingController _currentCostCtrl = TextEditingController(text: '5000000');
  final TextEditingController _courseDurationCtrl = TextEditingController(text: '4');
  final TextEditingController _inflationCtrl = TextEditingController(text: '7');
  final TextEditingController _expectedReturnCtrl = TextEditingController(text: '12');
  final TextEditingController _existingInvestmentCtrl = TextEditingController(text: '0');
  final TextEditingController _existingReturnCtrl = TextEditingController(text: '12');
  
  // Results
  double? _futureCostPerYear;
  double? _totalRequired;
  double? _monthlySIP;
  double? _existingInvestmentValue;
  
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
    _childAgeCtrl.dispose();
    _educationAgeCtrl.dispose();
    _currentCostCtrl.dispose();
    _courseDurationCtrl.dispose();
    _inflationCtrl.dispose();
    _expectedReturnCtrl.dispose();
    _existingInvestmentCtrl.dispose();
    _existingReturnCtrl.dispose();
    super.dispose();
  }

  void _compute() {
    try {
      final childAge = double.tryParse(_childAgeCtrl.text) ?? 10;
      final educationAge = double.tryParse(_educationAgeCtrl.text) ?? 18;
      final currentCost = double.tryParse(_currentCostCtrl.text.replaceAll(',', '')) ?? 5000000;
      final courseDuration = double.tryParse(_courseDurationCtrl.text) ?? 4;
      final inflation = (double.tryParse(_inflationCtrl.text) ?? 7) / 100;
      final expectedReturn = (double.tryParse(_expectedReturnCtrl.text) ?? 12) / 100;
      final existingInvestment = double.tryParse(_existingInvestmentCtrl.text.replaceAll(',', '')) ?? 0;
      final existingReturn = (double.tryParse(_existingReturnCtrl.text) ?? 12) / 100;
      
      final yearsToEducation = educationAge - childAge;
      
      if (yearsToEducation <= 0) {
        setState(() {
          _futureCostPerYear = null;
          _totalRequired = null;
          _monthlySIP = null;
          _existingInvestmentValue = null;
        });
        return;
      }
      
      // Future cost per year with inflation
      final futureCostPerYear = currentCost * math.pow(1 + inflation, yearsToEducation);
      
      // Total required for entire course (considering inflation during course)
      double totalRequired = 0;
      for (int year = 0; year < courseDuration.toInt(); year++) {
        totalRequired += futureCostPerYear * math.pow(1 + inflation, year);
      }
      
      // Value of existing investment at education age
      final existingInvestmentValue = existingInvestment * math.pow(1 + existingReturn, yearsToEducation);
      
      // Monthly SIP needed
      final shortfall = totalRequired - existingInvestmentValue;
      final monthlyReturn = expectedReturn / 12;
      final monthsToEducation = yearsToEducation * 12;
      
      double monthlySIP = 0;
      if (shortfall > 0) {
        if (monthlyReturn > 0 && monthsToEducation > 0) {
          monthlySIP = shortfall * monthlyReturn / (math.pow(1 + monthlyReturn, monthsToEducation) - 1);
        } else {
          monthlySIP = shortfall / monthsToEducation;
        }
      }
      
      setState(() {
        _futureCostPerYear = futureCostPerYear;
        _totalRequired = totalRequired;
        _monthlySIP = monthlySIP;
        _existingInvestmentValue = existingInvestmentValue;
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
          'Education Abroad Calculator',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Colors.grey.shade900,
            fontFamily: 'SF Pro Display',
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 1000) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 1,
                    child: Column(
                      children: [
                        const CalculatorDisclaimer(),
                        const SizedBox(height: 24),
                        FuturisticInputSection(
                          title: 'Inputs',
                          subtitle: 'Enter your details',
                          accentColor: educationIndigo,
                          icon: Icons.school,
                          fields: [
                            FuturisticTwoFieldRow(
                              leftField: FuturisticNumberField(
                                label: 'Child\'s Current Age',
                                controller: _childAgeCtrl,
                                suffix: 'years',
                                onChanged: (_) => _compute(),
                                accentColor: educationIndigo,
                              ),
                              rightField: FuturisticNumberField(
                                label: 'Education Start Age',
                                controller: _educationAgeCtrl,
                                suffix: 'years',
                                onChanged: (_) => _compute(),
                                accentColor: educationIndigo,
                              ),
                            ),
                            FuturisticCurrencyField(
                              label: 'Current Annual Cost',
                              controller: _currentCostCtrl,
                              onChanged: (_) => _compute(),
                              helperText: 'Current annual cost',
                              accentColor: educationIndigo,
                            ),
                            FuturisticNumberField(
                              label: 'Course Duration',
                              controller: _courseDurationCtrl,
                              suffix: 'years',
                              onChanged: (_) => _compute(),
                              helperText: 'Duration of the course',
                              accentColor: educationIndigo,
                            ),
                            FuturisticTwoFieldRow(
                              leftField: FuturisticPercentField(
                                label: 'Expected Inflation Rate',
                                controller: _inflationCtrl,
                                onChanged: (_) => _compute(),
                                helperText: 'Education cost inflation',
                                accentColor: educationIndigo,
                              ),
                              rightField: FuturisticPercentField(
                                label: 'Expected Return on Investment',
                                controller: _expectedReturnCtrl,
                                onChanged: (_) => _compute(),
                                helperText: 'Annual return on SIP',
                                accentColor: educationIndigo,
                              ),
                            ),
                            FuturisticCurrencyField(
                              label: 'Existing Investment',
                              controller: _existingInvestmentCtrl,
                              onChanged: (_) => _compute(),
                              helperText: 'Current investments',
                              accentColor: educationIndigo,
                            ),
                            FuturisticPercentField(
                              label: 'Return on Existing Investment',
                              controller: _existingReturnCtrl,
                              onChanged: (_) => _compute(),
                              helperText: 'Annual return rate',
                              accentColor: educationIndigo,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 1,
                    child: _buildResultsSection(),
                  ),
                ],
              );
            } else {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CalculatorDisclaimer(),
                  const SizedBox(height: 24),
                  FuturisticInputSection(
                    title: 'Inputs',
                    subtitle: 'Enter your details',
                    accentColor: educationIndigo,
                    icon: Icons.school,
                    fields: [
                      FuturisticTwoFieldRow(
                        leftField: FuturisticNumberField(
                          label: 'Child\'s Current Age',
                          controller: _childAgeCtrl,
                          suffix: 'years',
                          onChanged: (_) => _compute(),
                          accentColor: educationIndigo,
                        ),
                        rightField: FuturisticNumberField(
                          label: 'Education Start Age',
                          controller: _educationAgeCtrl,
                          suffix: 'years',
                          onChanged: (_) => _compute(),
                          accentColor: educationIndigo,
                        ),
                      ),
                      FuturisticCurrencyField(
                        label: 'Current Annual Cost',
                        controller: _currentCostCtrl,
                        onChanged: (_) => _compute(),
                        helperText: 'Current annual cost',
                        accentColor: educationIndigo,
                      ),
                      FuturisticNumberField(
                        label: 'Course Duration',
                        controller: _courseDurationCtrl,
                        suffix: 'years',
                        onChanged: (_) => _compute(),
                        helperText: 'Duration of the course',
                        accentColor: educationIndigo,
                      ),
                      FuturisticTwoFieldRow(
                        leftField: FuturisticPercentField(
                          label: 'Expected Inflation Rate',
                          controller: _inflationCtrl,
                          onChanged: (_) => _compute(),
                          helperText: 'Education cost inflation',
                          accentColor: educationIndigo,
                        ),
                        rightField: FuturisticPercentField(
                          label: 'Expected Return on Investment',
                          controller: _expectedReturnCtrl,
                          onChanged: (_) => _compute(),
                          helperText: 'Annual return on SIP',
                          accentColor: educationIndigo,
                        ),
                      ),
                      FuturisticCurrencyField(
                        label: 'Existing Investment',
                        controller: _existingInvestmentCtrl,
                        onChanged: (_) => _compute(),
                        helperText: 'Current investments',
                        accentColor: educationIndigo,
                      ),
                      FuturisticPercentField(
                        label: 'Return on Existing Investment',
                        controller: _existingReturnCtrl,
                        onChanged: (_) => _compute(),
                        helperText: 'Annual return rate',
                        accentColor: educationIndigo,
                      ),
                    ],
                  ),
                  if (_totalRequired != null && _monthlySIP != null) ...[
                    const SizedBox(height: 24),
                    _buildResultsSection(),
                  ],
                ],
              );
            }
          },
        ),
      ),
    );
  }

  Widget _buildResultsSection() {
    if (_totalRequired == null || _monthlySIP == null) {
      return const SizedBox.shrink();
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: educationIndigo.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.analytics, color: educationIndigo, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Results',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade900,
                  fontFamily: 'SF Pro Display',
                ),
              ),
            ],
          ),
        ),
        FuturisticResultCard(
          title: 'Required Monthly SIP',
          mainValue: IndianCurrencyUtils.formatCurrencyFull(_monthlySIP! * 12),
          subtitle: 'Annual SIP amount',
          accentColor: educationIndigo,
          icon: Icons.trending_up,
          isPrimary: true,
          stats: [
            FuturisticStat(
              label: 'Monthly SIP',
              value: IndianCurrencyUtils.formatCurrencyFull(_monthlySIP!),
              accentColor: educationIndigo,
            ),
            FuturisticStat(
              label: 'Cost per Year',
              value: IndianCurrencyUtils.formatCurrencyFull(_futureCostPerYear!),
              accentColor: educationIndigo,
            ),
          ],
        ),
        FuturisticResultCard(
          title: 'Total Education Fund Required',
          mainValue: IndianCurrencyUtils.formatCurrencyFull(_totalRequired!),
          subtitle: 'Total amount needed',
          accentColor: educationIndigo,
          icon: Icons.account_balance_wallet,
          stats: [
            FuturisticStat(
              label: 'Existing Investment Value',
              value: IndianCurrencyUtils.formatCurrencyFull(_existingInvestmentValue!),
              accentColor: educationIndigo,
            ),
          ],
        ),
      ],
    );
  }
}

