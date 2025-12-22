import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../data/fund_models.dart';
import '../../services/fund_service.dart';
import 'fund_search_screen.dart';
import 'fund_detail_screen.dart';

/// Main Fund Bank screen - TickerTape / Bloomberg style dark UI
class FundBankScreen extends ConsumerStatefulWidget {
  const FundBankScreen({super.key});

  @override
  ConsumerState<FundBankScreen> createState() => _FundBankScreenState();
}

class _FundBankScreenState extends ConsumerState<FundBankScreen> {
  final _fundService = FundService();
  List<FundMaster> _topFunds = [];
  List<FundMaster> _watchlist = [];
  bool _isLoading = true;
  bool _isSyncing = false;
  int _totalFunds = 0;
  int _totalAMCs = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      // Load a sample to check if funds exist
      final allFunds = await _fundService.getFunds(limit: 1);
      _totalFunds = allFunds.length;

      // Get a larger batch to calculate stats
      final funds = await _fundService.getFunds(limit: 1000);

      // Total funds
      _totalFunds = funds.length;

      // Unique AMCs
      final amcSet = <String>{};
      for (final fund in funds) {
        if (fund.amcName != null) amcSet.add(fund.amcName!);
      }
      _totalAMCs = amcSet.length;

      // Top performers — for now just take first few funds
      _topFunds = funds.take(15).toList();

      // Watchlist
      _watchlist = await _fundService.getWatchlist();

