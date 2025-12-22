import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import '../../../shared/uppercase_text_formatter.dart';

class SIPCalculatorWidget extends StatefulWidget {
  const SIPCalculatorWidget({super.key});

  @override
  State<SIPCalculatorWidget> createState() => _SIPCalculatorWidgetState();
}

class _SIPCalculatorWidgetState extends State<SIPCalculatorWidget> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _sipAmountController = TextEditingController();
  final _returnRateController = TextEditingController();
  final _yearsController = TextEditingController();
  final _topUpAmountController = TextEditingController();
  final _topUpFrequencyController = TextEditingController();
  
  double? _totalInvested;
  double? _futureValue;
  double? _estimatedReturns;
  bool _showResults = false;
  bool _enableTopUp = false;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _sipAmountController.dispose();
    _returnRateController.dispose();
    _yearsController.dispose();
    _topUpAmountController.dispose();
    _topUpFrequencyController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _calculate() {
    if (_formKey.currentState?.validate() ?? false) {
      final sipAmount = double.parse(_sipAmountController.text);
      final annualReturn = double.parse(_returnRateController.text);
      final years = double.parse(_yearsController.text);
      
      // Calculate monthly rate
      final monthlyRate = annualReturn / 12 / 100;
      final months = years * 12;
      
      double futureValue;
      double totalInvested;
      
      if (_enableTopUp && _topUpAmountController.text.isNotEmpty && _topUpFrequencyController.text.isNotEmpty) {
        // SIP with Top-Up calculation
        final topUpAmount = double.parse(_topUpAmountController.text);
        final topUpFrequency = int.parse(_topUpFrequencyController.text);
        
        // Calculate future value with top-up
        futureValue = _calculateSIPWithTopUp(
          sipAmount, 
          topUpAmount, 
          topUpFrequency, 
          monthlyRate, 
          months.toInt()
        );
        
        // Calculate total invested with top-ups
        totalInvested = _calculateTotalInvestedWithTopUp(
          sipAmount, 
          topUpAmount, 
          topUpFrequency, 
          months.toInt()
        );
      } else {
        // Standard SIP calculation
        if (monthlyRate == 0) {
          futureValue = sipAmount * months;
        } else {
          futureValue = sipAmount * 
            ((math.pow(1 + monthlyRate, months) - 1) / monthlyRate) * 
            (1 + monthlyRate);
        }
        totalInvested = sipAmount * months;
      }
      
      final estimatedReturns = futureValue - totalInvested;
      
      setState(() {
        _totalInvested = totalInvested;
        _futureValue = futureValue;
        _estimatedReturns = estimatedReturns;
        _showResults = true;
      });
      
      _animationController.forward(from: 0);
    }
  }
  
  // Calculate SIP with periodic top-ups
  double _calculateSIPWithTopUp(
    double initialSip, 
    double topUpAmount, 
    int topUpFrequency, 
    double monthlyRate, 
    int months
  ) {
    double futureValue = 0;
    
    // Calculate number of top-up intervals
    final numTopUps = (months / topUpFrequency).floor();
    
    // For each top-up interval
    for (int i = 0; i <= numTopUps; i++) {
      final topUpCount = i;
      final currentSipAmount = initialSip + (topUpCount * topUpAmount);
      
      // Remaining months for this SIP amount
      int remainingMonths;
      if (i == numTopUps) {
        // Last interval: all remaining months
        remainingMonths = months - (topUpCount * topUpFrequency);
      } else {
        // Standard interval: full frequency period
        remainingMonths = topUpFrequency;
      }
      
      // Calculate future value for this period
      if (monthlyRate == 0) {
        futureValue += currentSipAmount * remainingMonths;
      } else {
        // Compound the future value from previous periods
        final periodFV = currentSipAmount * 
          ((math.pow(1 + monthlyRate, remainingMonths) - 1) / monthlyRate) * 
          (1 + monthlyRate);
        
        // Compound this period's value with previous periods
        if (i > 0) {
          futureValue = futureValue * math.pow(1 + monthlyRate, remainingMonths) + periodFV;
        } else {
          futureValue = periodFV;
        }
      }
    }
    
    return futureValue;
  }
  
  // Calculate total invested amount with top-ups
  double _calculateTotalInvestedWithTopUp(
    double initialSip, 
    double topUpAmount, 
    int topUpFrequency, 
    int months
  ) {
    final numTopUps = (months / topUpFrequency).floor();
    double totalInvested = 0;
    
    for (int i = 0; i <= numTopUps; i++) {
      final topUpCount = i;
      final currentSipAmount = initialSip + (topUpCount * topUpAmount);
      
      int remainingMonths;
      if (i == numTopUps) {
        remainingMonths = months - (topUpCount * topUpFrequency);
      } else {
        remainingMonths = topUpFrequency;
      }
      
      totalInvested += currentSipAmount * remainingMonths;
    }
    
    return totalInvested;
  }

  void _reset() {
    setState(() {
      _sipAmountController.clear();
      _returnRateController.clear();
      _yearsController.clear();
      _topUpAmountController.clear();
      _topUpFrequencyController.clear();
      _showResults = false;
      _enableTopUp = false;
      _totalInvested = null;
      _futureValue = null;
      _estimatedReturns = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Calculator Icon & Title
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E88E5).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.trending_up,
                    color: Color(0xFF1E88E5),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SIP Calculator',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E3A8A),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Calculate your wealth accumulation',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Input Fields
            _buildInputField(
              controller: _sipAmountController,
              label: 'Monthly Investment (₹)',
              hint: 'Enter amount',
              icon: Icons.currency_rupee,
              tooltip: 'The amount you invest every month',
            ),
            
            const SizedBox(height: 20),
            
            _buildInputField(
              controller: _returnRateController,
              label: 'Expected Annual Return (%)',
              hint: 'Enter percentage',
              icon: Icons.percent,
              tooltip: 'Expected yearly return on investment',
            ),
            
            const SizedBox(height: 20),
            
            _buildInputField(
              controller: _yearsController,
              label: 'Investment Duration (Years)',
              hint: 'Enter years',
              icon: Icons.calendar_today,
              tooltip: 'How long you plan to invest',
            ),
            
            const SizedBox(height: 24),
            
            // Top-Up Toggle
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.trending_up,
                    color: _enableTopUp ? const Color(0xFF1E88E5) : const Color(0xFF64748B),
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Enable Top-Up',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: _enableTopUp ? const Color(0xFF1E3A8A) : const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Increase SIP amount periodically',
                          style: TextStyle(
                            fontSize: 12,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _enableTopUp,
                    onChanged: (value) {
                      setState(() {
                        _enableTopUp = value;
                        if (!value) {
                          _topUpAmountController.clear();
                          _topUpFrequencyController.clear();
                        }
                      });
                    },
                    activeColor: const Color(0xFF1E88E5),
                  ),
                ],
              ),
            ),
            
            // Top-Up Fields (shown when enabled)
            if (_enableTopUp) ...[
              const SizedBox(height: 20),
              
              _buildInputField(
                controller: _topUpAmountController,
                label: 'Top-Up Amount (₹)',
                hint: 'e.g., 500',
                icon: Icons.add_circle_outline,
                tooltip: 'Amount by which SIP increases at each interval',
                isRequired: false,
              ),
              
              const SizedBox(height: 20),
              
              _buildInputField(
                controller: _topUpFrequencyController,
                label: 'Top-Up Frequency (Months)',
                hint: 'e.g., 12',
                icon: Icons.update,
                tooltip: 'How often to increase SIP (e.g., 12 for annually)',
                isRequired: false,
              ),
            ],
            
            const SizedBox(height: 32),
            
            // Calculate Button
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _calculate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E88E5),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: const Text(
                      'Calculate',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: _reset,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: const BorderSide(color: Color(0xFF1E88E5)),
                  ),
                  child: const Text(
                    'Reset',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E88E5),
                    ),
                  ),
                ),
              ],
            ),
            
            // Results Section
            if (_showResults) ...[
              const SizedBox(height: 32),
              FadeTransition(
                opacity: _fadeAnimation,
                child: _buildResultsSection(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String tooltip,
    bool isRequired = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E3A8A),
              ),
            ),
            const SizedBox(width: 6),
            Tooltip(
              message: tooltip,
              child: const Icon(
                Icons.info_outline,
                size: 16,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
          ],
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: const Color(0xFF1E88E5)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF1E88E5), width: 2),
            ),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
          ),
          validator: (value) {
            if (isRequired && (value == null || value.isEmpty)) {
              return 'This field is required';
            }
            if (value != null && value.isNotEmpty) {
              if (double.tryParse(value) == null) {
                return 'Please enter a valid number';
              }
              if (double.parse(value) <= 0) {
                return 'Please enter a positive number';
              }
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildResultsSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1E88E5),
            Color(0xFF1565C0),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E88E5).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Investment Summary',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          
          _buildResultItem(
            label: 'Total Investment',
            value: _totalInvested!,
            icon: Icons.savings_outlined,
          ),
          
          const SizedBox(height: 16),
          
          _buildResultItem(
            label: 'Estimated Returns',
            value: _estimatedReturns!,
            icon: Icons.show_chart,
          ),
          
          const SizedBox(height: 16),
          
          _buildResultItem(
            label: 'Future Value',
            value: _futureValue!,
            icon: Icons.account_balance_wallet,
            isHighlight: true,
          ),
          
          const SizedBox(height: 24),
          
          // Pie Chart
          _buildPieChart(),
        ],
      ),
    );
  }

  Widget _buildResultItem({
    required String label,
    required double value,
    required IconData icon,
    bool isHighlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isHighlight 
            ? Colors.white.withOpacity(0.2)
            : Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: isHighlight 
            ? Border.all(color: Colors.white.withOpacity(0.3), width: 2)
            : null,
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: isHighlight ? 14 : 13,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '₹ ${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}',
                  style: TextStyle(
                    fontSize: isHighlight ? 22 : 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChart() {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(
                    color: Colors.white,
                    value: _totalInvested,
                    title: '${((_totalInvested! / _futureValue!) * 100).toStringAsFixed(0)}%',
                    radius: 50,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E88E5),
                    ),
                  ),
                  PieChartSectionData(
                    color: const Color(0xFFD4AF37),
                    value: _estimatedReturns,
                    title: '${((_estimatedReturns! / _futureValue!) * 100).toStringAsFixed(0)}%',
                    radius: 50,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            flex: 2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLegendItem('Investment', Colors.white),
                const SizedBox(height: 12),
                _buildLegendItem('Returns', const Color(0xFFD4AF37)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}






