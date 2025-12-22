import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../shared/indian_currency_utils.dart';
import '../../widgets/calculator_disclaimer.dart';
import 'shared/futuristic_calculator_widgets.dart';

const Color vehicleOrange = Color(0xFFF97316);
const Color softWhite = Color(0xFFF8FAFC);

class VehiclePurchaseCalculatorScreen extends ConsumerStatefulWidget {
  final String? clientId;
  
  const VehiclePurchaseCalculatorScreen({super.key, this.clientId});

  @override
  ConsumerState<VehiclePurchaseCalculatorScreen> createState() => _VehiclePurchaseCalculatorScreenState();
}

class _VehiclePurchaseCalculatorScreenState extends ConsumerState<VehiclePurchaseCalculatorScreen> {
  // Input Controllers
  final TextEditingController _currentAgeCtrl = TextEditingController(text: '28');
  final TextEditingController _purchaseAgeCtrl = TextEditingController(text: '30');
  final TextEditingController _vehiclePriceCtrl = TextEditingController(text: '800000');
  final TextEditingController _downPaymentPercentCtrl = TextEditingController(text: '20');
  final TextEditingController _vehicleDepreciationCtrl = TextEditingController(text: '15');
  final TextEditingController _expectedReturnCtrl = TextEditingController(text: '12');
  final TextEditingController _loanInterestCtrl = TextEditingController(text: '9');
  final TextEditingController _loanTenureCtrl = TextEditingController(text: '5');
  final TextEditingController _existingSavingsCtrl = TextEditingController(text: '0');
  
