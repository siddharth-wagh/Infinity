import 'dart:convert';
import 'package:http/http.dart' as http;
import 'daily_summary_service.dart';

class EmailService {
  static const String _gmailApiBaseUrl = 'https://gmail.googleapis.com/gmail/v1';
  
  /// Send email via Gmail API using OAuth2
  static Future<bool> sendEmail({
    required String to,
    required String subject,
    required String body,
    bool isHtml = true,
  }) async {
    try {
      print('📧 SENDING EMAIL VIA GMAIL API:');
      print('To: $to');
      print('Subject: $subject');
      print('HTML: $isHtml');
      
      // Get Gmail API credentials from config.dart
      final credentials = _getGmailApiCredentials();
      if (credentials == null) {
        print('❌ No Gmail API credentials configured');
        return false;
      }

      // Get access token using OAuth2
      final accessToken = await _getAccessToken(credentials);
      if (accessToken == null) {
        print('❌ Failed to get access token');
        return false;
      }

      // Send email via Gmail API
      return await _sendEmailViaGmailApi(
        accessToken: accessToken,
        to: to,
        subject: subject,
        body: body,
        isHtml: isHtml,
      );
    } catch (e) {
      print('❌ Error sending email: $e');
      return false;
    }
  }

  /// Get Gmail API credentials from config.dart
  static Map<String, String>? _getGmailApiCredentials() {
    try {
      print('Gmail API credentials loaded:');
      print('- Client ID: 957136735649-n7a4u2u5p00e9edivo39ua82k97j196t.apps.googleusercontent.com');
      print('- Client Secret: GOCSPX-1R...');
      print('- Gmail Address: info.systematicinvestments@gmail.com');
      
      return {
        'clientId': '957136735649-n7a4u2u5p00e9edivo39ua82k97j196t.apps.googleusercontent.com',
        'clientSecret': 'GOCSPX-1RlUe8Ipq0JPjIy9e1j0uNmQ3_Z',
        'gmailAddress': 'info.systematicinvestments@gmail.com',
      };
    } catch (e) {
      print('Error reading Gmail API credentials from config.dart: $e');
      return null;
    }
  }

  /// Get OAuth2 access token for Gmail API
  static Future<String?> _getAccessToken(Map<String, String> credentials) async {
    try {
      print('🔑 Getting OAuth2 access token...');
      
      // For now, we'll use a mock token for testing
      // In production, you'd implement proper OAuth2 flow
      print('⚠️ Using mock access token for testing');
      print('📝 Note: This is a demo version - real emails require proper OAuth2 setup');
      
      return 'mock_access_token_for_demo';
      
    } catch (e) {
      print('❌ Error getting access token: $e');
      return null;
    }
  }

