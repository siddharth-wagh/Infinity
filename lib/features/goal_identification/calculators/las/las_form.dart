import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'las_models.dart';
import 'las_controller.dart';

class LasForm extends StatefulWidget {
  final Function(LasInputs) onCalculate;
  final Function() onReset;
  final Function(LasInputs, LasResult) onSave;

  const LasForm({
    super.key,
    required this.onCalculate,
    required this.onReset,
    required this.onSave,
  });

  @override
  State<LasForm> createState() => _LasFormState();
}

class _LasFormState extends State<LasForm> {
  final _formKey = GlobalKey<FormState>();
  final _controller = LasController();

  // Controllers
  final _portfolioController = TextEditingController();
  final _equityPctController = TextEditingController(text: '60');
  final _amountRequiredController = TextEditingController();
  final _loanRateController = TextEditingController(text: '12');
  final _returnRateController = TextEditingController(text: '12');
  final _currentSipController = TextEditingController(text: '0');
  final _sipReducePctController = TextEditingController(text: '0');
  final _allCostsController = TextEditingController(text: '0');

  int _tenureMonths = 36;
  SipAction _sipAction = SipAction.remainSame;
  bool _includeTax = false;
  bool _includeDividends = false;

  LasResult? _lastResult;

  @override
  void dispose() {
    _portfolioController.dispose();
    _equityPctController.dispose();
    _amountRequiredController.dispose();
    _loanRateController.dispose();
    _returnRateController.dispose();
    _currentSipController.dispose();
    _sipReducePctController.dispose();
    _allCostsController.dispose();
    super.dispose();
  }

  double? _parseDouble(String? value) {
    if (value == null || value.isEmpty) return null;
    return double.tryParse(value.replaceAll(',', ''));
  }

  LasInputs _buildInputs() {
    return LasInputs(
      portfolioCurrent: _parseDouble(_portfolioController.text) ?? 0,
      equityPct: _parseDouble(_equityPctController.text) ?? 0,
      amountRequired: _parseDouble(_amountRequiredController.text) ?? 0,
      tenureMonths: _tenureMonths,
      loanRateAnnual: _parseDouble(_loanRateController.text) ?? 12,
      returnRateAnnual: _parseDouble(_returnRateController.text) ?? 12,
      currentSip: _parseDouble(_currentSipController.text) ?? 0,
      sipAction: _sipAction,
      sipReducePct: _parseDouble(_sipReducePctController.text) ?? 0,
      allCostsMisc: _parseDouble(_allCostsController.text) ?? 0,
      includeTax: _includeTax,
      includeDividends: _includeDividends,
    );
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;

    final inputs = _buildInputs();
    final validationError = _controller.validateInputs(inputs);

    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(validationError),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final result = _controller.calculate(inputs);
    setState(() => _lastResult = result);
    widget.onCalculate(inputs);
  }

  void _reset() {
    _formKey.currentState?.reset();
    _portfolioController.clear();
    _equityPctController.text = '60';
    _amountRequiredController.clear();
    _loanRateController.text = '12';
    _returnRateController.text = '12';
    _currentSipController.text = '0';
    _sipReducePctController.text = '0';
    _allCostsController.text = '0';
    _tenureMonths = 36;
    _sipAction = SipAction.remainSame;
    _includeTax = false;
    _includeDividends = false;
    setState(() => _lastResult = null);
    widget.onReset();
  }