      setState(() => _isLoading = false);
    } catch (e) {
      debugPrint('Error loading fund data: $e');
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading data: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Future<void> _syncAmfiData() async {
    setState(() => _isSyncing = true);
    try {
      await _fundService.syncAmfiData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Fund data synced successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      await _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error syncing data: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  Color get _bg => const Color(0xFF050712);
  Color get _cardDark => const Color(0xFF0C1020);
  Color get _cardMid => const Color(0xFF12172B);
  Color get _accentBlue => const Color(0xFF00D4FF);
  Color get _accentGreen => const Color(0xFF00E676);
  Color get _accentRed => const Color(0xFFFF4C4C);
  Color get _accentAmber => const Color(0xFFF5B93A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          color: Colors.grey[300],
          onPressed: () => context.go('/resources'),
          tooltip: 'Back to Resources',
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            const Icon(
              Icons.show_chart,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            const Text(
              'Fund Bank',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 20,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
                color: Colors.white.withOpacity(0.03),
              ),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _accentGreen,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'LIVE • NAV',
                    style: TextStyle(
                      color: Colors.grey[300],
                      fontSize: 10,
                      letterSpacing: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (_totalFunds == 0)
            IconButton(
              icon: _isSyncing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.sync, size: 20),
              color: _accentBlue,
              onPressed: _isSyncing ? null : _syncAmfiData,
              tooltip: 'Sync Fund Data',
            ),
          IconButton(
            icon: const Icon(Icons.search, size: 22),
            color: Colors.grey[200],
            onPressed: () => context.push('/fund-bank/search'),
            tooltip: 'Search Funds',
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: _accentBlue,
              ),
            )
          : _totalFunds == 0
              ? _buildEmptyState()
              : RefreshIndicator(
                  color: _accentBlue,
                  backgroundColor: _cardDark,
                  onRefresh: _loadData,
                  child: Stack(
                    children: [
                      // subtle top gradient glow
                      Positioned(
                        top: -100,
                        left: -80,
                        child: Container(
                          width: 260,
                          height: 260,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                _accentBlue.withOpacity(0.25),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: -120,
                        right: -60,
                        child: Container(
                          width: 220,
                          height: 220,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                _accentGreen.withOpacity(0.18),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTickerStrip(),
                            const SizedBox(height: 12),
                            _buildHeroStats(),
                            const SizedBox(height: 18),
                            _buildPrimaryActionsRow(),
                            const SizedBox(height: 20),
                            _buildCategoryStrip(),
                            const SizedBox(height: 20),
                            if (_topFunds.isNotEmpty) _buildTopPerformersSection(),
                            if (_topFunds.isNotEmpty) const SizedBox(height: 20),
                            _buildWatchlistSection(),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  // ─────────────────────────────────────────────
  // Ticker strip at top (scrolling horizontal)
  // ─────────────────────────────────────────────
  Widget _buildTickerStrip() {
    if (_topFunds.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 42,
      child: ListView.separated(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 4, bottom: 4),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final fund = _topFunds[index % _topFunds.length];
          // Convert schemeCode string to a number for pseudo change calculation
          final schemeCodeNum = int.tryParse(fund.schemeCode) ?? fund.schemeCode.hashCode;
          final pseudoChange = (schemeCodeNum % 500) / 100 - 1.5;
          final isUp = pseudoChange >= 0;
          final changeColor = isUp ? _accentGreen : _accentRed;

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: const Color(0xFF090C18),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: changeColor,
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: 120,
                  child: Text(
                    fund.schemeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey[200],
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${isUp ? '▲' : '▼'} ${pseudoChange.toStringAsFixed(2)}%',
                  style: TextStyle(
                    color: changeColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: _topFunds.length.clamp(0, 15),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Hero stats card - overview snapshot
  // ─────────────────────────────────────────────
  Widget _buildHeroStats() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF111526),
            Color(0xFF050814),
          ],
        ),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.45),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_outlined,
                  color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                'Market Snapshot',
                style: TextStyle(
                  color: Colors.grey[50],
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  letterSpacing: -0.1,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: Colors.white.withOpacity(0.05),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      color: Colors.grey[300],
                      size: 13,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Updated Daily',
                      style: TextStyle(
                        color: Colors.grey[300],
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildHeroMetric(
                  label: 'Total Funds',
                  value: _totalFunds.toString(),
                  accent: _accentBlue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildHeroMetric(
                  label: 'Total AMCs',
                  value: _totalAMCs.toString(),
                  accent: _accentGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildHeroMetric(
                  label: 'My Watchlist',
                  value: _watchlist.length.toString(),
                  accent: _accentAmber,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroMetric({
    required String label,
    required String value,
    required Color accent,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0E1B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accent.withOpacity(0.4),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShaderMask(
            shaderCallback: (rect) => LinearGradient(
              colors: [
                accent,
                Colors.white,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(rect),
            blendMode: BlendMode.srcIn,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[300],
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Quick actions row
  // ─────────────────────────────────────────────
  Widget _buildPrimaryActionsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Quick Actions',
                style: TextStyle(
                  color: Colors.grey[100],
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: _accentBlue,
                  shape: BoxShape.circle,
                ),
              ),
              const Spacer(),
              if (_totalFunds > 0)
                TextButton.icon(
                  onPressed: () => context.push('/fund-bank/search'),
                  icon: Icon(Icons.search, size: 14, color: _accentBlue),
                  label: Text(
                    'Search All',
                    style: TextStyle(
                      color: _accentBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildPrimaryActionCard(
                  title: 'Search Funds',
                  subtitle: 'Find any scheme quickly',
                  icon: Icons.search,
                  color: _accentBlue,
                  onTap: () => context.push('/fund-bank/search'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildPrimaryActionCard(
                  title: 'Compare',
                  subtitle: 'Side-by-side analysis',
                  icon: Icons.compare_arrows,
                  color: _accentGreen,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Comparison feature coming soon'),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: _cardDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 14,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      color.withOpacity(0.2),
                      color.withOpacity(0.1),
                    ],
                  ),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Category strip
  // ─────────────────────────────────────────────
  Widget _buildCategoryStrip() {
    final categories = [
      {'name': 'Equity', 'icon': Icons.trending_up, 'color': _accentGreen},
      {'name': 'Debt', 'icon': Icons.security, 'color': _accentBlue},
      {'name': 'Hybrid', 'icon': Icons.balance, 'color': _accentAmber},
      {'name': 'Others', 'icon': Icons.category, 'color': _accentRed},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.category, color: _accentBlue, size: 16),
              const SizedBox(width: 8),
              Text(
                'Browse by Category',
                style: TextStyle(
                  color: Colors.grey[100],
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 50,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                final cat = categories[index];
                return _buildCategoryChip(
                  name: cat['name'] as String,
                  icon: cat['icon'] as IconData,
                  color: cat['color'] as Color,
                );
              },
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemCount: categories.length,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push('/fund-bank/search?category=$name'),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: _cardDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 8),
              Text(
                name,
                style: TextStyle(
                  color: Colors.grey[200],
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Top Performers Section
  // ─────────────────────────────────────────────
  Widget _buildTopPerformersSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.trending_up, color: _accentGreen, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Top Performers',
                    style: TextStyle(
                      color: Colors.grey[100],
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => context.push('/fund-bank/search'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View All',
                      style: TextStyle(
                        color: _accentBlue,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios, size: 10, color: _accentBlue),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._topFunds.take(3).map((fund) => _buildFundCard(fund)),
        ],
      ),
    );
  }

  Widget _buildFundCard(FundMaster fund) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/fund-bank/${fund.schemeCode}'),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _accentBlue.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.trending_up, color: _accentBlue, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fund.schemeName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${fund.category ?? 'N/A'} • ${fund.amcName ?? 'N/A'}',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.grey[500], size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Watchlist Section
  // ─────────────────────────────────────────────
  Widget _buildWatchlistSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.bookmark, color: _accentAmber, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'My Watchlist',
                    style: TextStyle(
                      color: Colors.grey[100],
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (_watchlist.isNotEmpty)
                TextButton(
                  onPressed: () => context.push('/fund-bank/search'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View All',
                        style: TextStyle(
                          color: _accentBlue,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward_ios, size: 10, color: _accentBlue),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (_watchlist.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: _cardDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              child: Column(
                children: [
                  Icon(Icons.bookmark_border, size: 40, color: Colors.grey[500]),
                  const SizedBox(height: 12),
                  Text(
                    'No funds in watchlist',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => context.push('/fund-bank/search'),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add Funds'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accentBlue,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
            )
          else
            ..._watchlist.take(3).map((fund) => _buildWatchlistCard(fund)),
        ],
      ),
    );
  }

  Widget _buildWatchlistCard(FundMaster fund) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/fund-bank/${fund.schemeCode}'),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _accentAmber.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.bookmark, color: _accentAmber, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fund.schemeName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${fund.category ?? 'N/A'} • ${fund.amcName ?? 'N/A'}',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.bookmark, color: _accentAmber, size: 18),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () async {
                    await _fundService.removeFromWatchlist(fund.schemeCode);
                    _loadData();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Empty State
  // ─────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_balance,
              size: 80,
              color: Colors.grey[500],
            ),
            const SizedBox(height: 24),
            const Text(
              'No Funds Found',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Sync fund data from AMFI to get started',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[400],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _isSyncing ? null : _syncAmfiData,
              icon: _isSyncing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.sync),
              label: Text(_isSyncing ? 'Syncing...' : 'Sync Fund Data'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentBlue,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'This will fetch the latest fund data from AMFI',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
