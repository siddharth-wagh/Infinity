import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../shared/indian_currency_utils.dart';
import '../../widgets/calculator_disclaimer.dart';
import 'shared/futuristic_calculator_widgets.dart';

const Color businessEmerald = Color(0xFF10B981);
const Color softWhite = Color(0xFFF8FAFC);

class BusinessStartupCalculatorScreen extends ConsumerStatefulWidget {
  final String? clientId;
  
  const BusinessStartupCalculatorScreen({super.key, this.clientId});

  @override
  ConsumerState<BusinessStartupCalculatorScreen> createState() => _BusinessStartupCalculatorScreenState();
}

class _BusinessStartupCalculatorScreenState extends ConsumerState<BusinessStartupCalculatorScreen> {
  // Input Controllers
  final TextEditingController _currentAgeCtrl = TextEditingController(text: '28');
  final TextEditingController _startupAgeCtrl = TextEditingController(text: '35');
  final TextEditingController _initialCapitalCtrl = TextEditingController(text: '1000000');
  final TextEditingController _workingCapitalCtrl = TextEditingController(text: '500000');
  final TextEditingController _inflationCtrl = TextEditingController(text: '6');
  final TextEditingController _expectedReturnCtrl = TextEditingController(text: '12');
  final TextEditingController _existingSavingsCtrl = TextEditingController(text: '0');
  final TextEditingController _monthlyContributionCtrl = TextEditingController(text: '0');
  
