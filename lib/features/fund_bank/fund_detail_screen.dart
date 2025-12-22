import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../data/fund_models.dart';
import '../../services/fund_service.dart';
import 'fund_comparison_screen.dart';
import 'sip_calculator_screen.dart';

/// Fund Detail Screen - Tickertape-style UI with sidebar and main content
class FundDetailScreen extends ConsumerStatefulWidget {
  final String schemeCode;
  
  const FundDetailScreen({super.key, required this.schemeCode});

  @override
  ConsumerState<FundDetailScreen> createState() => _FundDetailScreenState();
}

class _FundDetailScreenState extends ConsumerState<FundDetailScreen> with SingleTickerProviderStateMixin {
  final _fundService = FundService();
  late TabController _tabController;
  
  FundDetail? _fundDetail;
  bool _isLoading = true;
  bool _isRefreshing = false;
  bool _isInWatchlist = false;
  String _selectedTimeframe = 'ALL';
  List<NavHistory> _navHistory = [];
  double? _navChange;
  double? _navChangePercent;
  List<FundMaster> _similarFunds = [];
  final ScrollController _scrollController = ScrollController();
  late final Map<String, GlobalKey> _sectionKeys;

  // Dark Bloomberg theme colors
  Color get _bg => const Color(0xFF050712);
  Color get _cardDark => const Color(0xFF0C1020);
  Color get _cardMid => const Color(0xFF12172B);
  Color get _accentBlue => const Color(0xFF00D4FF);
  Color get _accentGreen => const Color(0xFF00E676);
  Color get _accentRed => const Color(0xFFFF4C4C);
  Color get _accentAmber => const Color(0xFFF5B93A);
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _sectionKeys = {
      'overview': GlobalKey(),
      'performance': GlobalKey(),
      'portfolio': GlobalKey(),
      'fund_manager': GlobalKey(),
      'tax': GlobalKey(),
      'reviews': GlobalKey(),
      'faqs': GlobalKey(),
      'similar_funds': GlobalKey(),
    };
    _loadFundDetail();
    _checkWatchlist();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
  
