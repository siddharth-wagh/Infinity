import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';
import '../../services/market_news_service.dart';
import '../../shared/universal_original_wrapper.dart';

/// Full page Market News Screen with categorized sections
class MarketNewsPage extends ConsumerStatefulWidget {
  const MarketNewsPage({super.key});

  @override
  ConsumerState<MarketNewsPage> createState() => _MarketNewsPageState();
}

class _MarketNewsPageState extends ConsumerState<MarketNewsPage>
    with SingleTickerProviderStateMixin {
  List<MarketNewsItem> _allNews = [];
  bool _isLoading = true;
  bool _hasError = false;
  late TabController _tabController;

  // Segregated news by category
  List<MarketNewsItem> _indianMarkets = [];
  List<MarketNewsItem> _globalMarkets = [];
  List<MarketNewsItem> _commodities = [];
  List<MarketNewsItem> _policy = [];
  List<MarketNewsItem> _tech = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _fetchNews();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchNews() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final news = await MarketNewsService.fetchMarketNews();
      
      // Segregate news by category based on keywords
      _indianMarkets = [];
      _globalMarkets = [];
      _commodities = [];
      _policy = [];
      _tech = [];

      for (var item in news) {
        final title = item.title.toLowerCase();
        final description = item.description.toLowerCase();
        final source = item.source.toLowerCase();

        if (title.contains('sensex') ||
            title.contains('nifty') ||
            title.contains('bse') ||
            title.contains('nse') ||
            title.contains('indian') ||
            source.contains('moneycontrol') ||
            source.contains('economic times')) {
          _indianMarkets.add(item);
        } else if (title.contains('oil') ||
            title.contains('crude') ||
            title.contains('gold') ||
            title.contains('silver') ||
            title.contains('commodity')) {
          _commodities.add(item);
        } else if (title.contains('rbi') ||
            title.contains('fed') ||
            title.contains('repo') ||
            title.contains('interest rate') ||
            title.contains('policy')) {
          _policy.add(item);
        } else if (title.contains('tech') ||
            title.contains('it') ||
            title.contains('software') ||
            source.contains('tech')) {
          _tech.add(item);
        } else {
          _globalMarkets.add(item);
        }
      }

      // Ensure all categories have at least some items
      if (_indianMarkets.isEmpty) {
        _indianMarkets = news.take(2).toList();
      }
      if (_globalMarkets.isEmpty && news.length > 2) {
        _globalMarkets = news.skip(2).take(2).toList();
      }
      if (_commodities.isEmpty && news.length > 4) {
        _commodities = news.skip(4).take(1).toList();
      }

      setState(() {
        _allNews = news;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _openUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open link: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return UniversalOriginalWrapper.full(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/');
              }
            },
          ),
          title: const Row(
            children: [
              Text('📈', style: TextStyle(fontSize: 24)),
              SizedBox(width: 12),
              Text(
                'Market Highlights',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
              onPressed: _isLoading ? null : _fetchNews,
              tooltip: 'Refresh News',
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            labelColor: const Color(0xFF5A4FF3),
            unselectedLabelColor: Colors.grey[600],
            indicatorColor: const Color(0xFF5A4FF3),
            tabs: const [
              Tab(text: '🇮🇳 Indian Markets'),
              Tab(text: '🌍 Global Markets'),
              Tab(text: '🛢️ Commodities'),
              Tab(text: '🏛️ Policy & Rates'),
              Tab(text: '💻 Tech & IT'),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5A4FF3)),
                ),
              )
            : _hasError
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Color(0xFF64748B),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Unable to fetch news',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _fetchNews,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      // Daily Quote Banner
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFF5A4FF3),
                              const Color(0xFFFF6584),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Text('💡', style: TextStyle(fontSize: 24)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '"${MarketNewsService.getDailyQuote()}"',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.white,
                                  fontFamily: 'Inter',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // News Content
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildNewsList(_indianMarkets),
                            _buildNewsList(_globalMarkets),
                            _buildNewsList(_commodities),
                            _buildNewsList(_policy),
                            _buildNewsList(_tech),
                          ],
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _buildNewsList(List<MarketNewsItem> items) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.article_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No news in this category',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildNewsCard(item);
      },
    );
  }

  Widget _buildNewsCard(MarketNewsItem item) {
    DateTime? publishedDate;
    try {
      publishedDate = DateTime.parse(item.publishedAt);
    } catch (e) {
      publishedDate = DateTime.now();
    }

    final timeAgo = _getTimeAgo(publishedDate);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      constraints: const BoxConstraints(maxHeight: double.infinity),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: const Color(0xFF5A4FF3).withOpacity(0.1),
        ),
      ),
      child: InkWell(
        onTap: () => _openUrl(item.url),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5A4FF3).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.source,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF5A4FF3),
                          fontFamily: 'Inter',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      timeAgo,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontFamily: 'Inter',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                  fontFamily: 'Poppins',
                  height: 1.3,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              if (item.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  item.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    fontFamily: 'Inter',
                    height: 1.5,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => _openUrl(item.url),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('Read More'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF5A4FF3),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Inter',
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

  String _getTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}






