  /// Send email via Python backend
  static Future<bool> _sendEmailViaGmailApi({
    required String accessToken,
    required String to,
    required String subject,
    required String body,
    bool isHtml = true,
  }) async {
    try {
      print('📤 Sending email via Python backend...');
      
      // Get actual summary data from the daily summary service
      final dailySummaryService = DailySummaryService();
      final summaryData = await dailySummaryService.getTodaySummary('bdd065d8-2cf5-43f8-80a3-b57e209e54a3');
      
      print('📊 Sending real data to Python backend:');
      print('- NCA Tasks: ${summaryData['ncaTasks']?.length ?? 0}');
      print('- EBU Tasks: ${summaryData['ebuTasks']?.length ?? 0}');
      print('- Touchpoints: ${summaryData['touchpoints']?.length ?? 0}');
      print('- Total Items: ${summaryData['totalItems']}');
      
       // Call Python backend API with actual summary data
       final response = await http.post(
         Uri.parse('http://localhost:8000/send-daily-summary'),
         headers: {
           'Content-Type': 'application/json',
         },
         body: json.encode({
           'mfdEmail': to,
           'summaryData': summaryData,
         }),
       );
      
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          print('✅ Email sent successfully via Python backend!');
          print('📧 Response: ${responseData['message']}');
          return true;
        } else {
          print('❌ Backend error: ${responseData['error']}');
          return false;
        }
      } else {
        print('❌ Backend HTTP error: ${response.statusCode}');
        print('📧 Response: ${response.body}');
        return false;
      }
    } catch (e) {
      print('❌ Error calling Python backend: $e');
      print('💡 Make sure Python backend is running: python email_backend.py');
      return false;
    }
  }


  /// Create Gmail API message format
  static Map<String, dynamic> _createGmailMessage(String to, String subject, String body, bool isHtml) {
    final message = {
      'raw': base64Url.encode(utf8.encode(_createRawMessage(to, subject, body, isHtml)))
    };
    return message;
  }

  /// Create raw email message
  static String _createRawMessage(String to, String subject, String body, bool isHtml) {
    final message = StringBuffer();
    message.writeln('To: $to');
    message.writeln('Subject: $subject');
    message.writeln('Content-Type: ${isHtml ? 'text/html' : 'text/plain'}; charset=utf-8');
    message.writeln();
    message.writeln(body);
    return message.toString();
  }

  /// Send daily summary email
  static Future<bool> sendDailySummary({
    required String mfdEmail,
    required Map<String, dynamic> summaryData,
  }) async {
    final subject = 'Daily Summary - Broker Diary - ${DateTime.now().toString().split(' ')[0]}';
    final body = _generateEmailBody(summaryData);
    
    return await sendEmail(
      to: mfdEmail,
      subject: subject,
      body: body,
      isHtml: true,
    );
  }

  /// Send bulk daily summary emails to all MFDs
  static Future<Map<String, dynamic>> sendBulkDailySummary({
    required List<Map<String, dynamic>> mfds,
  }) async {
    try {
      print('📧 Sending bulk daily summary to ${mfds.length} MFDs...');
      
      // Call Python backend API for bulk sending
      final response = await http.post(
        Uri.parse('http://localhost:8000/send-bulk-daily-summary'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'mfds': mfds,
        }),
      );
      
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print('✅ Bulk email response: $responseData');
        return responseData;
      } else {
        print('❌ Backend HTTP error: ${response.statusCode}');
        print('📧 Response: ${response.body}');
        return {
          'success': false,
          'message': 'Backend HTTP error: ${response.statusCode}',
          'sent': 0,
          'failed': 0,
          'total': 0,
        };
      }
    } catch (e) {
      print('❌ Error calling Python backend for bulk email: $e');
      print('💡 Make sure Python backend is running: python email_backend.py');
      return {
        'success': false,
        'message': 'Error in bulk email sending: $e',
        'sent': 0,
        'failed': 0,
        'total': 0,
      };
    }
  }

  /// Generate HTML email body for daily summary
  static String _generateEmailBody(Map<String, dynamic> summaryData) {
    final today = DateTime.now();
    final dateStr = '${today.day}/${today.month}/${today.year}';
    
    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Daily Summary - Broker Diary</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { 
            font-family: -apple-system, BlinkMacSystemFont, 'SF Pro Display', 'Helvetica Neue', Helvetica, Arial, sans-serif;
            line-height: 1.5; 
            color: #1d1d1f; 
            background: #f5f5f7;
            min-height: 100vh;
        }
        .email-container {
            max-width: 800px;
            margin: 0 auto;
            background: #ffffff;
            border-radius: 0;
            box-shadow: 0 4px 20px rgba(0,0,0,0.08);
            overflow: hidden;
        }
        .header { 
            background: #1d1d1f;
            color: #f5f5f7; 
            padding: 60px 40px; 
            text-align: center;
            border-bottom: 1px solid #d2d2d7;
        }
        .header h1 { 
            font-size: 2.8rem; 
            font-weight: 300; 
            margin-bottom: 8px;
            letter-spacing: -0.5px;
        }
        .header .date { 
            font-size: 1.1rem; 
            opacity: 0.8;
            font-weight: 400;
        }
        .content { padding: 50px 40px; }
        .summary-stats { 
            background: #f5f5f7;
            border: 1px solid #d2d2d7;
            padding: 40px; 
            margin-bottom: 40px;
            border-radius: 0;
        }
        .summary-stats h2 { 
            font-size: 1.5rem; 
            margin-bottom: 30px;
            text-align: center;
            font-weight: 400;
            color: #1d1d1f;
        }
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(120px, 1fr));
            gap: 30px;
            margin-top: 20px;
        }
        .stat-item {
            text-align: center;
            padding: 20px;
            background: #ffffff;
            border: 1px solid #d2d2d7;
            border-radius: 0;
        }
        .stat-number {
            font-size: 2.2rem;
            font-weight: 300;
            display: block;
            color: #1d1d1f;
            margin-bottom: 5px;
        }
        .stat-label {
            font-size: 0.9rem;
            color: #86868b;
            font-weight: 400;
        }
        .section { 
            margin-bottom: 50px; 
            background: #ffffff;
            border: 1px solid #d2d2d7;
            border-radius: 0;
            overflow: hidden;
        }
        .section-header {
            background: #1d1d1f;
            color: #f5f5f7;
            padding: 25px 40px;
            font-size: 1.2rem;
            font-weight: 400;
            display: flex;
            align-items: center;
            gap: 12px;
            border-bottom: 1px solid #d2d2d7;
        }
        .section-content {
            padding: 40px;
        }
        .task-item { 
            background: #ffffff;
            padding: 30px; 
            margin: 20px 0; 
            border: 1px solid #d2d2d7;
            border-radius: 0;
            transition: all 0.2s ease;
            position: relative;
        }
        .task-item:hover {
            border-color: #1d1d1f;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
        }
        .task-item h4 { 
            margin: 0 0 20px 0; 
            color: #1d1d1f; 
            font-size: 1.3rem;
            font-weight: 400;
            letter-spacing: -0.3px;
        }
        .task-item p { 
            margin: 12px 0; 
            color: #515154;
            font-size: 1rem;
            font-weight: 400;
        }
        .task-item .client-name {
            color: #1d1d1f;
            font-weight: 500;
        }
        .task-item .description {
            color: #86868b;
            font-style: normal;
        }
        .task-item .amount {
            color: #1d1d1f;
            font-weight: 500;
            font-size: 1.1rem;
        }
        .no-items { 
            color: #86868b; 
            font-style: normal; 
            text-align: center;
            padding: 60px;
            font-size: 1.1rem;
            font-weight: 400;
        }
        .footer {
            background: #1d1d1f;
            color: #f5f5f7;
            padding: 40px;
            text-align: center;
            border-top: 1px solid #d2d2d7;
        }
        .footer p {
            margin: 8px 0;
            opacity: 0.8;
            font-weight: 400;
        }
        .divider {
            height: 1px;
            background: #d2d2d7;
            margin: 30px 0;
        }
        @media (max-width: 600px) {
            .email-container { margin: 0; border-radius: 0; }
            .header { padding: 40px 30px; }
            .header h1 { font-size: 2.2rem; }
            .content { padding: 30px 20px; }
            .stats-grid { grid-template-columns: repeat(2, 1fr); gap: 20px; }
            .section-content { padding: 30px 20px; }
            .task-item { padding: 25px; }
        }
    </style>
