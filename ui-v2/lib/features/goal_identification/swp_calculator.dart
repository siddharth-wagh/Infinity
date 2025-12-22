import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../shared/uppercase_text_formatter.dart';
import '../../services/print_service.dart';
import '../../widgets/indian_currency_field.dart';
import '../../widgets/calculator_disclaimer.dart';

// Premium color palette matching retirement calculator
const Color primaryGold = Color(0xFFD4AF37);
const Color deepBlue = Color(0xFF1E3A8A);
const Color softWhite = Color(0xFFF8FAFC);
const Color subtleGrey = Color(0xFF64748B);
const Color successGreen = Color(0xFF10B981);
const Color warningOrange = Color(0xFFF59E0B);
const Color errorRed = Color(0xFFEF4444);
const Color swpBlue = Color(0xFF3B82F6); // Blue accent for SWP

class SWPCalculatorScreen extends StatefulWidget {
  final String? clientId;
  
  const SWPCalculatorScreen({super.key, this.clientId});

  @override
  State<SWPCalculatorScreen> createState() => _SWPCalculatorScreenState();
}

class _SWPCalculatorScreenState extends State<SWPCalculatorScreen> {
  final TextEditingController _initialInvestmentCtrl = TextEditingController(text: '1000000');
  final TextEditingController _monthlyWithdrawalCtrl = TextEditingController(text: '10000');
  final TextEditingController _returnRateCtrl = TextEditingController(text: '12');
  final TextEditingController _yearsCtrl = TextEditingController(text: '10');
  final TextEditingController _incrementRateCtrl = TextEditingController(text: '5');
  
  bool _isAdvancedExpanded = false;

  @override
  void dispose() {
    _initialInvestmentCtrl.dispose();
    _monthlyWithdrawalCtrl.dispose();
    _returnRateCtrl.dispose();
    _yearsCtrl.dispose();
    _incrementRateCtrl.dispose();
    super.dispose();
  }

  double _double(TextEditingController ctrl, {double fallback = 0}) {
    return double.tryParse(ctrl.text) ?? fallback;
  }

  int _int(TextEditingController ctrl, {int fallback = 0}) {
    return int.tryParse(ctrl.text) ?? fallback;
  }

  String _currency(double val) {
    if (val >= 10000000) {
      return '₹${(val / 10000000).toStringAsFixed(2)} Cr';
    } else if (val >= 100000) {
      return '₹${(val / 100000).toStringAsFixed(2)} L';
    } else {
      return '₹${val.toStringAsFixed(0)}';
    }
  }

  String _formatIndianCurrency(double value) {
    final String numStr = value.toStringAsFixed(0);
    String reversed = numStr.split('').reversed.join('');
    List<String> parts = [];
    
    if (reversed.length <= 3) {
      return '₹$numStr';
    }
    
    parts.add(reversed.substring(0, 3));
    
    for (int i = 3; i < reversed.length; i += 2) {
      int end = (i + 2 <= reversed.length) ? i + 2 : reversed.length;
      parts.add(reversed.substring(i, end));
    }
    
    String result = parts.join(',');
    return '₹${result.split('').reversed.join('')}';
  }

