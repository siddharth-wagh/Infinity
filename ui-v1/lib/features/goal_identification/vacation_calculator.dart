import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../shared/indian_currency_utils.dart';
import '../../widgets/calculator_disclaimer.dart';
import 'shared/futuristic_calculator_widgets.dart';

const Color vacationCyan = Color(0xFF06B6D4);
const Color softWhite = Color(0xFFF8FAFC);

class VacationCalculatorScreen extends ConsumerStatefulWidget {
  final String? clientId;
  
  const VacationCalculatorScreen({super.key, this.clientId});

  @override
  ConsumerState<VacationCalculatorScreen> createState() => _VacationCalculatorScreenState();
}

class _VacationCalculatorScreenState extends ConsumerState<VacationCalculatorScreen> {
  // Input Controllers
  final TextEditingController _currentAgeCtrl = TextEditingController(text: '30');
  final TextEditingController _vacationAgeCtrl = TextEditingController(text: '32');
  final TextEditingController _currentCostCtrl = TextEditingController(text: '200000');
  final TextEditingController _numberOfTripsCtrl = TextEditingController(text: '1');
  final TextEditingController _inflationCtrl = TextEditingController(text: '6');
  final TextEditingController _expectedReturnCtrl = TextEditingController(text: '12');
  final TextEditingController _existingSavingsCtrl = TextEditingController(text: '0');
  