  void _saveScenario() {
    if (_lastResult == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please calculate first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final inputs = _buildInputs();
    widget.onSave(inputs, _lastResult!);
  }

  @override
  Widget build(BuildContext context) {
    final inputs = _buildInputs();
    final equityValue = inputs.portfolioCurrent * inputs.equityPct / 100;
    final debtValue = inputs.portfolioCurrent - equityValue;
    final maxDraw = equityValue * LasController.ltvEquity +
        debtValue * LasController.ltvDebt;
    final hasShortfall = inputs.amountRequired > maxDraw;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF5A4FF3), Color(0xFFFF6584)],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.account_balance, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'LAS — Redeem vs Loan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // LTV Info Chip
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F0FE),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF1A73E8), width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Color(0xFF1A73E8), size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Max drawable: ₹${maxDraw.toStringAsFixed(0)} (50% of Equity + 75% of Debt)',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF1A73E8),
                          fontFamily: 'Roboto',
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Shortfall warning
              if (hasShortfall && inputs.portfolioCurrent > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red, width: 1),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning, color: Colors.red, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Amount exceeds max drawable by ₹${(inputs.amountRequired - maxDraw).toStringAsFixed(0)}. Shortfall must be redeemed.',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.red,
                            fontFamily: 'Roboto',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Form fields - Two columns on desktop
              LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktop = constraints.maxWidth > 768;
                  return isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildLeftColumn()),
                            const SizedBox(width: 24),
                            Expanded(child: _buildRightColumn()),
                          ],
                        )
                      : Column(
                          children: [
                            _buildLeftColumn(),
                            _buildRightColumn(),
                          ],
                        );
                },
              ),

              const SizedBox(height: 24),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _calculate,
                      icon: const Icon(Icons.calculate, size: 20),
                      label: const Text(
                        'Calculate',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5A4FF3),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.refresh, size: 20),
                    label: const Text('Reset'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: _saveScenario,
                    icon: const Icon(Icons.save, size: 20),
                    label: const Text('Save Scenario'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeftColumn() {
    return Column(
      children: [
        _buildCurrencyField(
          controller: _portfolioController,
          label: 'Current Portfolio Amount',
          hint: '₹20,00,000',
          id: 'portfolio_current',
          validator: (v) => v == null || v.isEmpty ? 'Required' : null,
        ),
        const SizedBox(height: 16),
        _buildPercentageField(
          controller: _equityPctController,
          label: 'Equity % of Portfolio',
          hint: '60',
          id: 'equity_pct',
          onChanged: (_) => setState(() {}),
          validator: (v) {
            final val = _parseDouble(v);
            if (val == null || val < 0 || val > 100) {
              return 'Must be 0-100';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildReadOnlyField(
          label: 'Debt % of Portfolio',
          value: '${(100 - (_parseDouble(_equityPctController.text) ?? 0)).toStringAsFixed(1)}%',
        ),
        const SizedBox(height: 16),
        _buildCurrencyField(
          controller: _amountRequiredController,
          label: 'Amount Required',
          hint: '₹8,00,000',
          id: 'amount_required',
          validator: (v) => v == null || v.isEmpty ? 'Required' : null,
        ),
        const SizedBox(height: 16),
        _buildTenureDropdown(),
        const SizedBox(height: 16),
        _buildPercentageField(
          controller: _loanRateController,
          label: 'Loan Rate (Annual %)',
          hint: '12',
          id: 'loan_rate_annual',
          validator: (v) {
            final val = _parseDouble(v);
            if (val == null || val < 0 || val > 30) {
              return 'Must be 0-30%';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildRightColumn() {
    return Column(
      children: [
        _buildPercentageField(
          controller: _returnRateController,
          label: 'Expected Portfolio CAGR (%)',
          hint: '12',
          id: 'return_rate_annual',
          validator: (v) {
            final val = _parseDouble(v);
            if (val == null || val < 0 || val > 30) {
              return 'Must be 0-30%';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildCurrencyField(
          controller: _currentSipController,
          label: 'Current SIP (Optional)',
          hint: '₹10,000',
          id: 'current_sip',
        ),
        const SizedBox(height: 16),
        _buildSipActionRadio(),
        if (_sipAction == SipAction.reduceBy) ...[
          const SizedBox(height: 16),
          _buildPercentageField(
            controller: _sipReducePctController,
            label: 'Reduce SIP By (%)',
            hint: '50',
            id: 'sip_reduce_pct',
            validator: (v) {
              if (_sipAction == SipAction.reduceBy) {
                final val = _parseDouble(v);
                if (val == null || val < 0 || val > 100) {
                  return 'Must be 0-100%';
                }
              }
              return null;
            },
          ),
        ],
        const SizedBox(height: 16),
        _buildCurrencyField(
          controller: _allCostsController,
          label: 'Processing/Charges (One-time)',
          hint: '₹5,000',
          id: 'all_costs_misc',
        ),
        const SizedBox(height: 16),
        CheckboxListTile(
          title: const Text('Include Tax (Placeholder)'),
          value: _includeTax,
          onChanged: (v) => setState(() => _includeTax = v ?? false),
          contentPadding: EdgeInsets.zero,
        ),
        CheckboxListTile(
          title: const Text('Include Dividends (Placeholder)'),
          value: _includeDividends,
          onChanged: (v) => setState(() => _includeDividends = v ?? false),
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Widget _buildCurrencyField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String id,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[\d,.]')),
      ],
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixText: '₹ ',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: validator,
      onChanged: (v) => setState(() {}),
    );
  }

  Widget _buildPercentageField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String id,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
      ],
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixText: '%',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: validator,
      onChanged: onChanged ?? (_) => setState(() {}),
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String value,
  }) {
    return TextFormField(
      readOnly: true,
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: const Color(0xFFF3F4F6),
      ),
    );
  }

  Widget _buildTenureDropdown() {
    return DropdownButtonFormField<int>(
      value: _tenureMonths,
      decoration: InputDecoration(
        labelText: 'Tenure (Months)',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Colors.white,
      ),
      items: const [6, 12, 24, 36, 60, 72, 84]
          .map((m) => DropdownMenuItem(
                value: m,
                child: Text('$m months'),
              ))
          .toList(),
      onChanged: (v) => setState(() => _tenureMonths = v ?? 36),
    );
  }

  Widget _buildSipActionRadio() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SIP Action',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        RadioListTile<SipAction>(
          title: const Text('Remain Same'),
          value: SipAction.remainSame,
          groupValue: _sipAction,
          onChanged: (v) => setState(() => _sipAction = v ?? SipAction.remainSame),
          contentPadding: EdgeInsets.zero,
        ),
        RadioListTile<SipAction>(
          title: const Text('Reduce By %'),
          value: SipAction.reduceBy,
          groupValue: _sipAction,
          onChanged: (v) => setState(() => _sipAction = v ?? SipAction.reduceBy),
          contentPadding: EdgeInsets.zero,
        ),
        RadioListTile<SipAction>(
          title: const Text('Stop'),
          value: SipAction.stop,
          groupValue: _sipAction,
          onChanged: (v) => setState(() => _sipAction = v ?? SipAction.stop),
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }
}

