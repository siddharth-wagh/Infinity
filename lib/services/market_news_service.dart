import 'dart:convert';
import 'package:http/http.dart' as http;

/// Service for fetching financial market news
class MarketNewsService {
  // Fallback API endpoints (using free tiers)
  static const String _newsApiUrl = 'https://newsapi.org/v2/top-headlines';
  static const String _finnhubUrl = 'https://finnhub.io/api/v1/news';
  
  // API keys - using NewsAPI for financial news
  static const String _newsApiKey = 'f28992f0257446cea307eeff0a238608';
  static const String? _finnhubApiKey = null; // Optional backup

  /// Fetch market news from API with fallback
  static Future<List<MarketNewsItem>> fetchMarketNews() async {
    try {
      // Fetch from multiple NewsAPI sources to get comprehensive financial news
      final allNews = <MarketNewsItem>[];
      
      // 1. Indian Business & Finance headlines (most relevant)
      final businessNews = await _fetchFromNewsAPI(category: 'business', country: 'in');
      allNews.addAll(businessNews);
      
      // 2. Mutual Funds & AMFI specific news (CRITICAL for MFDs)
      final mfNews = await _fetchFromNewsAPIWithQuery(
        query: '(mutual fund OR mutual funds OR AMFI OR asset management) AND (India OR Indian)',
        relevance: 'high',
      );
      allNews.addAll(mfNews);
      
      // 3. SIP & AUM specific news
      final sipAumNews = await _fetchFromNewsAPIWithQuery(
        query: '(SIP OR systematic investment plan OR AUM OR assets under management) AND India',
        relevance: 'high',
      );
      allNews.addAll(sipAumNews);
      
      // 4. Indian Stock Markets (NSE, BSE, Sensex, Nifty)
      final stockNews = await _fetchFromNewsAPIWithQuery(
        query: '(NSE OR BSE OR Sensex OR Nifty OR Nifty50 OR stock market) AND India',
        relevance: 'high',
      );
      allNews.addAll(stockNews);
      
      // 5. RBI & Monetary Policy (affects MF rates)
      final rbiNews = await _fetchFromNewsAPIWithQuery(
        query: '(RBI OR Reserve Bank of India OR repo rate OR reverse repo OR monetary policy) AND India',
        relevance: 'high',
      );
      allNews.addAll(rbiNews);
      
      // 6. SEBI & Regulations (important for MF industry)
      final sebiNews = await _fetchFromNewsAPIWithQuery(
        query: '(SEBI OR Securities and Exchange Board OR mutual fund regulation) AND India',
        relevance: 'high',
      );
      allNews.addAll(sebiNews);
      
      // 7. Financial Planning & Investment (for advisors)
      final financialPlanningNews = await _fetchFromNewsAPIWithQuery(
        query: '(financial planning OR investment advisor OR wealth management OR portfolio) AND India',
        relevance: 'medium',
      );
      allNews.addAll(financialPlanningNews);
      
      // Filter for relevance - remove non-financial news
      final relevantNews = allNews.where((item) {
        final titleLower = item.title.toLowerCase();
        final descLower = item.description.toLowerCase();
        
        // EXCLUDE keywords (politics, international non-financial news)
        final excludeKeywords = [
          'china', 'russia', 'ukraine', 'war', 'election', 'political', 'diplomatic',
          'sanction', 'trump', 'biden', 'putin', 'xi jinping', 'sports', 'cricket',
          'football', 'entertainment', 'movie', 'bollywood', 'hollywood', 'celebrity',
          'weather', 'climate', 'environment', 'health', 'covid', 'pandemic',
        ];
        
        // If title contains exclude keywords without financial context, exclude it
        final hasExcludeKeyword = excludeKeywords.any((keyword) => 
          titleLower.contains(keyword) || descLower.contains(keyword));
        
        // Keywords that indicate financial/MF relevance (must have at least one)
        final relevantKeywords = [
          'mutual fund', 'sip', 'aum', 'amfi', 'nse', 'bse', 'sensex', 'nifty',
          'stock', 'market', 'investment', 'finance', 'financial', 'rbi', 'sebi',
          'portfolio', 'asset', 'equity', 'debt', 'mf', 'fund', 'advisor', 'wealth',
          'repo rate', 'interest rate', 'monetary', 'policy', 'regulation',
          'nav', 'fund house', 'asset manager', 'fii', 'dii', 'fdi', 'indian stock',
          'indian market', 'indian equity', 'indian mutual', 'indian investment',
          'rupee', 'rupees', 'crore', 'lakh', 'indian economy', 'gdp', 'inflation',
          'banking', 'bank', 'icici', 'hdfc', 'sbi', 'axis', 'kotak', 'banking',
        ];
        
        // Check if title or description contains relevant keywords
        final hasRelevantKeyword = relevantKeywords.any((keyword) => 
          titleLower.contains(keyword) || descLower.contains(keyword));
        
        // Include if has relevant keyword
        // If it has both exclude and relevant keywords, still include (e.g., "China sanctions affect Indian markets")
        if (hasRelevantKeyword) {
          return true;
        }
        
        // Exclude if no relevant keywords
        return false;
      }).toList();
      
      // Remove duplicates and sort by relevance
      final uniqueNews = <MarketNewsItem>[];
      final seenTitles = <String>{};
      
      for (var item in relevantNews) {
        final titleLower = item.title.toLowerCase();
        if (!seenTitles.contains(titleLower)) {
          seenTitles.add(titleLower);
          uniqueNews.add(item);
        }
      }
      
      // Sort by published date (most recent first)
      uniqueNews.sort((a, b) {
        try {
          final dateA = DateTime.tryParse(a.publishedAt) ?? DateTime(1970);
          final dateB = DateTime.tryParse(b.publishedAt) ?? DateTime(1970);
          return dateB.compareTo(dateA);
        } catch (e) {
          return 0;
        }
      });
      
      // Return top 25 most relevant news items
      if (uniqueNews.isNotEmpty) {
        print('MarketNewsService: Fetched ${uniqueNews.length} relevant financial news items');
        return uniqueNews.take(25).toList();
      }
      
      // Try Finnhub as backup
      if (_finnhubApiKey != null) {
        final finnhubNews = await _fetchFromFinnhub();
        if (finnhubNews.isNotEmpty) return finnhubNews;
      }
    } catch (e) {
      print('Error fetching market news: $e');
    }

    // Return fallback news if all APIs fail
    return _getFallbackNews();
  }