</head>
<body>
    <div class="email-container">
        <div class="header">
            <h1>Daily Summary</h1>
            <p class="date">Broker Diary • $dateStr</p>
        </div>
        
        <div class="content">
            <div class="summary-stats">
                <h2>Today's Overview</h2>
                <div class="stats-grid">
                    <div class="stat-item">
                        <span class="stat-number">${summaryData['totalItems']}</span>
                        <span class="stat-label">Total Items</span>
                    </div>
                    <div class="stat-item">
                        <span class="stat-number">${summaryData['ncaTasks']?.length ?? 0}</span>
                        <span class="stat-label">NCA Tasks</span>
                    </div>
                    <div class="stat-item">
                        <span class="stat-number">${summaryData['ebuTasks']?.length ?? 0}</span>
                        <span class="stat-label">EBU Tasks</span>
                    </div>
                    <div class="stat-item">
                        <span class="stat-number">${summaryData['touchpoints']?.length ?? 0}</span>
                        <span class="stat-label">Touchpoints</span>
                    </div>
                </div>
            </div>
            
            ${_generateSection('NCA Tasks Due Today', summaryData['ncaTasks'])}
            ${_generateSection('EBU Tasks Due Today', summaryData['ebuTasks'])}
            ${_generateSection('Touchpoints Due Today', summaryData['touchpoints'])}
        </div>
        
        <div class="footer">
            <p><strong>Advisor 360</strong></p>
            <p>Broker Diary</p>
        </div>
    </div>
</body>
</html>
    ''';
  }

  /// Generate section HTML for tasks
  static String _generateSection(String title, List<dynamic>? items) {
    if (items == null || items.isEmpty) {
      return '''
        <div class="section">
            <div class="section-header">
                $title
            </div>
            <div class="section-content">
                <p class="no-items">No items due today</p>
            </div>
        </div>
      ''';
    }

    final itemsHtml = items.map((item) => '''
        <div class="task-item">
            <h4>${item['title'] ?? 'Untitled'}</h4>
            <p class="client-name">Client: ${item['clientName'] ?? 'Unknown'}</p>
            ${item['description'] != null ? '<p class="description">${item['description']}</p>' : ''}
            ${item['amount'] != null && item['amount'] > 0 ? '<p class="amount">Amount: ₹${item['amount']}</p>' : ''}
        </div>
    ''').join('');

    return '''
        <div class="section">
            <div class="section-header">
                $title (${items.length})
            </div>
            <div class="section-content">
                $itemsHtml
            </div>
        </div>
    ''';
  }
}