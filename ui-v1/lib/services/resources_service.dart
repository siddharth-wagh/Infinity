import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Service for managing Quick Links and Knowledge Hub resources
class ResourcesService {
  final SupabaseClient _client = Supabase.instance.client;

  // ========== Quick Links ==========

  /// Get all quick links for the current user
  /// Auto-populates default links if user has none
  Future<List<Map<String, dynamic>>> getQuickLinks() async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) return [];

      final response = await _client
          .from('quick_links')
          .select('*')
          .eq('added_by', currentUser.id)
          .order('created_at', ascending: false);

      final links = List<Map<String, dynamic>>.from(response);
      
      // Auto-populate default links if user has none
      if (links.isEmpty) {
        print('RESOURCES_SERVICE: No links found, auto-populating default MFD links...');
        await _populateDefaultLinks(currentUser.id);
        // Fetch again after populating
        final newResponse = await _client
            .from('quick_links')
            .select('*')
            .eq('added_by', currentUser.id)
            .order('created_at', ascending: false);
        return List<Map<String, dynamic>>.from(newResponse);
      }

      return links;
    } catch (e) {
      print('RESOURCES_SERVICE: Error fetching quick links: $e');
      return [];
    }
  }

  /// Populate default MFD links for a user
  Future<void> _populateDefaultLinks(String userId) async {
    try {
      final defaultLinks = _getDefaultMfdLinks();
      
      // Insert all default links in a batch
      for (final link in defaultLinks) {
        try {
          await _client
              .from('quick_links')
              .insert({
                'title': link['title'],
                'url': link['url'],
                'category': link['category'] ?? 'Other',
                'added_by': userId,
              });
        } catch (e) {
          // Ignore duplicate errors (ON CONFLICT DO NOTHING equivalent)
          print('RESOURCES_SERVICE: Skipping duplicate link: ${link['title']}');
        }
      }
      
      print('RESOURCES_SERVICE: ✅ Auto-populated ${defaultLinks.length} default MFD links');
    } catch (e) {
      print('RESOURCES_SERVICE: Error populating default links: $e');
    }
  }

  /// Get list of default MFD links for Indian Mutual Fund Distributors
  List<Map<String, String>> _getDefaultMfdLinks() {
    return [
      // Regulatory & Compliance
      {'title': 'SEBI - Securities and Exchange Board of India', 'url': 'https://www.sebi.gov.in/', 'category': 'Regulatory'},
      {'title': 'AMFI - Association of Mutual Funds in India', 'url': 'https://www.amfiindia.com/', 'category': 'Regulatory'},
      {'title': 'AMFI NAV Portal', 'url': 'https://www.amfiindia.com/nav-history-download', 'category': 'Regulatory'},
      {'title': 'AMFI ARN Portal', 'url': 'https://www.amfiindia.com/arn-login', 'category': 'Regulatory'},
      {'title': 'AMFI Forms & Circulars', 'url': 'https://www.amfiindia.com/forms-and-circulars', 'category': 'Regulatory'},
      
      // RTA Platforms
      {'title': 'CAMS - Computer Age Management Services', 'url': 'https://www.camsonline.com/', 'category': 'RTA Platforms'},
      {'title': 'CAMS Investor Portal', 'url': 'https://www.camsonline.com/InvestorServices/Login.aspx', 'category': 'RTA Platforms'},
      {'title': 'CAMS MF Distributor Portal', 'url': 'https://www.camsonline.com/DistributorServices/Login.aspx', 'category': 'RTA Platforms'},
      {'title': 'KFintech (formerly Karvy)', 'url': 'https://www.kfintech.com/', 'category': 'RTA Platforms'},
      {'title': 'KFintech Distributor Portal', 'url': 'https://www.kfintech.com/mutual-funds/distributor-portal', 'category': 'RTA Platforms'},
      {'title': 'Franklin Templeton RTA', 'url': 'https://www.franklintempletonindia.com/', 'category': 'RTA Platforms'},
      
      // Exchange Platforms
      {'title': 'NSE NMF - National Stock Exchange', 'url': 'https://www.nseindia.com/products-services/mutual-funds', 'category': 'Exchange Platforms'},
      {'title': 'NSE MF Portal', 'url': 'https://www.nseindia.com/mutual-funds-portal', 'category': 'Exchange Platforms'},
      {'title': 'BSE Star MF - BSE Mutual Fund Platform', 'url': 'https://www.bseindia.com/markets/mutualfunds/star_mf.aspx', 'category': 'Exchange Platforms'},
      
      // Top AMC Portals
      {'title': 'HDFC Mutual Fund', 'url': 'https://www.hdfcfund.com/', 'category': 'AMC Portals'},
      {'title': 'ICICI Prudential Mutual Fund', 'url': 'https://www.icicipruamc.com/', 'category': 'AMC Portals'},
      {'title': 'SBI Mutual Fund', 'url': 'https://www.sbimf.com/', 'category': 'AMC Portals'},
      {'title': 'Kotak Mutual Fund', 'url': 'https://www.kotakmutual.com/', 'category': 'AMC Portals'},
      {'title': 'Axis Mutual Fund', 'url': 'https://www.axismf.com/', 'category': 'AMC Portals'},
      {'title': 'Aditya Birla Sun Life Mutual Fund', 'url': 'https://mutualfund.adityabirlacapital.com/', 'category': 'AMC Portals'},
      {'title': 'UTI Mutual Fund', 'url': 'https://www.utimf.com/', 'category': 'AMC Portals'},
      {'title': 'Nippon India Mutual Fund', 'url': 'https://www.nipponindiaim.com/', 'category': 'AMC Portals'},
      {'title': 'DSP Mutual Fund', 'url': 'https://www.dspim.com/', 'category': 'AMC Portals'},
      {'title': 'Mirae Asset Mutual Fund', 'url': 'https://www.miraeassetmf.com/', 'category': 'AMC Portals'},
      
      // Tax & Compliance
      {'title': 'Income Tax Department - India', 'url': 'https://www.incometax.gov.in/', 'category': 'Tax & Compliance'},
      {'title': 'ITR Filing Portal', 'url': 'https://www.incometax.gov.in/iec/foportal/', 'category': 'Tax & Compliance'},
      {'title': 'TDS Portal', 'url': 'https://www.tdscpc.gov.in/app/login.xhtml', 'category': 'Tax & Compliance'},
      {'title': 'GST Portal', 'url': 'https://www.gst.gov.in/', 'category': 'Tax & Compliance'},
      
      // Market Data & Research
      {'title': 'Moneycontrol', 'url': 'https://www.moneycontrol.com/', 'category': 'Market Data'},
      {'title': 'Moneycontrol Mutual Funds', 'url': 'https://www.moneycontrol.com/mutual-funds/', 'category': 'Market Data'},
      {'title': 'Value Research Online', 'url': 'https://www.valueresearchonline.com/', 'category': 'Market Data'},
      {'title': 'Morningstar India', 'url': 'https://www.morningstar.in/', 'category': 'Market Data'},
      {'title': 'ET Mutual Funds', 'url': 'https://economictimes.indiatimes.com/mutual-funds', 'category': 'Market Data'},
      {'title': 'Zerodha Coin', 'url': 'https://coin.zerodha.com/', 'category': 'Market Data'},
      
      // Educational Resources
      {'title': 'NISM - National Institute of Securities Markets', 'url': 'https://www.nism.ac.in/', 'category': 'Educational'},
      {'title': 'NISM Certification Portal', 'url': 'https://www.nism.ac.in/nism-certification', 'category': 'Educational'},
      {'title': 'SEBI Investor Education', 'url': 'https://www.sebi.gov.in/sebiweb/home/HomeAction.do?doListing=yes&sid=3&ssid=24&smid=0', 'category': 'Educational'},
      {'title': 'AMFI Investor Education', 'url': 'https://www.amfiindia.com/investor-education', 'category': 'Educational'},
      
      // Financial Planning Tools
      {'title': 'NPS - National Pension System', 'url': 'https://www.npscra.nsdl.co.in/', 'category': 'Financial Tools'},
      {'title': 'NPS Portal', 'url': 'https://www.npscra.nsdl.co.in/cra/', 'category': 'Financial Tools'},
      {'title': 'EPFO Portal', 'url': 'https://www.epfindia.gov.in/', 'category': 'Financial Tools'},
      {'title': 'SIP Calculator', 'url': 'https://www.valueresearchonline.com/tools/sip-calculator/', 'category': 'Financial Tools'},
      
      // Distributor Platforms
      {'title': 'MF Utilities - Common Transaction Platform', 'url': 'https://www.mfuonline.com/', 'category': 'Distributor Platforms'},
      
      // Banks & Financial Services
      {'title': 'RBI - Reserve Bank of India', 'url': 'https://www.rbi.org.in/', 'category': 'Banks & Financial'},
      {'title': 'RBI Monetary Policy', 'url': 'https://www.rbi.org.in/Scripts/MonetaryPolicy.aspx', 'category': 'Banks & Financial'},
    ];
  }

  /// Add a new quick link
  Future<Map<String, dynamic>?> addQuickLink({
    required String title,
    required String url,
    String? category,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) return null;

      final response = await _client
          .from('quick_links')
          .insert({
            'title': title,
            'url': url,
            'category': category ?? 'Other',
            'added_by': currentUser.id,
          })
          .select()
          .single();

      return response as Map<String, dynamic>;
    } catch (e) {
      print('RESOURCES_SERVICE: Error adding quick link: $e');
      return null;
    }
  }

  /// Delete a quick link
  Future<bool> deleteQuickLink(String id) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) return false;

      await _client
          .from('quick_links')
          .delete()
          .eq('id', id)
          .eq('added_by', currentUser.id);

      return true;
    } catch (e) {
      print('RESOURCES_SERVICE: Error deleting quick link: $e');
      return false;
    }
  }

  // ========== Knowledge Hub ==========

  /// Get all knowledge base resources
  Future<List<Map<String, dynamic>>> getKnowledgeResources({
    String? category,
    String? searchQuery,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) return [];

      var query = _client
          .from('knowledge_base')
          .select('*')
          .eq('uploaded_by', currentUser.id);

      if (category != null && category.isNotEmpty) {
        query = query.eq('category', category);
      }

      final response = await query.order('uploaded_at', ascending: false);
      final resources = List<Map<String, dynamic>>.from(response);

      // Client-side search filtering
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final lowerQuery = searchQuery.toLowerCase();
        return resources.where((resource) {
          final title = (resource['title'] as String? ?? '').toLowerCase();
          return title.contains(lowerQuery);
        }).toList();
      }

      return resources;
    } catch (e) {
      print('RESOURCES_SERVICE: Error fetching knowledge resources: $e');
      return [];
    }
  }

  /// Upload a new knowledge base resource
  Future<Map<String, dynamic>?> uploadKnowledgeResource({
    required String title,
    required String category,
    required String fileUrl,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) return null;

      final response = await _client
          .from('knowledge_base')
          .insert({
            'title': title,
            'category': category,
            'file_url': fileUrl,
            'uploaded_by': currentUser.id,
          })
          .select()
          .single();

      return response as Map<String, dynamic>;
    } catch (e) {
      print('RESOURCES_SERVICE: Error uploading knowledge resource: $e');
      return null;
    }
  }

  /// Delete a knowledge base resource
  Future<bool> deleteKnowledgeResource(String id) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) return false;

      await _client
          .from('knowledge_base')
          .delete()
          .eq('id', id);

      return true;
    } catch (e) {
      print('RESOURCES_SERVICE: Error deleting knowledge resource: $e');
      return false;
    }
  }

  /// Upload file to Supabase storage
  Future<String?> uploadFile({
    required Uint8List fileBytes,
    required String fileName,
    required String bucketName,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) return null;

      // Create unique file path
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final uniqueFileName = '${timestamp}_$fileName';
      final storagePath = 'knowledge_base/$uniqueFileName';

      // Upload file
      await _client.storage
          .from(bucketName)
          .uploadBinary(
            storagePath,
            fileBytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: _getContentType(fileName),
            ),
          );

      // Get public URL
      final url = _client.storage
          .from(bucketName)
          .getPublicUrl(storagePath);

      return url;
    } catch (e) {
      print('RESOURCES_SERVICE: Error uploading file: $e');
      return null;
    }
  }

  String _getContentType(String fileName) {
    final ext = fileName.toLowerCase().split('.').last;
    switch (ext) {
      case 'pdf':
        return 'application/pdf';
      case 'pptx':
        return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
      case 'ppt':
        return 'application/vnd.ms-powerpoint';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'doc':
        return 'application/msword';
      default:
        return 'application/octet-stream';
    }
  }
}