  /// Fetch from NewsAPI with category and country
  static Future<List<MarketNewsItem>> _fetchFromNewsAPI({
    String? category,
    String? country,
  }) async {
    try {
      var url = '$_newsApiUrl?language=en&apiKey=$_newsApiKey';
      if (category != null) url += '&category=$category';
      if (country != null) url += '&country=$country';
      
      final uri = Uri.parse(url);
      final response = await http.get(uri).timeout(
        const Duration(seconds: 8),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final articles = data['articles'] as List?;

        if (articles != null && articles.isNotEmpty) {
          return articles
              .where((article) => 
                  article['title'] != null && 
                  article['title'] != '[Removed]' &&
                  article['url'] != null)
              .map((article) => MarketNewsItem(
                    title: article['title'] ?? 'Market Update',
                    source: article['source']?['name'] ?? 'Financial News',
                    description: article['description'] ?? '',
                    url: article['url'] ?? '',
                    publishedAt: article['publishedAt'] ?? DateTime.now().toIso8601String(),
                  ))
              .toList();
        }
      } else {
        print('NewsAPI error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('NewsAPI fetch error: $e');
    }
    return [];
  }

  /// Fetch from NewsAPI with specific query (for financial/MFD-related news)
  static Future<List<MarketNewsItem>> _fetchFromNewsAPIWithQuery({
    required String query,
    String relevance = 'high',
  }) async {
    try {
      // Use more targeted parameters for better results
      final url = Uri.parse(
        'https://newsapi.org/v2/everything',
      ).replace(queryParameters: {
        'q': query,
        'language': 'en',
        'sortBy': 'relevancy', // Changed from 'publishedAt' to 'relevancy' for better matching
        'pageSize': relevance == 'high' ? '15' : '10', // More results for high relevance queries
        'apiKey': _newsApiKey,
        'from': DateTime.now().subtract(const Duration(days: 7)).toIso8601String().split('T')[0], // Last 7 days only
      });
      
      final response = await http.get(url).timeout(
        const Duration(seconds: 10), // Increased timeout for better queries
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final articles = data['articles'] as List?;

        if (articles != null && articles.isNotEmpty) {
          return articles
              .where((article) => 
                  article['title'] != null && 
                  article['title'] != '[Removed]' &&
                  article['url'] != null)
              .map((article) => MarketNewsItem(
                    title: article['title'] ?? 'Market Update',
                    source: article['source']?['name'] ?? 'Financial News',
                    description: article['description'] ?? '',
                    url: article['url'] ?? '',
                    publishedAt: article['publishedAt'] ?? DateTime.now().toIso8601String(),
                  ))
              .toList();
        }
      } else {
        print('NewsAPI query error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('NewsAPI query fetch error: $e');
    }
    return [];
  }

  /// Fetch from Finnhub
  static Future<List<MarketNewsItem>> _fetchFromFinnhub() async {
    try {
      final url = Uri.parse(
        '$_finnhubUrl?category=general&token=$_finnhubApiKey',
      );
      final response = await http.get(url).timeout(
        const Duration(seconds: 5),
      );

      if (response.statusCode == 200) {
        final articles = json.decode(response.body) as List?;

        if (articles != null && articles.isNotEmpty) {
          return articles
              .take(5)
              .map((article) => MarketNewsItem(
                    title: article['headline'] ?? 'Market Update',
                    source: article['source'] ?? 'Financial News',
                    description: article['summary'] ?? '',
                    url: article['url'] ?? '',
                    publishedAt: article['datetime']?.toString() ?? '',
                  ))
              .toList();
        }
      }
    } catch (e) {
      print('Finnhub fetch error: $e');
    }
    return [];
  }

  /// Get fallback curated news (MFD-relevant financial news)
  static List<MarketNewsItem> _getFallbackNews() {
    return [
      MarketNewsItem(
        title: 'Sensex closes higher; Nifty above 19,500 amid strong MF inflows',
        source: 'Moneycontrol',
        description:
            'Indian equity markets rallied on positive global cues. Mutual fund inflows remain strong with SIP contributions hitting new highs.',
        url: 'https://www.moneycontrol.com',
        publishedAt: DateTime.now().toIso8601String(),
      ),
      MarketNewsItem(
        title: 'RBI likely to maintain repo rate amid inflation control',
        source: 'Economic Times',
        description:
            'The Reserve Bank of India is expected to keep interest rates unchanged in the upcoming monetary policy review, affecting debt fund returns.',
        url: 'https://economictimes.indiatimes.com',
        publishedAt: DateTime.now().toIso8601String(),
      ),
      MarketNewsItem(
        title: 'AMFI data shows strong AUM growth in equity mutual funds',
        source: 'Business Standard',
        description:
            'Asset Management Companies report healthy growth in assets under management, with equity funds leading the surge.',
        url: 'https://www.business-standard.com',
        publishedAt: DateTime.now().toIso8601String(),
      ),
      MarketNewsItem(
        title: 'SEBI tightens regulations for mutual fund distributors',
        source: 'Livemint',
        description:
            'The Securities and Exchange Board of India introduces new guidelines for MF advisors and distributors to enhance investor protection.',
        url: 'https://www.livemint.com',
        publishedAt: DateTime.now().toIso8601String(),
      ),
      MarketNewsItem(
        title: 'SIP contributions cross ₹18,000 crore monthly milestone',
        source: 'The Hindu BusinessLine',
        description:
            'Systematic Investment Plan contributions reached a new high, reflecting growing retail investor participation in mutual funds.',
        url: 'https://www.thehindubusinessline.com',
        publishedAt: DateTime.now().toIso8601String(),
      ),
    ];
  }

  /// Get daily market quote
  static String getDailyQuote() {
    final quotes = [
      'The stock market is a device for transferring money from the impatient to the patient.',
      'In the short run, the market is a voting machine, but in the long run, it is a weighing machine.',
      'Risk comes from not knowing what you\'re doing.',
      'The most important quality for an investor is temperament, not intellect.',
      'Price is what you pay. Value is what you get.',
    ];
    return quotes[DateTime.now().day % quotes.length];
  }
}

/// Market news item model
class MarketNewsItem {
  final String title;
  final String source;
  final String description;
  final String url;
  final String publishedAt;

  MarketNewsItem({
    required this.title,
    required this.source,
    required this.description,
    required this.url,
    required this.publishedAt,
  });
}