  Future<void> _printResults() async {
    try {
      final res = _compute();
      
      final inputs = {
        'Initial Investment': _formatIndianCurrency(_double(_initialInvestmentCtrl)),
        'Monthly Withdrawal': _formatIndianCurrency(_double(_monthlyWithdrawalCtrl)),
        'Expected Return Rate': '${_double(_returnRateCtrl)}% p.a.',
        'Investment Period': '${_int(_yearsCtrl)} years',
        'Withdrawal Increment Rate': '${_double(_incrementRateCtrl)}% p.a.',
      };

      final results = {
        'Total Withdrawals': _formatIndianCurrency(res.totalWithdrawn),
        'Total Interest Earned': _formatIndianCurrency(res.totalInterest),
        'Final Corpus': _formatIndianCurrency(res.finalBalance),
        'Investment Duration': '${_int(_yearsCtrl)} years',
      };

      // Create monthly breakdown data (simplified)
      final monthlyData = <Map<String, dynamic>>[];
      for (int i = 0; i < 12; i++) { // Show first 12 months
        monthlyData.add({
          'Month': '${i + 1}',
          'Withdrawal': _formatIndianCurrency(_double(_monthlyWithdrawalCtrl)),
          'Balance': _formatIndianCurrency(_double(_initialInvestmentCtrl) - (i * _double(_monthlyWithdrawalCtrl))),
        });
      }

      await PrintService.printCalculatorResults(
        title: 'SWP Calculator',
        clientName: 'General Client',
        inputs: inputs,
        results: results,
        additionalData: monthlyData,
        description: 'Systematic Withdrawal Plan analysis showing monthly withdrawals, interest earned, and final corpus balance.',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('SWP calculation results printed successfully!'),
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

  SWPResult _compute() {
    double initialInvestment = _double(_initialInvestmentCtrl);
    double monthlyWithdrawal = _double(_monthlyWithdrawalCtrl);
    final annualReturn = _double(_returnRateCtrl);
    final years = _int(_yearsCtrl);
    final incrementRate = _double(_incrementRateCtrl) / 100;
    
    final monthlyRate = annualReturn / 12 / 100;
    final totalMonths = years * 12;
    
    double balance = initialInvestment;
    double totalWithdrawn = 0;
    final List<MonthlyData> monthlyData = [];
    
    for (int month = 1; month <= totalMonths; month++) {
      // Yearly increment
      if (month > 1 && (month - 1) % 12 == 0) {
        monthlyWithdrawal = monthlyWithdrawal * (1 + incrementRate);
      }
      
      // Withdraw first
      balance = balance - monthlyWithdrawal;
      totalWithdrawn += monthlyWithdrawal;
      
      // Then add interest
      if (balance > 0) {
        balance = balance * (1 + monthlyRate);
      } else {
        balance = 0;
      }
      
      // Store data for charting (every 6 months)
      if (month % 6 == 0 || month == totalMonths) {
        monthlyData.add(MonthlyData(
          month: month,
          withdrawal: monthlyWithdrawal,
          balance: balance > 0 ? balance : 0,
        ));
      }
    }
    
    final totalInterest = (balance + totalWithdrawn) - initialInvestment;
    
    return SWPResult(
      totalWithdrawn: totalWithdrawn,
      finalBalance: balance > 0 ? balance : 0,
      totalInterest: totalInterest,
      monthlyData: monthlyData,
    );
  }

  @override
  Widget build(BuildContext context) {
    final res = _compute();
    
    return Scaffold(
      backgroundColor: softWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: deepBlue),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Back',
        ),
        title: const Text(
          'Systematic Withdrawal Plan',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: deepBlue,
          ),
        ),
        centerTitle: false,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 1100;
          
          if (!isWide) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildHeaderCard(),
                  const SizedBox(height: 24),
                  const CalculatorDisclaimer(),
                  const SizedBox(height: 24),
                  _buildResultsSection(res),
                  const SizedBox(height: 24),
                  _buildInputSection(),
                  const SizedBox(height: 24),
                  _buildDetailsSection(res),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildHeaderCard(),
                const SizedBox(height: 24),
                const CalculatorDisclaimer(),
                const SizedBox(height: 24),
                _buildResultsSection(res),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left: Inputs
                    Expanded(
                      flex: 3,
                      child: _buildInputSection(),
                    ),
                    const SizedBox(width: 20),
                    // Right: Details
                    Expanded(
                      flex: 2,
                      child: _buildDetailsSection(res),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [deepBlue, deepBlue.withOpacity(0.9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: deepBlue.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SWP Calculator',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Plan your retirement withdrawals systematically',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _printResults(),
            icon: const Icon(Icons.print, color: Colors.white, size: 24),
            tooltip: 'Print Results',
          ),
        ],
      ),
    );
  }