  // Results
  double? _downPaymentAmount;
  double? _loanAmount;
  double? _futureVehiclePrice;
  double? _monthlyEMI;
  double? _monthlySIP;
  double? _totalInterest;
  double? _totalPayment;
  double? _yearsToPurchase;
  double? _totalSIPInvestment;
  double? _sipReturns;
  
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
    _purchaseAgeCtrl.dispose();
    _vehiclePriceCtrl.dispose();
    _downPaymentPercentCtrl.dispose();
    _vehicleDepreciationCtrl.dispose();
    _expectedReturnCtrl.dispose();
    _loanInterestCtrl.dispose();
    _loanTenureCtrl.dispose();
    _existingSavingsCtrl.dispose();
    super.dispose();
  }

  void _compute() {
    try {
      final currentAge = double.tryParse(_currentAgeCtrl.text) ?? 28;
      final purchaseAge = double.tryParse(_purchaseAgeCtrl.text) ?? 30;
      final vehiclePrice = double.tryParse(_vehiclePriceCtrl.text.replaceAll(',', '')) ?? 800000;
      final downPaymentPercent = (double.tryParse(_downPaymentPercentCtrl.text) ?? 20) / 100;
      final vehicleDepreciation = (double.tryParse(_vehicleDepreciationCtrl.text) ?? 15) / 100;
      final expectedReturn = (double.tryParse(_expectedReturnCtrl.text) ?? 12) / 100;
      final loanInterest = (double.tryParse(_loanInterestCtrl.text) ?? 9) / 100;
      final loanTenure = double.tryParse(_loanTenureCtrl.text) ?? 5;
      final existingSavings = double.tryParse(_existingSavingsCtrl.text.replaceAll(',', '')) ?? 0;
      
      final yearsToPurchase = purchaseAge - currentAge;
      
      if (yearsToPurchase <= 0) {
        setState(() {
          _downPaymentAmount = null;
          _loanAmount = null;
          _futureVehiclePrice = null;
          _monthlyEMI = null;
          _monthlySIP = null;
          _totalInterest = null;
          _totalPayment = null;
        });
        return;
      }
      
      // Future vehicle price (considering depreciation/new model pricing)
      // Assuming slight price increase despite depreciation
      final inflationFactor = 1.03; // 3% annual increase
      final futureVehiclePrice = vehiclePrice * math.pow(inflationFactor, yearsToPurchase);
      
      // Down payment amount
      final downPaymentAmount = futureVehiclePrice * downPaymentPercent;
      
      // Loan amount
      final loanAmount = futureVehiclePrice - downPaymentAmount;
      
      // Monthly EMI calculation
      final monthlyInterest = loanInterest / 12;
      final numMonths = loanTenure * 12;
      double monthlyEMI = 0;
      if (monthlyInterest > 0 && numMonths > 0) {
        monthlyEMI = loanAmount * monthlyInterest * math.pow(1 + monthlyInterest, numMonths) / 
                     (math.pow(1 + monthlyInterest, numMonths) - 1);
      } else {
        monthlyEMI = loanAmount / numMonths;
      }
      
      // Total payment
      final totalPayment = monthlyEMI * numMonths;
      final totalInterest = totalPayment - loanAmount;
      
      // Monthly SIP needed for down payment
      final shortfall = downPaymentAmount - existingSavings;
      final monthlyReturn = expectedReturn / 12;
      final monthsToPurchase = yearsToPurchase * 12;
      
      double monthlySIP = 0;
      double totalSIPInvestment = 0;
      double sipReturns = 0;
      
      if (shortfall > 0) {
        if (monthlyReturn > 0 && monthsToPurchase > 0) {
          monthlySIP = shortfall * monthlyReturn / (math.pow(1 + monthlyReturn, monthsToPurchase) - 1);
        } else {
          monthlySIP = shortfall / monthsToPurchase;
        }
        
        // Calculate total SIP investment and returns
        totalSIPInvestment = monthlySIP * monthsToPurchase;
        sipReturns = downPaymentAmount - totalSIPInvestment - existingSavings;
      }
      
      setState(() {
        _futureVehiclePrice = futureVehiclePrice;
        _downPaymentAmount = downPaymentAmount;
        _loanAmount = loanAmount;
        _monthlyEMI = monthlyEMI;
        _monthlySIP = monthlySIP;
        _totalInterest = totalInterest;
        _totalPayment = totalPayment;
        _yearsToPurchase = yearsToPurchase;
        _totalSIPInvestment = totalSIPInvestment;
        _sipReturns = sipReturns;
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
          'Vehicle Purchase Calculator',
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
                          accentColor: vehicleOrange,
                          icon: Icons.directions_car,
                          fields: [
                            FuturisticTwoFieldRow(
                              leftField: FuturisticNumberField(
                                label: 'Current Age',
                                controller: _currentAgeCtrl,
                                suffix: 'years',
                                onChanged: (_) => _compute(),
                                accentColor: vehicleOrange,
                              ),
                              rightField: FuturisticNumberField(
                                label: 'Planned Purchase Age',
                                controller: _purchaseAgeCtrl,
                                suffix: 'years',
                                onChanged: (_) => _compute(),
                                accentColor: vehicleOrange,
                              ),
                            ),
                            FuturisticCurrencyField(
                              label: 'Current Vehicle Price',
                              controller: _vehiclePriceCtrl,
                              onChanged: (_) => _compute(),
                              helperText: 'Current showroom price',
                              accentColor: vehicleOrange,
                            ),
                            FuturisticTwoFieldRow(
                              leftField: FuturisticPercentField(
                                label: 'Down Payment %',
                                controller: _downPaymentPercentCtrl,
                                onChanged: (_) => _compute(),
                                min: 10,
                                max: 50,
                                accentColor: vehicleOrange,
                              ),
                              rightField: FuturisticPercentField(
                                label: 'Expected Return on Investment',
                                controller: _expectedReturnCtrl,
                                onChanged: (_) => _compute(),
                                helperText: 'For down payment savings',
                                accentColor: vehicleOrange,
                              ),
                            ),
                            FuturisticTwoFieldRow(
                              leftField: FuturisticPercentField(
                                label: 'Vehicle Loan Interest Rate',
                                controller: _loanInterestCtrl,
                                onChanged: (_) => _compute(),
                                helperText: 'Auto loan rate',
                                accentColor: vehicleOrange,
                              ),
                              rightField: FuturisticNumberField(
                                label: 'Loan Tenure',
                                controller: _loanTenureCtrl,
                                suffix: 'years',
                                onChanged: (_) => _compute(),
                                accentColor: vehicleOrange,
                              ),
                            ),
                            FuturisticAccordion(
                              title: 'Existing Savings (Optional)',
                              icon: Icons.account_balance_wallet,
                              accentColor: vehicleOrange,
                              child: FuturisticCurrencyField(
                                label: 'Existing Savings',
                                controller: _existingSavingsCtrl,
                                onChanged: (_) => _compute(),
                                accentColor: vehicleOrange,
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
                    accentColor: vehicleOrange,
                    icon: Icons.directions_car,
                    fields: [
                      FuturisticTwoFieldRow(
                        leftField: FuturisticNumberField(
                          label: 'Current Age',
                          controller: _currentAgeCtrl,
                          suffix: 'years',
                          onChanged: (_) => _compute(),
                          accentColor: vehicleOrange,
                        ),
                        rightField: FuturisticNumberField(
                          label: 'Planned Purchase Age',
                          controller: _purchaseAgeCtrl,
                          suffix: 'years',
                          onChanged: (_) => _compute(),
                          accentColor: vehicleOrange,
                        ),
                      ),
                      FuturisticCurrencyField(
                        label: 'Current Vehicle Price',
                        controller: _vehiclePriceCtrl,
                        onChanged: (_) => _compute(),
                        helperText: 'Current showroom price',
                        accentColor: vehicleOrange,
                      ),
                      FuturisticTwoFieldRow(
                        leftField: FuturisticPercentField(
                          label: 'Down Payment %',
                          controller: _downPaymentPercentCtrl,
                          onChanged: (_) => _compute(),
                          min: 10,
                          max: 50,
                          accentColor: vehicleOrange,
                        ),
                        rightField: FuturisticPercentField(
                          label: 'Expected Return on Investment',
                          controller: _expectedReturnCtrl,
                          onChanged: (_) => _compute(),
                          helperText: 'For down payment savings',
                          accentColor: vehicleOrange,
                        ),
                      ),
                      FuturisticTwoFieldRow(
                        leftField: FuturisticPercentField(
                          label: 'Vehicle Loan Interest Rate',
                          controller: _loanInterestCtrl,
                          onChanged: (_) => _compute(),
                          helperText: 'Auto loan rate',
                          accentColor: vehicleOrange,
                        ),
                        rightField: FuturisticNumberField(
                          label: 'Loan Tenure',
                          controller: _loanTenureCtrl,
                          suffix: 'years',
                          onChanged: (_) => _compute(),
                          accentColor: vehicleOrange,
                        ),
                      ),
                      FuturisticAccordion(
                        title: 'Existing Savings (Optional)',
                        icon: Icons.account_balance_wallet,
                        accentColor: vehicleOrange,
                        child: FuturisticCurrencyField(
                          label: 'Existing Savings',
                          controller: _existingSavingsCtrl,
                          onChanged: (_) => _compute(),
                          accentColor: vehicleOrange,
                        ),
                      ),
                    ],
                  ),
                  if (_downPaymentAmount != null && _monthlySIP != null) ...[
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
    if (_downPaymentAmount == null || _monthlySIP == null) {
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
                colors: [vehicleOrange.withOpacity(0.1), vehicleOrange.withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: vehicleOrange.withOpacity(0.3), width: 1),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: vehicleOrange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.directions_car, color: vehicleOrange, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vehicle Purchase Planning Results',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_yearsToPurchase!.toStringAsFixed(0)} years to achieve your goal',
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
                colors: [vehicleOrange, vehicleOrange.withOpacity(0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: vehicleOrange.withOpacity(0.4),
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
                            'Monthly SIP for Down Payment',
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
          
          // Secondary Cards Row - Down Payment & Future Price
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
                          Icon(Icons.account_balance_wallet, color: vehicleOrange, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Down Payment',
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
                        IndianCurrencyUtils.formatCurrencyFull(_downPaymentAmount!),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Required at purchase',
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
                          Icon(Icons.directions_car, color: vehicleOrange, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Future Vehicle Price',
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
                        IndianCurrencyUtils.formatCurrencyFull(_futureVehiclePrice!),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'At purchase age',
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
          
          // Loan Details Card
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
                    Icon(Icons.credit_card, color: Colors.deepOrange.shade700, size: 24),
                    const SizedBox(width: 12),
                    Text(
                      'Loan Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildBreakdownRow('Loan Amount', _loanAmount!, vehicleOrange),
                const SizedBox(height: 12),
                _buildBreakdownRow('Monthly EMI', _monthlyEMI!, Colors.deepOrange.shade700),
                const SizedBox(height: 12),
                _buildBreakdownRow('Total Interest', _totalInterest!, Colors.red),
                const SizedBox(height: 12),
                _buildBreakdownRow('Total Payment', _totalPayment!, Colors.grey.shade800),
              ],
            ),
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
                    Icon(Icons.pie_chart, color: vehicleOrange, size: 24),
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
                _buildBreakdownRow('Total SIP Investment', _totalSIPInvestment ?? 0, vehicleOrange),
                if (_sipReturns != null && _sipReturns! > 0) ...[
                  const SizedBox(height: 12),
                  _buildBreakdownRow('Expected Returns', _sipReturns!, Colors.green),
                ],
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: vehicleOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: vehicleOrange, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'You need to invest ${IndianCurrencyUtils.formatCurrencyFull(_monthlySIP!)} monthly for ${_yearsToPurchase!.toStringAsFixed(0)} years to accumulate the down payment.',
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

