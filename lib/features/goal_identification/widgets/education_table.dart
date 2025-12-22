import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'editable_number_cell.dart';
import 'money_text.dart';
import '../child_education_calculator/models.dart';

class EducationTable extends StatefulWidget {
  final ChildEducationResult result;
  final Function(String goal, int age) onAgeChanged;
  final Function(String goal, double currentValue) onCurrentValueChanged;
  final double totalMonthlySip;

  const EducationTable({
    super.key,
    required this.result,
    required this.onAgeChanged,
    required this.onCurrentValueChanged,
    required this.totalMonthlySip,
  });

  @override
  State<EducationTable> createState() => _EducationTableState();
}

class _EducationTableState extends State<EducationTable> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 1200),
      padding: const EdgeInsets.all(24),
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Sticky Header
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickyHeaderDelegate(),
          ),
          
          // Table Content
          SliverToBoxAdapter(
            child: _buildTableCard(),
          ),
          
          // Sticky Footer
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickyFooterDelegate(
              totalSip: widget.totalMonthlySip,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableCard() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF0E1726).withOpacity(0.8),
            const Color(0xFF0C2434).withOpacity(0.6),
          ],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.12),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: Column(
        children: [
          _buildDataRows(),
        ],
      ),
    );
  }

  Widget _buildDataRows() {
    final rows = [
      _buildDataRow(
        goal: widget.result.stage8th10th.stageName,
        age: widget.result.stage8th10th.age,
        currentValue: widget.result.stage8th10th.currentCost,
        futureValue: widget.result.stage8th10th.futureCost,
        sipMonthly: widget.result.stage8th10th.monthlySip,
        isFirst: true,
      ),
      _buildDataRow(
        goal: widget.result.stage11th12th.stageName,
        age: widget.result.stage11th12th.age,
        currentValue: widget.result.stage11th12th.currentCost,
        futureValue: widget.result.stage11th12th.futureCost,
        sipMonthly: widget.result.stage11th12th.monthlySip,
        isFirst: false,
      ),
      _buildDataRow(
        goal: widget.result.stageGraduation.stageName,
        age: widget.result.stageGraduation.age,
        currentValue: widget.result.stageGraduation.currentCost,
        futureValue: widget.result.stageGraduation.futureCost,
        sipMonthly: widget.result.stageGraduation.monthlySip,
        isFirst: false,
      ),
      _buildDataRow(
        goal: widget.result.stagePostGrad.stageName,
        age: widget.result.stagePostGrad.age,
        currentValue: widget.result.stagePostGrad.currentCost,
        futureValue: widget.result.stagePostGrad.futureCost,
        sipMonthly: widget.result.stagePostGrad.monthlySip,
        isFirst: false,
      ),
    ];

    return Column(
      children: rows.asMap().entries.map((entry) {
        return entry.value
            .animate(delay: (entry.key * 50).ms)
            .fadeIn(duration: 300.ms)
            .slideY(begin: 0.1, end: 0, curve: Curves.easeOut);
      }).toList(),
    );
  }

  Widget _buildDataRow({
    required String goal,
    required int age,
    required double currentValue,
    required double futureValue,
    required double sipMonthly,
    required bool isFirst,
  }) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: isFirst 
            ? Colors.white.withOpacity(0.03)
            : Colors.transparent,
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withOpacity(0.08),
            width: 0.5,
          ),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          hoverColor: const Color(0xFF3AA6FF).withOpacity(0.08),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              children: [
                // Goal Column (28%)
                Expanded(
                  flex: 28,
                  child: Text(
                    goal,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFE6F0FF),
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                
                // Age Column (12%)
                Expanded(
                  flex: 12,
                  child: Center(
                    child: EditableNumberCell(
                      value: age.toDouble(),
                      hint: 'Age',
                      onChanged: (value) => widget.onAgeChanged(goal, value.toInt()),
                      min: 1,
                      max: 100,
                      suffix: 'yrs',
                    ),
                  ),
                ),
                
                // Current Value Column (20%)
                Expanded(
                  flex: 20,
                  child: EditableNumberCell(
                    value: currentValue,
                    hint: 'Current Value',
                    onChanged: (value) => widget.onCurrentValueChanged(goal, value),
                    min: 0,
                    suffix: '₹',
                  ),
                ),
                
                // Future Value Column (20%)
                Expanded(
                  flex: 20,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: MoneyText(
                      value: futureValue,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFE6F0FF),
                      ),
                    ),
                  ),
                ),
                
                // SIP Monthly Column (20%)
                Expanded(
                  flex: 20,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: MoneyText(
                      value: sipMonthly,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3AA6FF),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0E1726),
            Color(0xFF0C2434),
          ],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.12),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            // Goal Column (28%)
            const Expanded(
              flex: 28,
              child: Text(
                'GOAL',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFE6F0FF),
                  letterSpacing: 0.4,
                ),
              ),
            ),
            
            // Age Column (12%)
            const Expanded(
              flex: 12,
              child: Center(
                child: Text(
                  'AGE',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFE6F0FF),
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
            
            // Current Value Column (20%)
            const Expanded(
              flex: 20,
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'CURRENT VALUE',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFE6F0FF),
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
            
            // Future Value Column (20%)
            const Expanded(
              flex: 20,
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'FUTURE VALUE',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFE6F0FF),
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
            
            // SIP Monthly Column (20%)
            const Expanded(
              flex: 20,
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'SIP MONTHLY',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFE6F0FF),
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1, end: 0);
  }

  @override
  double get maxExtent => 64;

  @override
  double get minExtent => 64;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => false;
}

class _StickyFooterDelegate extends SliverPersistentHeaderDelegate {
  final double totalSip;

  _StickyFooterDelegate({required this.totalSip});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF0E1726).withOpacity(0.8),
            const Color(0xFF0C2434).withOpacity(0.6),
          ],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.12),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'TOTAL',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFFE6F0FF),
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 4),
            MoneyText(
              value: totalSip,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF3AA6FF),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0);
  }

  @override
  double get maxExtent => 64;

  @override
  double get minExtent => 64;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return oldDelegate is _StickyFooterDelegate && oldDelegate.totalSip != totalSip;
  }
}