  Widget _buildResultsSection(SWPResult res) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF6366F1), // Indigo
            const Color(0xFF8B5CF6), // Purple
            const Color(0xFFEC4899), // Pink
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildCompactSummaryItem(
              'Total Withdrawals',
              _formatIndianCurrency(res.totalWithdrawn),
              Icons.attach_money,
              const Color(0xFF10B981), // Emerald
            ),
          ),
          Container(
            width: 1,
            height: 25,
            color: Colors.white.withOpacity(0.3),
            margin: const EdgeInsets.symmetric(horizontal: 12),
          ),
          Expanded(
            child: _buildCompactSummaryItem(
              'Total Interest Earned',
              _formatIndianCurrency(res.totalInterest),
              Icons.trending_up,
              const Color(0xFFF59E0B), // Amber
            ),
          ),
          Container(
            width: 1,
            height: 25,
            color: Colors.white.withOpacity(0.3),
            margin: const EdgeInsets.symmetric(horizontal: 12),
          ),
          Expanded(
            child: _buildCompactSummaryItem(
              'Final Corpus',
              _formatIndianCurrency(res.finalBalance),
              Icons.account_balance,
              const Color(0xFFEF4444), // Red
              isHighlight: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactSummaryItem(String label, String value, IconData icon, Color iconColor, {bool isHighlight = false}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, color: iconColor, size: 16),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white.withOpacity(0.8),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: isHighlight ? 14 : 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryMetric(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: primaryGold, size: 16),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: subtleGrey,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: deepBlue,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  void _showCompleteMonthlyBreakdown(SWPResult res) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.height * 0.8,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryGold.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.table_chart, color: primaryGold, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Complete Monthly Breakdown',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: deepBlue,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: subtleGrey),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: subtleGrey.withOpacity(0.2)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Table(
                        border: TableBorder.symmetric(
                          inside: BorderSide(color: subtleGrey.withOpacity(0.2)),
                        ),
                        children: [
                          TableRow(
                            decoration: BoxDecoration(
                              color: primaryGold.withOpacity(0.1),
                            ),
                            children: const [
                              Padding(
                                padding: EdgeInsets.all(12),
                                child: Text('Month', style: TextStyle(fontWeight: FontWeight.bold, color: deepBlue)),
                              ),
                              Padding(
                                padding: EdgeInsets.all(12),
                                child: Text('Withdrawal', style: TextStyle(fontWeight: FontWeight.bold, color: deepBlue)),
                              ),
                              Padding(
                                padding: EdgeInsets.all(12),
                                child: Text('Balance', style: TextStyle(fontWeight: FontWeight.bold, color: deepBlue)),
                              ),
                            ],
                          ),
                          ...res.monthlyData.map((data) {
                            return TableRow(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Text('Month ${data.month}', style: const TextStyle(color: deepBlue)),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Text(_currency(data.withdrawal), style: const TextStyle(color: deepBlue)),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Text(_currency(data.balance), style: TextStyle(color: successGreen, fontWeight: FontWeight.w600)),
                                ),
                              ],
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryGold.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.edit_note, color: primaryGold, size: 18),
              ),
              const SizedBox(width: 12),
              const Text(
                'Input Details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: deepBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Basic Inputs
          _buildInputField('Initial Investment (₹)', _initialInvestmentCtrl, 'Enter starting corpus', isCurrency: true),
          const SizedBox(height: 16),
          _buildInputField('Monthly Withdrawal (₹)', _monthlyWithdrawalCtrl, 'Amount to withdraw monthly', isCurrency: true),
          const SizedBox(height: 16),
          _buildInputField('Expected Annual Return (%)', _returnRateCtrl, 'Return on remaining balance'),
          const SizedBox(height: 16),
          _buildInputField('Withdrawal Duration (Years)', _yearsCtrl, 'How long to withdraw'),
          
          const SizedBox(height: 24),
          
          // Advanced Section
          _buildExpandableSection(
            'Advanced Options',
            _isAdvancedExpanded,
            () => setState(() => _isAdvancedExpanded = !_isAdvancedExpanded),
            [
              _buildInputField('Annual Withdrawal Increase (%)', _incrementRateCtrl, 'Yearly increment rate'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, String hint, {bool isCurrency = false}) {
    if (isCurrency) {
      return IndianCurrencyField(
        controller: controller,
        label: label,
        hint: hint,
        icon: Icons.account_balance_wallet,
        onChanged: (_) => setState(() {}),
      );
    }
    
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
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
          ],
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: subtleGrey.withOpacity(0.6), fontSize: 14),
            filled: true,
            fillColor: softWhite,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: subtleGrey.withOpacity(0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryGold, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          style: const TextStyle(fontSize: 15, color: deepBlue, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildExpandableSection(String title, bool isExpanded, VoidCallback onTap, List<Widget> children) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: softWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: subtleGrey.withOpacity(0.2)),
            ),
            child: Row(
              children: [
              Icon(
                isExpanded ? Icons.expand_less : Icons.expand_more,
                color: primaryGold,
              ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (isExpanded) ...[
          const SizedBox(height: 16),
          ...children,
        ],
      ],
    );
  }

  Widget _buildDetailsSection(SWPResult res) {
    return Column(
      children: [
        _buildBalanceChart(res),
        const SizedBox(height: 20),
        _buildMonthlyBreakdown(res),
      ],
    );
  }

  Widget _buildBalanceChart(SWPResult res) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: swpBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.show_chart, color: swpBlue, size: 18),
              ),
              const SizedBox(width: 12),
              const Text(
                'Balance Over Time',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: deepBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 220,
            child: res.monthlyData.isEmpty
                ? const Center(child: Text('No data to display'))
                : BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: res.monthlyData.map((e) => e.balance).reduce((a, b) => a > b ? a : b) * 1.2,
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return BarTooltipItem(
                              'Month ${res.monthlyData[groupIndex].month}\n${_currency(rod.toY)}',
                              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() >= res.monthlyData.length) return const Text('');
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  'M${res.monthlyData[value.toInt()].month}',
                                  style: const TextStyle(fontSize: 11, color: subtleGrey),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: res.monthlyData.isEmpty 
                            ? 1000 
                            : (res.monthlyData.map((e) => e.balance).reduce((a, b) => a > b ? a : b) / 4).clamp(1000, double.infinity),
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: subtleGrey.withOpacity(0.1),
                            strokeWidth: 1,
                          );
                        },
                      ),
                      barGroups: res.monthlyData.asMap().entries.map((entry) {
                        return BarChartGroupData(
                          x: entry.key,
                          barRods: [
                            BarChartRodData(
                              toY: entry.value.balance,
                              gradient: LinearGradient(
                                colors: [swpBlue, swpBlue.withOpacity(0.7)],
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                              ),
                              width: 20,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyBreakdown(SWPResult res) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _showCompleteMonthlyBreakdown(res),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryGold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.table_chart, color: primaryGold, size: 18),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Monthly Breakdown',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: deepBlue,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: primaryGold,
                  size: 16,
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Summary Row
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: softWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: subtleGrey.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildSummaryMetric(
                      'Total Months',
                      '${res.monthlyData.length}',
                      Icons.calendar_month,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 30,
                    color: subtleGrey.withOpacity(0.3),
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  Expanded(
                    child: _buildSummaryMetric(
                      'First Withdrawal',
                      _currency(res.monthlyData.isNotEmpty ? res.monthlyData.first.withdrawal : 0),
                      Icons.attach_money,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 30,
                    color: subtleGrey.withOpacity(0.3),
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  Expanded(
                    child: _buildSummaryMetric(
                      'Final Balance',
                      _currency(res.monthlyData.isNotEmpty ? res.monthlyData.last.balance : 0),
                      Icons.account_balance,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'Tap to view complete breakdown',
                style: TextStyle(
                  fontSize: 12,
                  color: primaryGold,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MonthlyData {
  final int month;
  final double withdrawal;
  final double balance;

  MonthlyData({
    required this.month,
    required this.withdrawal,
    required this.balance,
  });
}

class SWPResult {
  final double totalWithdrawn;
  final double finalBalance;
  final double totalInterest;
  final List<MonthlyData> monthlyData;

  SWPResult({
    required this.totalWithdrawn,
    required this.finalBalance,
    required this.totalInterest,
    required this.monthlyData,
  });
}
