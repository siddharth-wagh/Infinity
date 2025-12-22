import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'las_models.dart';
import 'las_controller.dart';

class LasResults extends StatelessWidget {
  final LasResult result;
  final LasInputs inputs;
  final Function() onExportPdf;
  final Function() onSaveToNotes;
  final Function() onCreateTask;

  const LasResults({
    super.key,
    required this.result,
    required this.inputs,
    required this.onExportPdf,
    required this.onSaveToNotes,
    required this.onCreateTask,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: const [
              Tab(text: 'Summary', icon: Icon(Icons.summarize, size: 18)),
              Tab(text: 'Detailed', icon: Icon(Icons.table_chart, size: 18)),
            ],
            labelColor: const Color(0xFF5A4FF3),
            unselectedLabelColor: const Color(0xFF6B7280),
            indicatorColor: const Color(0xFF5A4FF3),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildSummaryTab(),
                _buildDetailedTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recommendation Card
          _buildRecommendationCard(),
          const SizedBox(height: 16),

          // Key Numbers Card
          _buildKeyNumbersCard(),
          const SizedBox(height: 16),

          // Projected Portfolio Card
          _buildProjectedPortfolioCard(),
          const SizedBox(height: 24),

          // Action Buttons
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard() {
    Color badgeColor;
    String badgeText;
    Color textColor;

    switch (result.recommendation) {
      case Recommendation.loan:
        badgeColor = Colors.green;
        badgeText = 'Loan is Cheaper';
        textColor = Colors.green.shade700;
        break;
      case Recommendation.redeem:
        badgeColor = Colors.blue;
        badgeText = 'Redeem is Cheaper';
        textColor = Colors.blue.shade700;
        break;
      case Recommendation.tie:
        badgeColor = Colors.orange;
        badgeText = 'Tie';
        textColor = Colors.orange.shade700;
        break;
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: badgeColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: badgeColor, width: 2),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: badgeColor,
                      fontFamily: 'Roboto',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Reason:',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B7280),
                fontFamily: 'Roboto',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Net cost of loan: ₹${result.netCostLoan.toStringAsFixed(0)}\n'
              'Net cost of redeem: ₹${result.netCostRedeem.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 15,
                color: textColor,
                fontFamily: 'Roboto',
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeyNumbersCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Key Numbers',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 16),
            _buildKeyNumberRow('EMI (₹/month)', result.emi),
            const Divider(),
            _buildKeyNumberRow(
              'Total Interest + Charges',
              result.totalInterestPaid,
            ),
            const Divider(),
            _buildKeyNumberRow(
              'Opportunity Cost if Redeemed',
              result.opportunityCost,
            ),
            if (result.shortfall > 0) ...[
              const Divider(),
              _buildKeyNumberRow(
                'Shortfall (must redeem)',
                result.shortfall,
                color: Colors.red,
              ),
            ],
            const Divider(),
            _buildKeyNumberRow(
              'Cashflow Delta (EMI vs SIP change)',
              result.monthlyCashflowImpact,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeyNumberRow(String label, double value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280),
              fontFamily: 'Roboto',
            ),
          ),
          Text(
            '₹${value.toStringAsFixed(0)}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color ?? const Color(0xFF1A1A1A),
              fontFamily: 'Roboto',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectedPortfolioCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Projected Portfolio After Tenure',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'With Loan',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                      fontFamily: 'Roboto',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${result.futurePortfolioNoRedeem.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                      fontFamily: 'Roboto',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'With Redeem',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                      fontFamily: 'Roboto',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${result.futurePortfolioRedeem.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                      fontFamily: 'Roboto',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onExportPdf,
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('Export PDF'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onSaveToNotes,
            icon: const Icon(Icons.note_add),
            label: const Text('Save to Client Notes'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onCreateTask,
            icon: const Icon(Icons.task_alt),
            label: const Text('Create Task: Arrange LAS'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5A4FF3),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailedTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Amortization Table
          _buildAmortizationTable(),
          const SizedBox(height: 24),

          // Assumptions Panel
          _buildAssumptionsPanel(),
        ],
      ),
    );
  }

  Widget _buildAmortizationTable() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Amortization Schedule',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: MaterialStateProperty.all(
                  const Color(0xFFF3F4F6),
                ),
                columns: const [
                  DataColumn(label: Text('Month', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('EMI', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Interest', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Principal', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Outstanding', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: result.amortizationSchedule.map((row) {
                  return DataRow(
                    cells: [
                      DataCell(Text('${row.month}')),
                      DataCell(Text('₹${row.emi.toStringAsFixed(0)}')),
                      DataCell(Text('₹${row.interest.toStringAsFixed(0)}')),
                      DataCell(Text('₹${row.principal.toStringAsFixed(0)}')),
                      DataCell(Text('₹${row.outstanding.toStringAsFixed(0)}')),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssumptionsPanel() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Assumptions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 16),
            _buildAssumptionRow('Portfolio Current', '₹${inputs.portfolioCurrent.toStringAsFixed(0)}'),
            _buildAssumptionRow('Equity %', '${inputs.equityPct.toStringAsFixed(1)}%'),
            _buildAssumptionRow('Debt %', '${inputs.debtPct.toStringAsFixed(1)}%'),
            _buildAssumptionRow('Amount Required', '₹${inputs.amountRequired.toStringAsFixed(0)}'),
            _buildAssumptionRow('Tenure', '${inputs.tenureMonths} months'),
            _buildAssumptionRow('Loan Rate (Annual)', '${inputs.loanRateAnnual.toStringAsFixed(2)}%'),
            _buildAssumptionRow('Return Rate (Annual)', '${inputs.returnRateAnnual.toStringAsFixed(2)}%'),
            _buildAssumptionRow('Current SIP', '₹${inputs.currentSip.toStringAsFixed(0)}'),
            _buildAssumptionRow('SIP Action', _getSipActionLabel(inputs.sipAction)),
            if (inputs.sipAction == SipAction.reduceBy)
              _buildAssumptionRow('SIP Reduce %', '${inputs.sipReducePct.toStringAsFixed(1)}%'),
            _buildAssumptionRow('Processing Charges', '₹${inputs.allCostsMisc.toStringAsFixed(0)}'),
            _buildAssumptionRow('LTV Equity', '${(LasController.ltvEquity * 100).toStringAsFixed(0)}%'),
            _buildAssumptionRow('LTV Debt', '${(LasController.ltvDebt * 100).toStringAsFixed(0)}%'),
          ],
        ),
      ),
    );
  }

  Widget _buildAssumptionRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280),
              fontFamily: 'Roboto',
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A1A),
              fontFamily: 'Roboto',
            ),
          ),
        ],
      ),
    );
  }

  String _getSipActionLabel(SipAction action) {
    switch (action) {
      case SipAction.remainSame:
        return 'Remain Same';
      case SipAction.reduceBy:
        return 'Reduce By %';
      case SipAction.stop:
        return 'Stop';
    }
  }
}

