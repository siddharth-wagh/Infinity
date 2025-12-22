import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../data/fund_models.dart';
import '../../services/fund_service.dart';

/// SIP Calculator Screen
class SipCalculatorScreen extends ConsumerStatefulWidget {
  final String? schemeCode;
  
  const SipCalculatorScreen({super.key, this.schemeCode});

  @override
  ConsumerState<SipCalculatorScreen> createState() => _SipCalculatorScreenState();
}

class _SipCalculatorScreenState extends ConsumerState<SipCalculatorScreen> {
  final _fundService = FundService();
  final _sipAmountController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  
  String? _selectedSchemeCode;
  String? _selectedFrequency = 'monthly';
  DateTime? _startDate;
  DateTime? _endDate;
  
  SipCalculationResult? _result;
  bool _isCalculating = false;
  List<FundMaster> _funds = [];
  
  @override
  void initState() {
    super.initState();
    _selectedSchemeCode = widget.schemeCode;
    _endDate = DateTime.now();
    _endDateController.text = _formatDate(_endDate!);
    _loadFunds();
  }
  
  @override
  void dispose() {
    _sipAmountController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }
  
  Future<void> _loadFunds() async {
    try {
      final funds = await _fundService.getFunds(limit: 100);
      setState(() => _funds = funds);
    } catch (e) {
      print('Error loading funds: $e');
    }
  }
  
  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now().subtract(const Duration(days: 365)),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    
    if (picked != null) {
      setState(() {
        _startDate = picked;
        _startDateController.text = _formatDate(picked);
      });
    }
  }
  
  Future<void> _selectEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime(2000),
      lastDate: DateTime.now(),
    );
    
    if (picked != null) {
      setState(() {
        _endDate = picked;
        _endDateController.text = _formatDate(picked);
      });
    }
  }
  
  Future<void> _calculateSip() async {
    if (_selectedSchemeCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a fund')),
      );
      return;
    }
    
    if (_sipAmountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter SIP amount')),
      );
      return;
    }
    
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select start and end dates')),
      );
      return;
    }
    
    setState(() => _isCalculating = true);
    
    try {
      final sipAmount = double.parse(_sipAmountController.text);
      final navHistory = await _fundService.getNavHistory(_selectedSchemeCode!);
      
      if (navHistory.isEmpty) {
        throw Exception('NAV history not available for this fund');
      }
      
      // Calculate SIP returns
      final result = await _calculateSipReturns(
        navHistory,
        _selectedSchemeCode!,
        sipAmount,
        _startDate!,
        _endDate!,
        _selectedFrequency!,
      );
      
      setState(() {
        _result = result;
        _isCalculating = false;
      });
    } catch (e) {
      setState(() => _isCalculating = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error calculating SIP: $e')),
        );
      }
    }
  }
  
  Future<SipCalculationResult> _calculateSipReturns(
    List<NavHistory> navHistory,
    String schemeCode,
    double sipAmount,
    DateTime startDate,
    DateTime endDate,
    String frequency,
  ) async {
    // Generate SIP dates
    final sipDates = <DateTime>[];
    var currentDate = startDate;
    
    while (currentDate.isBefore(endDate) || currentDate.isAtSameMomentAs(endDate)) {
      sipDates.add(currentDate);
      
      if (frequency == 'monthly') {
        if (currentDate.month == 12) {
          currentDate = DateTime(currentDate.year + 1, 1, currentDate.day);
        } else {
          currentDate = DateTime(currentDate.year, currentDate.month + 1, currentDate.day);
        }
      } else {
        // Quarterly
        final newMonth = currentDate.month + 3;
        if (newMonth > 12) {
          currentDate = DateTime(currentDate.year + 1, newMonth - 12, currentDate.day);
        } else {
          currentDate = DateTime(currentDate.year, newMonth, currentDate.day);
        }
      }
    }
    
    // Calculate units purchased
    double totalUnits = 0;
    double totalInvested = 0;
    
    for (final sipDate in sipDates) {
      // Find closest NAV
      final navsOnOrAfter = navHistory
          .where((n) => n.navDate.isAfter(sipDate) || n.navDate.isAtSameMomentAs(sipDate))
          .toList();
      
      if (navsOnOrAfter.isNotEmpty) {
        final nav = navsOnOrAfter.first;
        final units = sipAmount / nav.navValue;
        totalUnits += units;
        totalInvested += sipAmount;
      }
    }
    
    // Get latest NAV
    navHistory.sort((a, b) => b.navDate.compareTo(a.navDate));
    final latestNav = navHistory.first;
    final currentValue = totalUnits * latestNav.navValue;
    
    final absoluteReturn = ((currentValue - totalInvested) / totalInvested) * 100;
    final gain = currentValue - totalInvested;
    
    // XIRR calculation (simplified - using approximation)
    final years = endDate.difference(startDate).inDays / 365.25;
    double? xirr;
    if (years > 0) {
      final ratio = currentValue / totalInvested;
      xirr = (math.pow(ratio, 1 / years) - 1) * 100;
    }
    
    return SipCalculationResult(
      totalInvested: totalInvested,
      currentValue: currentValue,
      totalUnits: totalUnits,
      absoluteReturn: absoluteReturn,
      xirr: xirr,
      gain: gain,
      numberOfInstallments: sipDates.length,
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SIP Calculator'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Fund Selection
            DropdownButtonFormField<String>(
              value: _selectedSchemeCode,
              decoration: const InputDecoration(
                labelText: 'Select Fund',
                border: OutlineInputBorder(),
              ),
              items: _funds.map((fund) {
                return DropdownMenuItem(
                  value: fund.schemeCode,
                  child: Text(
                    fund.schemeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedSchemeCode = value);
              },
            ),
            const SizedBox(height: 16),
            
            // SIP Amount
            TextField(
              controller: _sipAmountController,
              decoration: const InputDecoration(
                labelText: 'SIP Amount (₹)',
                border: OutlineInputBorder(),
                prefixText: '₹ ',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            
            // Frequency
            DropdownButtonFormField<String>(
              value: _selectedFrequency,
              decoration: const InputDecoration(
                labelText: 'Frequency',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'monthly', child: Text('Monthly')),
                DropdownMenuItem(value: 'quarterly', child: Text('Quarterly')),
              ],
              onChanged: (value) {
                setState(() => _selectedFrequency = value);
              },
            ),
            const SizedBox(height: 16),
            
            // Start Date
            TextField(
              controller: _startDateController,
              decoration: const InputDecoration(
                labelText: 'Start Date',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              readOnly: true,
              onTap: _selectStartDate,
            ),
            const SizedBox(height: 16),
            
            // End Date
            TextField(
              controller: _endDateController,
              decoration: const InputDecoration(
                labelText: 'End Date',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              readOnly: true,
              onTap: _selectEndDate,
            ),
            const SizedBox(height: 24),
            
            // Calculate Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isCalculating ? null : _calculateSip,
                child: _isCalculating
                    ? const CircularProgressIndicator()
                    : const Text('Calculate SIP Returns'),
              ),
            ),
            
            // Results
            if (_result != null) ...[
              const SizedBox(height: 32),
              _buildResults(),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildResults() {
    final result = _result!;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'SIP Returns',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildResultRow('Total Invested', '₹${result.totalInvested.toStringAsFixed(2)}'),
            _buildResultRow('Current Value', '₹${result.currentValue.toStringAsFixed(2)}'),
            _buildResultRow('Gain/Loss', '₹${result.gain.toStringAsFixed(2)}', 
                color: result.gain >= 0 ? Colors.green : Colors.red),
            _buildResultRow('Absolute Return', '${result.absoluteReturn.toStringAsFixed(2)}%',
                color: result.absoluteReturn >= 0 ? Colors.green : Colors.red),
            if (result.xirr != null)
              _buildResultRow('XIRR', '${result.xirr!.toStringAsFixed(2)}%',
                  color: result.xirr! >= 0 ? Colors.green : Colors.red),
            _buildResultRow('Total Units', result.totalUnits.toStringAsFixed(4)),
            _buildResultRow('Number of Installments', result.numberOfInstallments.toString()),
          ],
        ),
      ),
    );
  }
  
  Widget _buildResultRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
  
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}