  // Results
  double? _futureCost;
  double? _totalRequired;
  double? _monthlySIP;
  double? _existingSavingsValue;
  double? _yearsToVacation;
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
    _vacationAgeCtrl.dispose();
    _currentCostCtrl.dispose();
    _numberOfTripsCtrl.dispose();
    _inflationCtrl.dispose();
    _expectedReturnCtrl.dispose();
    _existingSavingsCtrl.dispose();
    super.dispose();
  }

  void _compute() {
    try {
      final currentAge = double.tryParse(_currentAgeCtrl.text) ?? 30;
      final vacationAge = double.tryParse(_vacationAgeCtrl.text) ?? 32;
      final currentCost = double.tryParse(_currentCostCtrl.text.replaceAll(',', '')) ?? 200000;
      final numberOfTrips = double.tryParse(_numberOfTripsCtrl.text) ?? 1;
      final inflation = (double.tryParse(_inflationCtrl.text) ?? 6) / 100;
      final expectedReturn = (double.tryParse(_expectedReturnCtrl.text) ?? 12) / 100;
      final existingSavings = double.tryParse(_existingSavingsCtrl.text.replaceAll(',', '')) ?? 0;
      
      final yearsToVacation = vacationAge - currentAge;
      
      if (yearsToVacation <= 0) {
        setState(() {
          _futureCost = null;
          _totalRequired = null;
          _monthlySIP = null;
          _existingSavingsValue = null;
        });
        return;
      }
      
      // Future cost per trip with inflation
      final futureCost = currentCost * math.pow(1 + inflation, yearsToVacation);
      
      // Total required for all trips
      final totalRequired = futureCost * numberOfTrips;
      
      // Value of existing savings at vacation age
      final existingSavingsValue = existingSavings * math.pow(1 + expectedReturn, yearsToVacation);
      
      // Monthly SIP needed
      final shortfall = totalRequired - existingSavingsValue;
      final monthlyReturn = expectedReturn / 12;
      final monthsToVacation = yearsToVacation * 12;
      
      double monthlySIP = 0;
      double totalInvestment = 0;
      double totalReturns = 0;
      
      if (shortfall > 0) {
        if (monthlyReturn > 0 && monthsToVacation > 0) {
          monthlySIP = shortfall * monthlyReturn / (math.pow(1 + monthlyReturn, monthsToVacation) - 1);
        } else {
          monthlySIP = shortfall / monthsToVacation;
        }
        
        // Calculate total investment and returns
        totalInvestment = monthlySIP * monthsToVacation;
        totalReturns = totalRequired - totalInvestment - existingSavingsValue;
      }
      
      setState(() {
        _futureCost = futureCost;
        _totalRequired = totalRequired;
        _monthlySIP = monthlySIP;
        _existingSavingsValue = existingSavingsValue;
        _yearsToVacation = yearsToVacation;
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
          'Vacation/Travel Calculator',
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
                          accentColor: vacationCyan,
                          icon: Icons.flight,
                          fields: [
                            FuturisticTwoFieldRow(
                              leftField: FuturisticNumberField(
                                label: 'Current Age',
                                controller: _currentAgeCtrl,
                                suffix: 'years',
                                onChanged: (_) => _compute(),
                                accentColor: vacationCyan,
                              ),
                              rightField: FuturisticNumberField(
                                label: 'Planned Vacation Age',
                                controller: _vacationAgeCtrl,
                                suffix: 'years',
                                onChanged: (_) => _compute(),
                                accentColor: vacationCyan,
                              ),
                            ),
                            FuturisticCurrencyField(
                              label: 'Current Vacation Cost Estimate',
                              controller: _currentCostCtrl,
                              onChanged: (_) => _compute(),
                              helperText: 'Estimated cost per trip',
                              accentColor: vacationCyan,
                            ),
                            FuturisticNumberField(
                              label: 'Number of Trips',
                              controller: _numberOfTripsCtrl,
                              suffix: 'trips',
                              onChanged: (_) => _compute(),
                              helperText: 'How many trips do you plan?',
                              accentColor: vacationCyan,
                            ),
                            FuturisticTwoFieldRow(
                              leftField: FuturisticPercentField(
                                label: 'Expected Inflation Rate',
                                controller: _inflationCtrl,
                                onChanged: (_) => _compute(),
                                helperText: 'Travel cost inflation',
                                accentColor: vacationCyan,
                              ),
                              rightField: FuturisticPercentField(
                                label: 'Expected Return on Investment',
                                controller: _expectedReturnCtrl,
                                onChanged: (_) => _compute(),
                                helperText: 'Annual return on savings',
                                accentColor: vacationCyan,
                              ),
                            ),
                            FuturisticAccordion(
                              title: 'Existing Savings (Optional)',
                              icon: Icons.account_balance_wallet,
                              accentColor: vacationCyan,
                              child: FuturisticCurrencyField(
                                label: 'Existing Savings',
                                controller: _existingSavingsCtrl,
                                onChanged: (_) => _compute(),
                                accentColor: vacationCyan,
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
                    accentColor: vacationCyan,
                    icon: Icons.flight,
                    fields: [
                      FuturisticTwoFieldRow(
                        leftField: FuturisticNumberField(
                          label: 'Current Age',
                          controller: _currentAgeCtrl,
                          suffix: 'years',
                          onChanged: (_) => _compute(),
                          accentColor: vacationCyan,
                        ),
                        rightField: FuturisticNumberField(
                          label: 'Planned Vacation Age',
                          controller: _vacationAgeCtrl,
                          suffix: 'years',
                          onChanged: (_) => _compute(),
                          accentColor: vacationCyan,
                        ),
                      ),
                      FuturisticCurrencyField(
                        label: 'Current Vacation Cost Estimate',
                        controller: _currentCostCtrl,
                        onChanged: (_) => _compute(),
                        accentColor: vacationCyan,
                      ),
                      FuturisticNumberField(
                        label: 'Number of Trips',
                        controller: _numberOfTripsCtrl,
                        suffix: 'trips',
                        onChanged: (_) => _compute(),
                        accentColor: vacationCyan,
                      ),
                      FuturisticTwoFieldRow(
                        leftField: FuturisticPercentField(
                          label: 'Expected Inflation Rate',
                          controller: _inflationCtrl,
                          onChanged: (_) => _compute(),
                          accentColor: vacationCyan,
                        ),
                        rightField: FuturisticPercentField(
                          label: 'Expected Return on Investment',
                          controller: _expectedReturnCtrl,
                          onChanged: (_) => _compute(),
                          accentColor: vacationCyan,
                        ),
                      ),
                      FuturisticAccordion(
                        title: 'Existing Savings (Optional)',
                        icon: Icons.account_balance_wallet,
                        accentColor: vacationCyan,
                        child: FuturisticCurrencyField(
                          label: 'Existing Savings',
                          controller: _existingSavingsCtrl,
                          onChanged: (_) => _compute(),
                          accentColor: vacationCyan,
                        ),
                      ),
                    ],
                  ),
                  if (_totalRequired != null && _monthlySIP != null) ...[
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
    if (_totalRequired == null || _monthlySIP == null) {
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
                colors: [vacationCyan.withOpacity(0.1), vacationCyan.withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: vacationCyan.withOpacity(0.3), width: 1),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: vacationCyan.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.flight, color: vacationCyan, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vacation Planning Results',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_yearsToVacation!.toStringAsFixed(0)} years to achieve your goal',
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
                colors: [vacationCyan, vacationCyan.withOpacity(0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: vacationCyan.withOpacity(0.4),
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
                          Icon(Icons.account_balance_wallet, color: vacationCyan, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Total Required',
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
                        IndianCurrencyUtils.formatCurrencyFull(_totalRequired!),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Total vacation fund',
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
                          Icon(Icons.flight, color: vacationCyan, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Cost per Trip',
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
                        IndianCurrencyUtils.formatCurrencyFull(_futureCost!),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'At vacation age',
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
                    Icon(Icons.pie_chart, color: vacationCyan, size: 24),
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
                _buildBreakdownRow('Total Investment', _totalInvestment ?? 0, vacationCyan),
                const SizedBox(height: 12),
                _buildBreakdownRow('Existing Savings Value', _existingSavingsValue ?? 0, Colors.blue),
                if (_totalReturns != null && _totalReturns! > 0) ...[
                  const SizedBox(height: 12),
                  _buildBreakdownRow('Expected Returns', _totalReturns!, Colors.green),
                ],
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: vacationCyan.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: vacationCyan, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'You need to invest ${IndianCurrencyUtils.formatCurrencyFull(_monthlySIP!)} monthly for ${_yearsToVacation!.toStringAsFixed(0)} years to achieve your vacation goal.',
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