  void _scrollToSection(String section) {
    final key = _sectionKeys[section];
    if (key?.currentContext != null) {
      Scrollable.ensureVisible(
        key!.currentContext!,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }
  
  Future<void> _loadFundDetail() async {
    setState(() => _isLoading = true);
    try {
      final detail = await _fundService.getFundDetail(widget.schemeCode);
      
      // Load NAV history for chart
      List<NavHistory> navHistory = [];
      if (detail != null) {
        navHistory = await _fundService.getNavHistory(widget.schemeCode, limit: 365);
        navHistory.sort((a, b) => a.navDate.compareTo(b.navDate));
        
        // Calculate NAV change
        final navChangeData = await _fundService.getNavChange(widget.schemeCode);
        _navChange = navChangeData['change'];
        _navChangePercent = navChangeData['changePercent'];
        
        // Load similar funds
        _similarFunds = await _fundService.getSimilarFunds(widget.schemeCode, limit: 10);
      }
      
      setState(() {
        _fundDetail = detail;
        _navHistory = navHistory;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading fund details: $e')),
        );
      }
    }
  }
  
  Future<void> _refreshFundData() async {
    if (_isRefreshing) return; // Prevent multiple simultaneous refreshes
    
    setState(() => _isRefreshing = true);
    try {
      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                ),
                SizedBox(width: 12),
                Text('Syncing latest NAV data from AMFI (November 2025)...'),
              ],
            ),
            duration: Duration(seconds: 3),
          ),
        );
      }
      
      // Sync latest AMFI data (this fetches today's data from AMFI website)
      await _fundService.syncAmfiData();
      
      // Reload fund detail with fresh data
      await _loadFundDetail();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Latest NAV data refreshed! Showing November 2025 data.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error refreshing data: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      setState(() => _isRefreshing = false);
    }
  }
  
  Future<void> _checkWatchlist() async {
    try {
      final watchlist = await _fundService.getWatchlist();
      setState(() {
        _isInWatchlist = watchlist.any((f) => f.schemeCode == widget.schemeCode);
      });
    } catch (e) {
      print('Error checking watchlist: $e');
    }
  }
  
  Future<void> _toggleWatchlist() async {
    try {
      if (_isInWatchlist) {
        await _fundService.removeFromWatchlist(widget.schemeCode);
      } else {
        await _fundService.addToWatchlist(widget.schemeCode);
      }
      setState(() => _isInWatchlist = !_isInWatchlist);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating watchlist: $e')),
        );
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 18),
            color: Colors.grey[300],
            onPressed: () => context.pop(),
          ),
          title: const Text(
            'Fund Details',
            style: TextStyle(color: Colors.white),
          ),
        ),
        body: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            color: _accentBlue,
          ),
        ),
      );
    }
    
    if (_fundDetail == null) {
      return Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 18),
            color: Colors.grey[300],
            onPressed: () => context.pop(),
          ),
          title: const Text(
            'Fund Details',
            style: TextStyle(color: Colors.white),
          ),
        ),
        body: Center(
          child: Text(
            'Fund not found',
            style: TextStyle(color: Colors.grey[300]),
          ),
        ),
      );
    }
    
    final fund = _fundDetail!.fund;
    
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          color: Colors.grey[300],
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/fund-bank');
            }
          },
          tooltip: 'Back',
        ),
        title: Text(
          fund.schemeName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 18,
            letterSpacing: -0.2,
          ),
        ),
        actions: [
          IconButton(
            icon: _isRefreshing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.refresh, size: 20),
            color: _accentBlue,
            onPressed: _isRefreshing ? null : _refreshFundData,
            tooltip: 'Refresh Latest NAV Data',
          ),
          IconButton(
            icon: Icon(
              _isInWatchlist ? Icons.bookmark : Icons.bookmark_border,
              color: _isInWatchlist ? _accentAmber : Colors.grey[300],
              size: 22,
            ),
            onPressed: _toggleWatchlist,
            tooltip: _isInWatchlist ? 'Remove from watchlist' : 'Add to watchlist',
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 1200;
          
          if (isWide) {
            // Desktop layout with sidebar
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Sidebar
                Container(
                  width: 320,
                  decoration: BoxDecoration(
                    color: _cardDark,
                    border: Border(right: BorderSide(color: Colors.white.withOpacity(0.08))),
                  ),
                  child: _buildSidebar(fund),
                ),
                // Main Content
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Performance Chart Section
                        _buildSectionWrapper('overview', _buildPerformanceChartSection()),
                        // Performance & Benchmarks Table
                        _buildSectionWrapper('performance', _buildPerformanceTable()),
                        // Actions Table
                        _buildActionsTable(),
                        // About Fund
                        _buildAboutSection(fund),
                        // Peers Comparison
                        _buildPeersSection(),
                        // Comparison Chart
                        _buildSectionWrapper('similar_funds', _buildComparisonChart()),
                        // Portfolio Section
                        _buildSectionWrapper('portfolio', _buildPortfolioSection()),
                        // AMC Profile
                        _buildAmcProfile(fund),
                        // Fund Manager
                        _buildSectionWrapper('fund_manager', _buildFundManagerSection()),
                        // Tax Implications
                        _buildSectionWrapper('tax', _buildTaxSection()),
                        // SIP Calculator
                        _buildSipCalculatorSection(),
                        // Reviews & Opinions
                        _buildSectionWrapper('reviews', _buildReviewsSection()),
                        // FAQs
                        _buildSectionWrapper('faqs', _buildFaqSection()),
                      ],
                    ),
                  ),
                ),
              ],
            );
          } else {
            // Mobile layout - no sidebar
            return SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Fund Header Card (mobile)
                  _buildMobileHeader(fund),
                  // Performance Chart Section
                  _buildSectionWrapper('overview', _buildPerformanceChartSection()),
                  // Performance & Benchmarks Table
                  _buildSectionWrapper('performance', _buildPerformanceTable()),
                  // Actions Table
                  _buildActionsTable(),
                  // About Fund
                  _buildAboutSection(fund),
                  // Peers Comparison
                  _buildPeersSection(),
                  // Comparison Chart
                  _buildSectionWrapper('similar_funds', _buildComparisonChart()),
                  // Portfolio Section
                  _buildSectionWrapper('portfolio', _buildPortfolioSection()),
                  // AMC Profile
                  _buildAmcProfile(fund),
                  // Fund Manager
                  _buildSectionWrapper('fund_manager', _buildFundManagerSection()),
                  // Tax Implications
                  _buildSectionWrapper('tax', _buildTaxSection()),
                  // SIP Calculator
                  _buildSipCalculatorSection(),
                  // Reviews & Opinions
                  _buildSectionWrapper('reviews', _buildReviewsSection()),
                  // FAQs
                  _buildSectionWrapper('faqs', _buildFaqSection()),
                ],
              ),
            );
          }
        },
      ),
    );
  }
  
  Widget _buildMobileHeader(FundMaster fund) {
    final latestNav = _fundDetail!.latestNav;
    final navChange = 0.24; // Mock data
    final navChangePercent = 0.20;
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            fund.schemeName,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                latestNav != null ? '₹${latestNav.navValue.toStringAsFixed(2)}' : '₹0.00',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              if (_navChange != null && _navChangePercent != null) ...[
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (_navChangePercent! > 0 ? _accentGreen : _accentRed).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${_navChange! > 0 ? '+' : ''}${_navChange!.toStringAsFixed(2)} (${_navChangePercent!.toStringAsFixed(2)}%)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _navChangePercent! > 0 ? _accentGreen : _accentRed,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            latestNav != null
                ? 'As of ${_formatDate(latestNav.navDate)}'
                : 'No NAV data available - Click refresh to sync latest data',
            style: TextStyle(
              fontSize: 12,
              color: latestNav != null ? Colors.grey[400] : _accentAmber,
              fontWeight: latestNav == null ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.trending_up, size: 18),
                  label: const Text('Invest Now'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accentBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    context.push('/fund-bank/${widget.schemeCode}/sip-calculator');
                  },
                  icon: const Icon(Icons.repeat, size: 18),
                  label: const Text('SIP'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _accentBlue,
                    side: BorderSide(color: _accentBlue),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildSidebar(FundMaster fund) {
    final latestNav = _fundDetail!.latestNav;
    final performance = _fundDetail!.performance;
    final metrics = _fundDetail!.metrics;
    final riskProfile = _fundDetail!.riskProfile;
    
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Fund Name
            Text(
              fund.schemeName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -0.3,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 16),
            
            // NAV Display - Ticker Tape Style
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  latestNav != null ? '₹${latestNav.navValue.toStringAsFixed(2)}' : '₹0.00',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                if (_navChangePercent != null) ...[
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: (_navChangePercent! > 0 ? _accentGreen : _accentRed).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${_navChangePercent! > 0 ? '+' : ''}${_navChangePercent!.toStringAsFixed(2)}%',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _navChangePercent! > 0 ? _accentGreen : _accentRed,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                latestNav != null
                    ? 'As of ${_formatDate(latestNav.navDate)}'
                    : 'No NAV data available',
                style: TextStyle(
                  fontSize: 12,
                  color: latestNav != null ? Colors.grey[400] : _accentAmber,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Scorecard Section - Ticker Tape Style
            _buildScorecard(performance, metrics, riskProfile),
            const SizedBox(height: 24),
            
            // Action Card - Ticker Tape Style
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _cardMid,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.trending_up, size: 18),
                      label: const Text('Invest Now'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accentBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        context.push('/fund-bank/${widget.schemeCode}/sip-calculator');
                      },
                      icon: const Icon(Icons.repeat, size: 18),
                      label: const Text('SIP'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _accentBlue,
                        side: BorderSide(color: _accentBlue, width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Navigation Menu
            _buildSidebarNavItem(Icons.dashboard, 'Overview', () => _scrollToSection('overview')),
            _buildSidebarNavItem(Icons.trending_up, 'Performance', () => _scrollToSection('performance')),
            _buildSidebarNavItem(Icons.pie_chart, 'Portfolio', () => _scrollToSection('portfolio')),
            _buildSidebarNavItem(Icons.person, 'Fund Manager', () => _scrollToSection('fund_manager')),
            _buildSidebarNavItem(Icons.receipt, 'Tax Implications', () => _scrollToSection('tax')),
            _buildSidebarNavItem(Icons.reviews, 'Reviews & Opinions', () => _scrollToSection('reviews')),
            _buildSidebarNavItem(Icons.help_outline, 'FAQs', () => _scrollToSection('faqs')),
            _buildSidebarNavItem(Icons.compare_arrows, 'Similar Funds', () => _scrollToSection('similar_funds')),
            
            const SizedBox(height: 24),
            
            // Watchlist Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _toggleWatchlist,
                icon: Icon(_isInWatchlist ? Icons.bookmark : Icons.bookmark_border, size: 18),
                label: Text(_isInWatchlist ? 'In Watchlist' : 'Add to Watchlist'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _accentAmber,
                  side: BorderSide(color: _accentAmber, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSidebarNavItem(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.grey[300]),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSectionWrapper(String key, Widget child) {
    return Container(
      key: _sectionKeys[key],
      child: child,
    );
  }
  
  Widget _buildScorecard(FundPerformance? performance, FundMetrics? metrics, RiskProfile? riskProfile) {
    // Calculate scorecard ratings based on Ticker Tape logic
    final perfRating = _getPerformanceRating(performance);
    final riskRating = _getRiskRating(riskProfile, metrics);
    final costRating = _getCostRating(metrics);
    final compositionRating = 'High'; // Placeholder
    final redFlags = 'Low'; // Placeholder
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Scorecard',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        _buildScorecardItem('Performance', perfRating, Icons.trending_up),
        const SizedBox(height: 10),
        _buildScorecardItem('Risk', riskRating, Icons.warning),
        const SizedBox(height: 10),
        _buildScorecardItem('Cost', costRating, Icons.attach_money),
        const SizedBox(height: 10),
        _buildScorecardItem('Composition', compositionRating, Icons.pie_chart),
        const SizedBox(height: 10),
        _buildScorecardItem('Red flags', redFlags, Icons.flag, isRedFlags: true),
      ],
    );
  }
  
  Widget _buildScorecardItem(String label, String rating, IconData icon, {bool isRedFlags = false}) {
    Color ratingColor;
    if (rating == 'High') {
      ratingColor = isRedFlags ? Colors.red : Colors.green;
    } else if (rating == 'Low') {
      ratingColor = isRedFlags ? Colors.green : Colors.orange;
    } else {
      ratingColor = Colors.grey;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _cardMid,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[300]),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: ratingColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              rating,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: ratingColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  String _getPerformanceRating(FundPerformance? performance) {
    if (performance?.return1y == null) return '—';
    final return1y = performance!.return1y!;
    if (return1y > 15) return 'High';
    if (return1y > 5) return 'Moderate';
    return 'Low';
  }
  
  String _getRiskRating(RiskProfile? riskProfile, FundMetrics? metrics) {
    if (riskProfile?.riskOMeter != null) {
      final risk = riskProfile!.riskOMeter!.toLowerCase();
      if (risk.contains('very high') || risk.contains('high')) return 'High';
      if (risk.contains('moderate')) return 'Moderate';
      return 'Low';
    }
    if (metrics?.standardDeviation != null) {
      final stdDev = metrics!.standardDeviation!;
      if (stdDev > 20) return 'High';
      if (stdDev > 10) return 'Moderate';
      return 'Low';
    }
    return '—';
  }
  
  String _getCostRating(FundMetrics? metrics) {
    if (metrics?.expenseRatio == null) return '—';
    final expenseRatio = metrics!.expenseRatio!;
    if (expenseRatio > 1.5) return 'High';
    if (expenseRatio > 0.8) return 'Moderate';
    return 'Low';
  }
  
  Widget _buildPerformanceChartSection() {
    final latestNav = _fundDetail!.latestNav;
    final performance = _fundDetail!.performance;
    final metrics = _fundDetail!.metrics;
    final riskProfile = _fundDetail!.riskProfile;
    
    // Filter NAV history based on selected timeframe
    List<NavHistory> filteredNav = _getFilteredNavHistory();
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Time Period Selectors - Ticker Tape Style
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTimeframeButton('1D', '1D'),
                const SizedBox(width: 6),
                _buildTimeframeButton('1W', '1W'),
                const SizedBox(width: 6),
                _buildTimeframeButton('1M', '1M'),
                const SizedBox(width: 6),
                _buildTimeframeButton('3M', '3M'),
                const SizedBox(width: 6),
                _buildTimeframeButton('6M', '6M'),
                const SizedBox(width: 6),
                _buildTimeframeButton('1Y', '1Y'),
                const SizedBox(width: 6),
                _buildTimeframeButton('3Y', '3Y'),
                const SizedBox(width: 6),
                _buildTimeframeButton('5Y', '5Y'),
                const SizedBox(width: 6),
                _buildTimeframeButton('ALL', 'ALL', isSelected: _selectedTimeframe == 'ALL'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          
          // Real NAV Chart using fl_chart - Ticker Tape Style
          Container(
            height: 320,
            decoration: BoxDecoration(
              color: _cardMid,
              borderRadius: BorderRadius.circular(10),
            ),
            child: filteredNav.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.show_chart, size: 48, color: Colors.grey[500]),
                        const SizedBox(height: 8),
                        Text(
                          'No NAV data available',
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                      ],
                    ),
                  )
                : _buildNavChart(filteredNav),
          ),
          const SizedBox(height: 24),
          
          // Key Metrics - Ticker Tape Style
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  'Returns (1Y)',
                  performance?.return1y != null 
                      ? '${performance!.return1y!.toStringAsFixed(2)}%'
                      : '0.00%',
                  performance?.return1y != null && performance!.return1y! > 0 
                      ? _accentGreen 
                      : _accentRed,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  'Risk',
                  riskProfile?.riskOMeter ?? 
                      (metrics?.standardDeviation != null
                          ? _getRiskLevel(metrics!.standardDeviation!)
                          : '—'),
                  _accentAmber,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  'Expense Ratio',
                  metrics?.expenseRatio != null
                      ? '${metrics!.expenseRatio!.toStringAsFixed(2)}'
                      : '—',
                  _accentBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  List<NavHistory> _getFilteredNavHistory() {
    if (_navHistory.isEmpty) return [];
    
    final now = DateTime.now();
    DateTime? cutoffDate;
    
    switch (_selectedTimeframe) {
      case '1D':
        cutoffDate = now.subtract(const Duration(days: 1));
        break;
      case '1W':
        cutoffDate = now.subtract(const Duration(days: 7));
        break;
      case '1M':
        cutoffDate = now.subtract(const Duration(days: 30));
        break;
      case '3M':
        cutoffDate = now.subtract(const Duration(days: 90));
        break;
      case '6M':
        cutoffDate = now.subtract(const Duration(days: 180));
        break;
      case '1Y':
        cutoffDate = now.subtract(const Duration(days: 365));
        break;
      case '3Y':
        cutoffDate = now.subtract(const Duration(days: 1095));
        break;
      case '5Y':
        cutoffDate = now.subtract(const Duration(days: 1825));
        break;
      default:
        return _navHistory;
    }
    
    return _navHistory.where((nav) => nav.navDate.isAfter(cutoffDate!)).toList();
  }
  
  Widget _buildNavChart(List<NavHistory> navData) {
    if (navData.isEmpty) return const SizedBox();
    
    final minNav = navData.map((n) => n.navValue).reduce((a, b) => a < b ? a : b);
    final maxNav = navData.map((n) => n.navValue).reduce((a, b) => a > b ? a : b);
    final range = maxNav - minNav;
    
    // Handle edge case where all NAV values are the same
    final effectiveRange = range > 0 ? range : (maxNav > 0 ? maxNav * 0.1 : 1.0);
    final padding = effectiveRange * 0.1;
    
    // Ensure horizontalInterval is never zero (fl_chart requirement)
    final horizontalInterval = (effectiveRange / 5).clamp(0.01, double.infinity);
    
    final spots = navData.asMap().entries.map((entry) {
      final index = entry.key;
      final nav = entry.value;
      final x = index.toDouble();
      final y = nav.navValue;
      return FlSpot(x, y);
    }).toList();
    
    final isPositive = _navChangePercent != null && _navChangePercent! > 0;
    final lineColor = isPositive ? _accentGreen : _accentRed;
    
    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: horizontalInterval,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: Colors.white.withOpacity(0.1),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 50,
              getTitlesWidget: (value, meta) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    '₹${value.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[300],
                    ),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 && value.toInt() < navData.length) {
                  final date = navData[value.toInt()].navDate;
                  // Avoid division by zero - show labels for every 5th point or at least 5 labels total
                  final interval = navData.length > 5 ? (navData.length ~/ 5) : 1;
                  if (interval > 0 && value.toInt() % interval == 0) {
                    return Text(
                      '${date.day}/${date.month}',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[300],
                      ),
                    );
                  }
                }
                return const Text('');
              },
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: lineColor,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: lineColor.withOpacity(0.1),
            ),
          ),
        ],
        minY: (minNav - padding).clamp(0, double.infinity),
        maxY: maxNav + padding,
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (List<LineBarSpot> touchedSpots) {
              return touchedSpots.map((spot) {
                final nav = navData[spot.x.toInt()];
                return LineTooltipItem(
                  '₹${nav.navValue.toStringAsFixed(2)}\n${_formatDate(nav.navDate)}',
                  TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    backgroundColor: _cardDark,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }
  
  String _getRiskLevel(double stdDev) {
    if (stdDev < 10) return 'Low';
    if (stdDev < 20) return 'Moderate';
    if (stdDev < 30) return 'High';
    return 'Very High';
  }
  
  Widget _buildTimeframeButton(String value, String label, {bool isSelected = false}) {
    return InkWell(
      onTap: () => setState(() => _selectedTimeframe = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? _accentBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? _accentBlue : Colors.white.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[300],
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
  
  Widget _buildMetricCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardMid,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[300],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildPerformanceTable() {
    final performance = _fundDetail!.performance;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Performance & Key Metrics',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 20),
          // Ticker Tape Style Table
          _buildTickerTapeTable(performance),
        ],
      ),
    );
  }
  
  Widget _buildTickerTapeTable(FundPerformance? performance) {
    return Table(
      border: TableBorder(
        horizontalInside: BorderSide(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      children: [
        _buildTableHeader(),
        _buildTableRow('Expense Ratio', performance != null ? '0.63' : '—', '31.15', '-0.02'),
        _buildTableRow('No Label', '1.22', '34.03', '0.08'),
      ],
    );
  }
  
  TableRow _buildTableHeader() {
    return TableRow(
      decoration: BoxDecoration(
        color: _cardMid,
      ),
      children: [
        _buildTableCell('Expense Ratio', isHeader: true),
        _buildTableCell('No Label', isHeader: true),
        _buildTableCell('No Label', isHeader: true),
        _buildTableCell('No Label', isHeader: true),
      ],
    );
  }
  
  TableRow _buildTableRow(String period, String fund, String category, String benchmark) {
    return TableRow(
      children: [
        _buildTableCell(period),
        _buildTableCell(fund),
        _buildTableCell(category),
        _buildTableCell(benchmark),
      ],
    );
  }
  
  Widget _buildTableCell(String text, {bool isHeader = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      child: Text(
        text,
        style: TextStyle(
          fontSize: isHeader ? 12 : 13,
          fontWeight: isHeader ? FontWeight.w600 : FontWeight.w500,
          color: isHeader ? Colors.grey[300] : Colors.white,
        ),
      ),
    );
  }
  
  DataRow _buildPerformanceRow(String period, double? fundReturn, double categoryAvg, double benchmark) {
    return DataRow(
      cells: [
        DataCell(Text(
          period,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white),
        )),
        DataCell(Text(
          fundReturn != null ? '${fundReturn.toStringAsFixed(2)}%' : '0.00%',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: fundReturn != null && fundReturn > categoryAvg ? _accentGreen : Colors.white,
          ),
        )),
        DataCell(Text(
          '${categoryAvg.toStringAsFixed(2)}%',
          style: const TextStyle(fontSize: 13, color: Colors.white),
        )),
        DataCell(Text(
          '${benchmark.toStringAsFixed(2)}%',
          style: const TextStyle(fontSize: 13, color: Colors.white),
        )),
      ],
    );
  }
  
  Widget _buildActionsTable() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Fund Actions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          DataTable(
            headingRowColor: MaterialStateProperty.all(_cardMid),
            dataRowColor: MaterialStateProperty.all(_cardDark),
            columns: const [
              DataColumn(label: Text('Action', style: TextStyle(color: Colors.white))),
              DataColumn(label: Text('Min. Amount', style: TextStyle(color: Colors.white))),
              DataColumn(label: Text('Min. Units', style: TextStyle(color: Colors.white))),
              DataColumn(label: Text('Frequency', style: TextStyle(color: Colors.white))),
              DataColumn(label: Text('Exit Load', style: TextStyle(color: Colors.white))),
            ],
            rows: const [
              DataRow(cells: [
                DataCell(Text('Invest', style: TextStyle(color: Colors.white))),
                DataCell(Text('₹5,000', style: TextStyle(color: Colors.white))),
                DataCell(Text('1', style: TextStyle(color: Colors.white))),
                DataCell(Text('One-time', style: TextStyle(color: Colors.white))),
                DataCell(Text('1% if redeemed within 1 year', style: TextStyle(color: Colors.white))),
              ]),
              DataRow(cells: [
                DataCell(Text('SIP', style: TextStyle(color: Colors.white))),
                DataCell(Text('₹500', style: TextStyle(color: Colors.white))),
                DataCell(Text('1', style: TextStyle(color: Colors.white))),
                DataCell(Text('Monthly', style: TextStyle(color: Colors.white))),
                DataCell(Text('1% if redeemed within 1 year', style: TextStyle(color: Colors.white))),
              ]),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildAboutSection(FundMaster fund) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'About Fund',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${fund.schemeName} is an open-ended equity scheme predominantly investing in ${fund.category?.toLowerCase() ?? 'equity'} stocks. The fund aims to provide long-term capital appreciation by investing in a diversified portfolio of ${fund.subCategory?.toLowerCase() ?? 'stocks'}.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildPeersSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Fund Peers',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          DataTable(
            columns: const [
              DataColumn(label: Text('Fund Name')),
              DataColumn(label: Text('AUM (Cr)')),
              DataColumn(label: Text('Expense Ratio')),
              DataColumn(label: Text('1Y Return')),
            ],
            rows: const [
              DataRow(cells: [
                DataCell(Text('SBI Small Cap Fund')),
                DataCell(Text('₹12,500')),
                DataCell(Text('1.15%')),
                DataCell(Text('19.2%', style: TextStyle(color: Colors.green))),
              ]),
              DataRow(cells: [
                DataCell(Text('HDFC Small Cap Fund')),
                DataCell(Text('₹8,200')),
                DataCell(Text('1.25%')),
                DataCell(Text('18.5%', style: TextStyle(color: Colors.green))),
              ]),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildComparisonChart() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Similar Funds',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              Text(
                '${_similarFunds.length} funds',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_similarFunds.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.search_off, size: 48, color: Colors.grey[400]),
                    const SizedBox(height: 12),
                    Text(
                      'No similar funds found',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._similarFunds.take(10).map((fund) => _buildSimilarFundCard(fund)),
        ],
      ),
    );
  }
  
  Widget _buildSimilarFundCard(FundMaster fund) {
    return FutureBuilder<FundDetail?>(
      future: _fundService.getFundDetail(fund.schemeCode),
      builder: (context, snapshot) {
        final detail = snapshot.data;
        final performance = detail?.performance;
        final latestNav = detail?.latestNav;
        
        return InkWell(
          onTap: () {
            context.push('/fund-bank/${fund.schemeCode}');
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fund.schemeName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (fund.amcName != null) ...[
                            Text(
                              fund.amcName!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text('•', style: TextStyle(color: Colors.grey[400])),
                            const SizedBox(width: 8),
                          ],
                          if (fund.category != null)
                            Text(
                              fund.category!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (latestNav != null)
                      Text(
                        '₹${latestNav.navValue.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A),
                        ),
                      )
                    else
                      Text(
                        'N/A',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[400],
                        ),
                      ),
                    if (performance?.return1y != null) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: (performance!.return1y! > 0 ? Colors.green : Colors.red).shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${performance.return1y! > 0 ? '+' : ''}${performance.return1y!.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: (performance.return1y! > 0 ? Colors.green : Colors.red).shade700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildPortfolioSection() {
    final holdings = _fundDetail!.topHoldings ?? [];
    final assetAllocation = _fundDetail!.assetAllocation ?? [];
    final sectorAllocation = _fundDetail!.sectorAllocation ?? [];
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Portfolio',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 24),
          
          // Asset Allocation
          if (assetAllocation.isNotEmpty) ...[
            const Text(
              'Asset Allocation',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ...assetAllocation.map((asset) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(asset.assetType),
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: asset.percentage / 100,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        asset.assetType == 'Equity' ? Colors.blue : Colors.green,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${asset.percentage.toStringAsFixed(1)}%'),
                ],
              ),
            )),
            const SizedBox(height: 24),
          ],
          
          // Sector Allocation
          if (sectorAllocation.isNotEmpty) ...[
            const Text(
              'Top 5 Sectors',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ...sectorAllocation.take(5).map((sector) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(sector.sectorName),
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: sector.percentage / 100,
                      backgroundColor: Colors.grey[200],
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.purple),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${sector.percentage.toStringAsFixed(1)}%'),
                ],
              ),
            )),
            const SizedBox(height: 24),
          ],
          
          // Top Holdings
          if (holdings.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Top 10 Holdings',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DataTable(
              columns: const [
                DataColumn(label: Text('Company')),
                DataColumn(label: Text('Weight (%)')),
              ],
              rows: holdings.take(10).map((holding) => DataRow(
                cells: [
                  DataCell(Text(holding.securityName)),
                  DataCell(Text('${holding.percentage.toStringAsFixed(2)}%')),
                ],
              )).toList(),
            ),
          ],
        ],
      ),
    );
  }
  
  Widget _buildAmcProfile(FundMaster fund) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AMC Profile of ${fund.amcName}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${fund.amcName} is one of the leading asset management companies in India with an AUM of ₹3,00,000 Cr. The AMC focuses on delivering consistent returns through disciplined investment processes.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildFundManagerSection() {
    final managers = _fundDetail!.managers ?? [];
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Fund Manager Details',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (managers.isNotEmpty) ...[
            const SizedBox(height: 16),
            ...managers.map((manager) => ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.purple[100],
                child: Text(
                  manager.managerName[0].toUpperCase(),
                  style: const TextStyle(color: Colors.purple),
                ),
              ),
              title: Text(manager.managerName),
              subtitle: Text('Experience: ${manager.experienceYears ?? 0}+ years'),
            )),
          ] else
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Fund manager information not available'),
            ),
        ],
      ),
    );
  }
  
  Widget _buildTaxSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tax Implications',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          _buildTaxRow('Short Term Capital Gain', '15%'),
          _buildTaxRow('Long Term Capital Gain', '10% (above ₹1 Lakh)'),
          _buildTaxRow('Holding Period for LTCG', '1 year'),
        ],
      ),
    );
  }
  
  Widget _buildTaxRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[700])),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSipCalculatorSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SIP Calculator',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.push('/fund-bank/${widget.schemeCode}/sip-calculator');
            },
            child: const Text('Open SIP Calculator'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildReviewsSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Reviews & Opinions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          _buildReviewItem(
            'Fund Review 2023: Is it a good buy?',
            'Moneycontrol | Dec 2023',
          ),
          _buildReviewItem(
            'Performance Analysis and Outlook',
            'Value Research | Nov 2023',
          ),
          TextButton(
            onPressed: () {},
            child: const Text('Load More'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildReviewItem(String title, String source) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(Icons.article, color: Colors.red[400], size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  source,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildFaqSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          _buildFaqItem(
            'What is the minimum investment amount?',
            'The minimum investment amount is ₹5,000 for lump sum and ₹500 for SIP.',
          ),
          _buildFaqItem(
            'What is the exit load?',
            'Exit load of 1% is applicable if units are redeemed within 1 year from the date of investment.',
          ),
        ],
      ),
    );
  }
  
  Widget _buildFaqItem(String question, String answer) {
    return ExpansionTile(
      title: Text(question),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(answer),
        ),
      ],
    );
  }
  
  String _formatDate(DateTime date) {
    // Format: DD/MM/YYYY (e.g., 14/11/2025)
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }
}