  // Results
  double? _futureInitialCapital;
  double? _futureWorkingCapital;
  double? _totalRequired;
  double? _monthlySIP;
  double? _existingSavingsValue;
  double? _contributionValue;
  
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
    _startupAgeCtrl.dispose();
    _initialCapitalCtrl.dispose();
    _workingCapitalCtrl.dispose();
    _inflationCtrl.dispose();
    _expectedReturnCtrl.dispose();
    _existingSavingsCtrl.dispose();
    _monthlyContributionCtrl.dispose();
    super.dispose();
  }

  void _compute() {
    try {
      final currentAge = double.tryParse(_currentAgeCtrl.text) ?? 28;
      final startupAge = double.tryParse(_startupAgeCtrl.text) ?? 35;
      final initialCapital = double.tryParse(_initialCapitalCtrl.text.replaceAll(',', '')) ?? 1000000;
      final workingCapital = double.tryParse(_workingCapitalCtrl.text.replaceAll(',', '')) ?? 500000;
      final inflation = (double.tryParse(_inflationCtrl.text) ?? 6) / 100;
      final expectedReturn = (double.tryParse(_expectedReturnCtrl.text) ?? 12) / 100;
      final existingSavings = double.tryParse(_existingSavingsCtrl.text.replaceAll(',', '')) ?? 0;
      final monthlyContribution = double.tryParse(_monthlyContributionCtrl.text.replaceAll(',', '')) ?? 0;
      
      final yearsToStartup = startupAge - currentAge;
      
      if (yearsToStartup <= 0) {
        setState(() {
          _futureInitialCapital = null;
          _futureWorkingCapital = null;
          _totalRequired = null;
          _monthlySIP = null;
          _existingSavingsValue = null;
          _contributionValue = null;
        });
        return;
      }
      
      // Future capital requirements with inflation
      final futureInitialCapital = initialCapital * math.pow(1 + inflation, yearsToStartup);
      final futureWorkingCapital = workingCapital * math.pow(1 + inflation, yearsToStartup);
      final totalRequired = futureInitialCapital + futureWorkingCapital;
      
      // Value of existing savings at startup age
      final existingSavingsValue = existingSavings * math.pow(1 + expectedReturn, yearsToStartup);
      
      // Value of monthly contributions (if any)
      final monthlyReturn = expectedReturn / 12;
      final monthsToStartup = yearsToStartup * 12;
      double contributionValue = 0;
      if (monthlyContribution > 0 && monthlyReturn > 0 && monthsToStartup > 0) {
        contributionValue = monthlyContribution * ((math.pow(1 + monthlyReturn, monthsToStartup) - 1) / monthlyReturn);
      } else if (monthlyContribution > 0) {
        contributionValue = monthlyContribution * monthsToStartup;
      }
      
      // Monthly SIP needed (additional)
      final totalAvailable = existingSavingsValue + contributionValue;
      final shortfall = totalRequired - totalAvailable;
      
      double monthlySIP = 0;
      if (shortfall > 0) {
        if (monthlyReturn > 0 && monthsToStartup > 0) {
          monthlySIP = shortfall * monthlyReturn / (math.pow(1 + monthlyReturn, monthsToStartup) - 1);
        } else {
          monthlySIP = shortfall / monthsToStartup;
        }
      }
      
      setState(() {
        _futureInitialCapital = futureInitialCapital;
        _futureWorkingCapital = futureWorkingCapital;
        _totalRequired = totalRequired;
        _monthlySIP = monthlySIP;
        _existingSavingsValue = existingSavingsValue;
        _contributionValue = contributionValue;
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
          'Business/Startup Calculator',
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
                          accentColor: businessEmerald,
                          icon: Icons.business,
                          fields: [
                            FuturisticTwoFieldRow(
                              leftField: FuturisticNumberField(
                                label: 'Current Age',
                                controller: _currentAgeCtrl,
                                suffix: 'years',
                                onChanged: (_) => _compute(),
                                accentColor: businessEmerald,
                              ),
                              rightField: FuturisticNumberField(
                                label: 'Planned Startup Age',
                                controller: _startupAgeCtrl,
                                suffix: 'years',
                                onChanged: (_) => _compute(),
                                accentColor: businessEmerald,
                              ),
                            ),
                            FuturisticCurrencyField(
                              label: 'Initial Capital Required',
                              controller: _initialCapitalCtrl,
                              onChanged: (_) => _compute(),
                              helperText: 'One-time setup capital',
                              accentColor: businessEmerald,
                            ),
                            FuturisticCurrencyField(
                              label: 'Working Capital Required',
                              controller: _workingCapitalCtrl,
                              onChanged: (_) => _compute(),
                              helperText: 'Operating capital',
                              accentColor: businessEmerald,
                            ),
                            FuturisticTwoFieldRow(
                              leftField: FuturisticPercentField(
                                label: 'Expected Inflation Rate',
                                controller: _inflationCtrl,
                                onChanged: (_) => _compute(),
                                helperText: 'Capital requirement inflation',
                                accentColor: businessEmerald,
                              ),
                              rightField: FuturisticPercentField(
                                label: 'Expected Return on Investment',
                                controller: _expectedReturnCtrl,
                                onChanged: (_) => _compute(),
                                helperText: 'Annual return on savings',
                                accentColor: businessEmerald,
                              ),
                            ),
                            FuturisticCurrencyField(
                              label: 'Existing Savings',
                              controller: _existingSavingsCtrl,
                              onChanged: (_) => _compute(),
                              helperText: 'Current savings',
                              accentColor: businessEmerald,
                            ),
                            FuturisticCurrencyField(
                              label: 'Monthly Contribution (Optional)',
                              controller: _monthlyContributionCtrl,
                              onChanged: (_) => _compute(),
                              helperText: 'Regular monthly savings',
                              accentColor: businessEmerald,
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
                    accentColor: businessEmerald,
                    icon: Icons.business,
                    fields: [
                      FuturisticTwoFieldRow(
                        leftField: FuturisticNumberField(
                          label: 'Current Age',
                          controller: _currentAgeCtrl,
                          suffix: 'years',
                          onChanged: (_) => _compute(),
                          accentColor: businessEmerald,
                        ),
                        rightField: FuturisticNumberField(
                          label: 'Planned Startup Age',
                          controller: _startupAgeCtrl,
                          suffix: 'years',
                          onChanged: (_) => _compute(),
                          accentColor: businessEmerald,
                        ),
                      ),
                      FuturisticCurrencyField(
                        label: 'Initial Capital Required',
                        controller: _initialCapitalCtrl,
                        onChanged: (_) => _compute(),
                        helperText: 'One-time setup capital',
                        accentColor: businessEmerald,
                      ),
                      FuturisticCurrencyField(
                        label: 'Working Capital Required',
                        controller: _workingCapitalCtrl,
                        onChanged: (_) => _compute(),
                        helperText: 'Operating capital',
                        accentColor: businessEmerald,
                      ),
                      FuturisticTwoFieldRow(
                        leftField: FuturisticPercentField(
                          label: 'Expected Inflation Rate',
                          controller: _inflationCtrl,
                          onChanged: (_) => _compute(),
                          helperText: 'Capital requirement inflation',
                          accentColor: businessEmerald,
                        ),
                        rightField: FuturisticPercentField(
                          label: 'Expected Return on Investment',
                          controller: _expectedReturnCtrl,
                          onChanged: (_) => _compute(),
                          helperText: 'Annual return on savings',
                          accentColor: businessEmerald,
                        ),
                      ),
                      FuturisticCurrencyField(
                        label: 'Existing Savings',
                        controller: _existingSavingsCtrl,
                        onChanged: (_) => _compute(),
                        helperText: 'Current savings',
                        accentColor: businessEmerald,
                      ),
                      FuturisticCurrencyField(
                        label: 'Monthly Contribution (Optional)',
                        controller: _monthlyContributionCtrl,
                        onChanged: (_) => _compute(),
                        helperText: 'Regular monthly savings',
                        accentColor: businessEmerald,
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
                  color: businessEmerald.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.analytics, color: businessEmerald, size: 20),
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
          accentColor: businessEmerald,
          icon: Icons.trending_up,
          isPrimary: true,
          stats: [
            FuturisticStat(
              label: 'Monthly SIP',
              value: IndianCurrencyUtils.formatCurrencyFull(_monthlySIP!),
              accentColor: businessEmerald,
            ),
            FuturisticStat(
              label: 'Initial Capital',
              value: IndianCurrencyUtils.formatCurrencyFull(_futureInitialCapital!),
              accentColor: businessEmerald,
            ),
          ],
        ),
        FuturisticResultCard(
          title: 'Total Capital Required',
          mainValue: IndianCurrencyUtils.formatCurrencyFull(_totalRequired!),
          subtitle: 'Total amount needed',
          accentColor: businessEmerald,
          icon: Icons.account_balance_wallet,
          stats: [
            FuturisticStat(
              label: 'Working Capital',
              value: IndianCurrencyUtils.formatCurrencyFull(_futureWorkingCapital!),
              accentColor: businessEmerald,
            ),
            FuturisticStat(
              label: 'Existing Savings Value',
              value: IndianCurrencyUtils.formatCurrencyFull(_existingSavingsValue!),
              accentColor: businessEmerald,
            ),
          ],
        ),
        if (_contributionValue != null && _contributionValue! > 0)
          FuturisticResultCard(
            title: 'Monthly Contribution Value',
            mainValue: IndianCurrencyUtils.formatCurrencyFull(_contributionValue!),
            subtitle: 'Future value of contributions',
            accentColor: Colors.teal.shade700,
            icon: Icons.savings,
            stats: [
              FuturisticStat(
                label: 'Monthly Contribution',
                value: IndianCurrencyUtils.formatCurrencyFull(double.tryParse(_monthlyContributionCtrl.text.replaceAll(',', '')) ?? 0),
                accentColor: Colors.teal.shade700,
              ),
            ],
          ),
      ],
    );
  }
}

