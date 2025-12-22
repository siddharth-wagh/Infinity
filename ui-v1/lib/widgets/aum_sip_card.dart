import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../shared/indian_currency_utils.dart';

/// Combined AUM & SIP metric card with collapsible expanded view
class AumSipCard extends ConsumerStatefulWidget {
  final double totalAum;
  final double totalSip;
  final double? aumChangePct;
  final double? sipChangePct;
  final VoidCallback? onAumClick;
  final VoidCallback? onSipClick;

  const AumSipCard({
    super.key,
    required this.totalAum,
    required this.totalSip,
    this.aumChangePct,
    this.sipChangePct,
    this.onAumClick,
    this.onSipClick,
  });

  @override
  ConsumerState<AumSipCard> createState() => _AumSipCardState();
}

class _AumSipCardState extends ConsumerState<AumSipCard>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  int _selectedTab = 0; // 0 = AUM, 1 = SIP

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _isExpanded ? null : 210, // Increased height to prevent overflow
      constraints: _isExpanded 
          ? const BoxConstraints(
              minHeight: 200,
              maxHeight: 600, // Allow expansion but limit overflow
            )
          : null,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEEF2FF), Color(0xFFE0E7FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Collapsed Header
          GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  // Title
                  const Expanded(
                    child: Text(
                      'AUM & SIP',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E3A8A),
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                  // Expand/Collapse Icon
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: const Color(0xFF1E3A8A),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          
          // Collapsed Content (Two Rows)
          if (!_isExpanded) ...[
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final availableHeight = constraints.maxHeight;
                    final rowHeight = (availableHeight - 6) / 2; // Subtract spacing between rows
                    
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Total AUM Row
                        SizedBox(
                          height: rowHeight.clamp(65.0, 85.0),
                          child: _buildMetricRow(
                            label: 'Total AUM',
                            value: IndianCurrencyUtils.formatCurrency(widget.totalAum),
                            changePct: widget.aumChangePct,
                            onTap: widget.onAumClick,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Total SIP Row
                        SizedBox(
                          height: rowHeight.clamp(65.0, 85.0),
                          child: _buildMetricRow(
                            label: 'Total SIP',
                            value: IndianCurrencyUtils.formatCurrency(widget.totalSip),
                            changePct: widget.sipChangePct,
                            onTap: widget.onSipClick,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
          
          // Expanded Content
          if (_isExpanded) ...[
            Flexible(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Tabs
                      Container(
                        margin: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildTab(0, 'AUM'),
                            ),
                            Expanded(
                              child: _buildTab(1, 'SIP'),
                            ),
                          ],
                        ),
                      ),
                      
                      // Tab Content
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: _selectedTab == 0
                            ? _buildAumTabContent()
                            : _buildSipTabContent(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricRow({
    required String label,
    required String value,
    double? changePct,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
        child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        height: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.6),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B7280),
                      fontFamily: 'Inter',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E3A8A),
                        fontFamily: 'Poppins',
                        height: 1.0,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            if (changePct != null) 
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: _buildChangeBadge(changePct),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildChangeBadge(double changePct) {
    final isPositive = changePct > 0;
    final isNegative = changePct < 0;
    final color = isPositive
        ? Colors.green
        : isNegative
            ? Colors.red
            : Colors.grey;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPositive
                ? Icons.arrow_upward
                : isNegative
                    ? Icons.arrow_downward
                    : Icons.remove,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            '${changePct.abs().toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(int index, String label) {
    final isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF1E3A8A)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF6B7280),
            fontFamily: 'Inter',
          ),
        ),
      ),
    );
  }

  Widget _buildAumTabContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // KPI Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total AUM',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  IndianCurrencyUtils.formatCurrency(widget.totalAum),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E3A8A),
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
            if (widget.aumChangePct != null) _buildChangeBadge(widget.aumChangePct!),
          ],
        ),
        const SizedBox(height: 24),
        // Sparkline placeholder (can be replaced with actual chart)
        Container(
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(
            child: Text(
              'Chart: Last 6-12 months AUM trend',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF6B7280),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // CTA Buttons
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  context.go('/dashboard/aum-sip-overview?tab=aum');
                },
                icon: const Icon(Icons.analytics, size: 18),
                label: const Text('View Detailed Analytics'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () {
                // TODO: Implement export functionality
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Export functionality coming soon')),
                );
              },
              icon: const Icon(Icons.download, size: 18),
              label: const Text('Export'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF1E3A8A),
                side: const BorderSide(color: Color(0xFF1E3A8A)),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSipTabContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // KPI Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total SIP',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  IndianCurrencyUtils.formatCurrency(widget.totalSip),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E3A8A),
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
            if (widget.sipChangePct != null) _buildChangeBadge(widget.sipChangePct!),
          ],
        ),
        const SizedBox(height: 24),
        // Sparkline placeholder (can be replaced with actual chart)
        Container(
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(
            child: Text(
              'Chart: Last 6-12 months SIP trend',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF6B7280),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // CTA Buttons
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  context.go('/dashboard/aum-sip-overview?tab=sip');
                },
                icon: const Icon(Icons.analytics, size: 18),
                label: const Text('View Detailed Analytics'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () {
                // TODO: Implement export functionality
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Export functionality coming soon')),
                );
              },
              icon: const Icon(Icons.download, size: 18),
              label: const Text('Export'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF1E3A8A),
                side: const BorderSide(color: Color(0xFF1E3A8A)),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

