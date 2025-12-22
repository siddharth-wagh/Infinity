import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/calculator_models.dart';

class XIRRCalculatorWidget extends StatefulWidget {
  final XIRRResult Function(InsuranceXIRRInput) onCalculate;

  const XIRRCalculatorWidget({
    super.key,
    required this.onCalculate,
  });

  @override
  State<XIRRCalculatorWidget> createState() => _XIRRCalculatorWidgetState();
}

class _XIRRCalculatorWidgetState extends State<XIRRCalculatorWidget> {
  final _formKey = GlobalKey<FormState>();
  final _amountPaidController = TextEditingController(text: '100000');
  final _paymentYearsController = TextEditingController(text: '10');
  final _incomeInflowController = TextEditingController(text: '150000');
  final _incomeYearsController = TextEditingController(text: '10');
  final _maturityBenefitController = TextEditingController(text: '300000');
  final _bonusController = TextEditingController(text: '50000');
  
  PaymentFrequency _selectedFrequency = PaymentFrequency.annually;
  XIRRResult? _result;
  bool _showCashflows = false;

  @override
  void dispose() {
    _amountPaidController.dispose();
    _paymentYearsController.dispose();
    _incomeInflowController.dispose();
    _incomeYearsController.dispose();
    _maturityBenefitController.dispose();
    _bonusController.dispose();
    super.dispose();
  }

  void _calculate() {
    if (_formKey.currentState!.validate()) {
      final input = InsuranceXIRRInput(
        frequency: _selectedFrequency,
        amountPaid: double.parse(_amountPaidController.text),
        paymentYears: int.parse(_paymentYearsController.text),
        incomeInflowPerYear: double.parse(_incomeInflowController.text),
        incomeYears: int.parse(_incomeYearsController.text),
        maturityBenefit: double.parse(_maturityBenefitController.text),
        bonus: double.parse(_bonusController.text),
      );

      setState(() {
        _result = widget.onCalculate(input);
        _showCashflows = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.shade600,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.calculate,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Insurance XIRR Calculator',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Payment Frequency Dropdown
            DropdownButtonFormField<PaymentFrequency>(
              value: _selectedFrequency,
              decoration: const InputDecoration(
                labelText: 'Payment Frequency',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              items: PaymentFrequency.values.map((freq) {
                return DropdownMenuItem(
                  value: freq,
                  child: Text(freq.label),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedFrequency = value!;
                });
              },
            ),
            
            const SizedBox(height: 16),
            
            // Input Fields
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
controller: _amountPaidController,
                    label: 'Amount Paid per Period (₹)',
                    icon: Icons.currency_rupee,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
controller: _paymentYearsController,
                    label: 'Number of Years Paid',
                    icon: Icons.calendar_today,
),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
controller: _incomeInflowController,
                    label: 'Annual Inflow (₹)',
                    icon: Icons.trending_up,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
controller: _incomeYearsController,
                    label: 'Number of Inflow Years',
                    icon: Icons.calendar_month,
),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _maturityBenefitController,
                    label: 'Maturity Benefit (₹)',
                    icon: Icons.account_balance_wallet,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
controller: _bonusController,
                    label: 'Bonus Amount (₹)',
                    icon: Icons.star,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Calculate Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _calculate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Calculate XIRR',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            
            if (_result != null) ...[
              const SizedBox(height: 24),
              _buildResults(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Required';
        }
        if (double.tryParse(value) == null) {
          return 'Invalid';
        }
        return null;
      },
    );
  }

  Widget _buildResults() {
    final result = _result!;
    final xirrColor = result.xirrPercentage >= 0 ? Colors.green : Colors.red;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Results',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // XIRR Result
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: xirrColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: xirrColor.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Effective Annual Return (XIRR)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${result.xirrPercentage.toStringAsFixed(2)}%',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: xirrColor,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Summary
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Total Invested',
                  '₹${_formatCurrency(result.totalInvested)}',
                  Icons.arrow_downward,
                  Colors.red,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Total Received',
                  '₹${_formatCurrency(result.totalReceived)}',
                  Icons.arrow_upward,
                  Colors.green,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Toggle Cashflow Schedule
          TextButton.icon(
            onPressed: () {
              setState(() {
                _showCashflows = !_showCashflows;
              });
            },
            icon: Icon(_showCashflows ? Icons.expand_less : Icons.expand_more),
            label: Text(_showCashflows ? 'Hide Cashflow Schedule' : 'View Cashflow Schedule'),
          ),
          
          if (_showCashflows) ...[
            const SizedBox(height: 12),
            _buildCashflowTable(),
          ],
          
          const SizedBox(height: 16),
          
          // Notes
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 20, color: Colors.blue.shade700),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Unlike brochure returns, XIRR reflects actual cashflow timing, bonuses, and deferrals.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue.shade700,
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

  Widget _buildSummaryCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 4),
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

  Widget _buildCashflowTable() {
    final result = _result!;
    
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Year',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Description',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Amount',
                    style: TextStyle(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
          
          // Rows (limit to first 10 for display)
          ...result.cashflows.take(10).map((cf) {
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(cf.time.toStringAsFixed(2)),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      cf.description,
                      style: const TextStyle(fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      '₹${_formatCurrency(cf.amount.abs())}',
                      style: TextStyle(
                        color: cf.isOutflow ? Colors.red : Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          
          if (result.cashflows.length > 10)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              child: Text(
                '... and ${result.cashflows.length - 10} more cashflows',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatCurrency(double amount) {
    if (amount >= 10000000) {
      return '${(amount / 10000000).toStringAsFixed(2)}Cr';
    } else if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(2)}L';
    } else {
      return amount.toStringAsFixed(0);
    }
  }
}









