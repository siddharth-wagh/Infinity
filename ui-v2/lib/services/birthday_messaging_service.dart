import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/models.dart';

enum MessageChannel {
  whatsapp,
  sms,
  email,
  call,
}

enum MessageStatus {
  pending,
  sent,
  delivered,
  failed,
  opened,
}

class BirthdayMessage {
  final String id;
  final String clientId;
  final String clientName;
  final DateTime birthdayDate;
  final MessageChannel channel;
  final String message;
  final MessageStatus status;
  final DateTime sentAt;
  final String? phoneNumber;
  final String? email;
  final String? whatsappNumber;
  final String? deliveryId;
  final String? errorMessage;
  final DateTime? deliveredAt;
  final DateTime? openedAt;
  final String? notes;

  const BirthdayMessage({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.birthdayDate,
    required this.channel,
    required this.message,
    required this.status,
    required this.sentAt,
    this.phoneNumber,
    this.email,
    this.whatsappNumber,
    this.deliveryId,
    this.errorMessage,
    this.deliveredAt,
    this.openedAt,
    this.notes,
  });

  BirthdayMessage copyWith({
    String? id,
    String? clientId,
    String? clientName,
    DateTime? birthdayDate,
    MessageChannel? channel,
    String? message,
    MessageStatus? status,
    DateTime? sentAt,
    String? phoneNumber,
    String? email,
    String? whatsappNumber,
    String? deliveryId,
    String? errorMessage,
    DateTime? deliveredAt,
    DateTime? openedAt,
    String? notes,
  }) {
    return BirthdayMessage(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      birthdayDate: birthdayDate ?? this.birthdayDate,
      channel: channel ?? this.channel,
      message: message ?? this.message,
      status: status ?? this.status,
      sentAt: sentAt ?? this.sentAt,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      deliveryId: deliveryId ?? this.deliveryId,
      errorMessage: errorMessage ?? this.errorMessage,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      openedAt: openedAt ?? this.openedAt,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clientId': clientId,
      'clientName': clientName,
      'birthdayDate': birthdayDate.toIso8601String(),
      'channel': channel.name,
      'message': message,
      'status': status.name,
      'sentAt': sentAt.toIso8601String(),
      'phoneNumber': phoneNumber,
      'email': email,
      'whatsappNumber': whatsappNumber,
      'deliveryId': deliveryId,
      'errorMessage': errorMessage,
      'deliveredAt': deliveredAt?.toIso8601String(),
      'openedAt': openedAt?.toIso8601String(),
      'notes': notes,
    };
  }

  factory BirthdayMessage.fromJson(Map<String, dynamic> json) {
    return BirthdayMessage(
      id: json['id'],
      clientId: json['clientId'],
      clientName: json['clientName'],
      birthdayDate: DateTime.parse(json['birthdayDate']),
      channel: MessageChannel.values.firstWhere((e) => e.name == json['channel']),
      message: json['message'],
      status: MessageStatus.values.firstWhere((e) => e.name == json['status']),
      sentAt: DateTime.parse(json['sentAt']),
      phoneNumber: json['phoneNumber'],
      email: json['email'],
      whatsappNumber: json['whatsappNumber'],
      deliveryId: json['deliveryId'],
      errorMessage: json['errorMessage'],
      deliveredAt: json['deliveredAt'] != null ? DateTime.parse(json['deliveredAt']) : null,
      openedAt: json['openedAt'] != null ? DateTime.parse(json['openedAt']) : null,
      notes: json['notes'],
    );
  }
}

class BirthdayMessagingService {
  static const String _whatsappBaseUrl = 'https://wa.me/';
  static const String _smsBaseUrl = 'sms:';
  static const String _telBaseUrl = 'tel:';
  
  // Pre-written heartfelt birthday messages
  static const List<String> _birthdayMessages = [
    "🎉 Happy Birthday! 🎂 Wishing you a year filled with joy, success, and wonderful surprises. May all your financial goals come true! 💰✨",
    "🎈 Happy Birthday! 🎁 Another year of amazing achievements ahead! Here's to growing your wealth and reaching new heights! 🚀💎",
    "🎊 Happy Birthday! 🌟 May your special day be as bright and promising as your investment portfolio! Wishing you prosperity and happiness! 💫💵",
    "🎂 Happy Birthday! 🎉 Another year wiser, another year wealthier! May your financial dreams take flight and your success soar! 🦅💰",
    "🎁 Happy Birthday! ✨ Wishing you a year of abundance, good health, and financial prosperity! May all your investment decisions be golden! 🥇💎",
    "🎈 Happy Birthday! 🎊 Here's to another year of smart financial choices and growing wealth! May your birthday be as special as you are! 🌟💫",
    "🎉 Happy Birthday! 🎂 Wishing you health, wealth, and wisdom in abundance! May your financial journey be smooth and profitable! 🚀💰",
    "🎊 Happy Birthday! 🌟 Another year of opportunities to build your legacy! May your investments multiply and your dreams flourish! 💎✨",
  ];

  // Get a random heartfelt message
  static String getRandomBirthdayMessage() {
    final random = DateTime.now().millisecondsSinceEpoch;
    return _birthdayMessages[random % _birthdayMessages.length];
  }

  // Get a personalized message based on client data
  static String getPersonalizedBirthdayMessage(Client client) {
    final baseMessage = getRandomBirthdayMessage();
    
    // Add personal touches based on client data
    String personalizedMessage = baseMessage;
    
    if (client.age != null) {
      if (client.age! >= 50) {
        personalizedMessage += "\n\n🎯 This milestone birthday is perfect for reviewing your retirement plans and ensuring financial security for your golden years.";
      } else if (client.age! >= 30) {
        personalizedMessage += "\n\n💼 Great time to reassess your investment portfolio and set new financial goals for the coming year!";
      } else {
        personalizedMessage += "\n\n🚀 Your youth is your biggest asset! Keep investing early and watch your wealth compound over time.";
      }
    }
    
    if (client.goals != null && client.goals!.isNotEmpty) {
      final goalNames = client.goals!.map((g) => g.name).join(', ');
      personalizedMessage += "\n\n🎯 Remember your goals: $goalNames - every step counts!";
    }
    
    if (client.aum != null && client.aum! > 0) {
      personalizedMessage += "\n\n💰 Your portfolio has grown beautifully! Let's keep building on this success together.";
    }
    
    return personalizedMessage;
  }

  // Send WhatsApp message
  static Future<bool> sendWhatsAppMessage({
    required String phoneNumber,
    required String message,
    String? clientName,
  }) async {
    try {
      // Format phone number (remove +91, spaces, etc.)
      final cleanNumber = _cleanPhoneNumber(phoneNumber);
      
      // Create WhatsApp URL with pre-filled message
      final encodedMessage = Uri.encodeComponent(message);
      final whatsappUrl = '$_whatsappBaseUrl$cleanNumber?text=$encodedMessage';
      
      // Launch WhatsApp
      final uri = Uri.parse(whatsappUrl);
      if (await canLaunchUrl(uri)) {
        final result = await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
        );
        
        if (result) {
          debugPrint('WhatsApp opened successfully for $clientName');
          return true;
        }
      }
      
      debugPrint('Failed to open WhatsApp for $clientName');
      return false;
    } catch (e) {
      debugPrint('Error sending WhatsApp message: $e');
      return false;
    }
  }

  // Send SMS
  static Future<bool> sendSMS({
    required String phoneNumber,
    required String message,
    String? clientName,
  }) async {
    try {
      // Format phone number
      final cleanNumber = _cleanPhoneNumber(phoneNumber);
      
      // Create SMS URL
      final encodedMessage = Uri.encodeComponent(message);
      final smsUrl = '$_smsBaseUrl$cleanNumber?body=$encodedMessage';
      
      // Launch SMS app
      final uri = Uri.parse(smsUrl);
      if (await canLaunchUrl(uri)) {
        final result = await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
        );
        
        if (result) {
          debugPrint('SMS app opened successfully for $clientName');
          return true;
        }
      }
      
      debugPrint('Failed to open SMS app for $clientName');
      return false;
    } catch (e) {
      debugPrint('Error sending SMS: $e');
      return false;
    }
  }

  // Send Email
  static Future<bool> sendEmail({
    required String email,
    required String subject,
    required String message,
    String? clientName,
    String? htmlMessage,
  }) async {
    try {
      // Create email URL
      final encodedSubject = Uri.encodeComponent(subject);
      final encodedBody = Uri.encodeComponent(htmlMessage ?? message);
      final mailtoUrl = 'mailto:$email?subject=$encodedSubject&body=$encodedBody';
      
      // Launch email app
      final uri = Uri.parse(mailtoUrl);
      if (await canLaunchUrl(uri)) {
        final result = await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
        );
        
        if (result) {
          debugPrint('Email app opened successfully for $clientName');
          return true;
        }
      }
      
      debugPrint('Failed to open email app for $clientName');
      return false;
    } catch (e) {
      debugPrint('Error sending email: $e');
      return false;
    }
  }

  // Make phone call
  static Future<bool> makePhoneCall({
    required String phoneNumber,
    String? clientName,
  }) async {
    try {
      // Format phone number
      final cleanNumber = _cleanPhoneNumber(phoneNumber);
      
      // Create tel URL
      final telUrl = '$_telBaseUrl$cleanNumber';
      
      // Launch phone app
      final uri = Uri.parse(telUrl);
      if (await canLaunchUrl(uri)) {
        final result = await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
        );
        
        if (result) {
          debugPrint('Phone app opened successfully for $clientName');
          return true;
        }
      }
      
      debugPrint('Failed to open phone app for $clientName');
      return false;
    } catch (e) {
      debugPrint('Error making phone call: $e');
      return false;
    }
  }

  // Send birthday wishes through multiple channels
  static Future<Map<MessageChannel, bool>> sendBirthdayWishes({
    required Client client,
    required List<MessageChannel> channels,
    String? customMessage,
  }) async {
    final results = <MessageChannel, bool>{};
    final message = customMessage ?? getPersonalizedBirthdayMessage(client);
    
    for (final channel in channels) {
      bool success = false;
      
      switch (channel) {
        case MessageChannel.whatsapp:
          if (client.phone != null) {
            success = await sendWhatsAppMessage(
              phoneNumber: client.phone!,
              message: message,
              clientName: client.name,
            );
          }
          break;
          
        case MessageChannel.sms:
          if (client.phone != null) {
            success = await sendSMS(
              phoneNumber: client.phone!,
              message: message,
              clientName: client.name,
            );
          }
          break;
          
        case MessageChannel.email:
          if (client.email != null) {
            success = await sendEmail(
              email: client.email!,
              subject: '🎉 Happy Birthday, ${client.name}!',
              message: message,
              clientName: client.name,
              htmlMessage: _createHtmlBirthdayMessage(client, message),
            );
          }
          break;
          
        case MessageChannel.call:
          if (client.phone != null) {
            success = await makePhoneCall(
              phoneNumber: client.phone!,
              clientName: client.name,
            );
          }
          break;
      }
      
      results[channel] = success;
    }
    
    return results;
  }

  // Create HTML email template
  static String _createHtmlBirthdayMessage(Client client, String message) {
    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Happy Birthday, ${client.name}!</title>
    <style>
        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .header { text-align: center; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 30px; border-radius: 10px; }
        .content { background: #f9f9f9; padding: 30px; border-radius: 10px; margin: 20px 0; }
        .footer { text-align: center; color: #666; font-size: 14px; }
        .emoji { font-size: 24px; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1><span class="emoji">🎉</span> Happy Birthday, ${client.name}! <span class="emoji">🎂</span></h1>
        </div>
        
        <div class="content">
            <p>${message.replaceAll('\n', '<br>')}</p>
            
            <p style="margin-top: 30px;">
                <strong>Your Financial Advisor</strong><br>
                Advisor 360 Team
            </p>
        </div>
        
        <div class="footer">
            <p>This message was sent from your financial advisor's CRM system.</p>
            <p>© ${DateTime.now().year} Advisor 360. All rights reserved.</p>
        </div>
    </div>
</body>
</html>
    ''';
  }

  // Clean phone number for URL schemes
  static String _cleanPhoneNumber(String phone) {
    return phone
        .replaceAll('+91', '') // Remove India country code
        .replaceAll(' ', '')
        .replaceAll('-', '')
        .replaceAll('(', '')
        .replaceAll(')', '');
  }

  // Check if client has birthday today
  static bool isBirthdayToday(Client client) {
    if (client.dateOfBirth == null) return false;
    
    final now = DateTime.now();
    final birthday = client.dateOfBirth!;
    
    return birthday.month == now.month && birthday.day == now.day;
  }

  // Check if client has birthday in next N days
  static bool isBirthdayUpcoming(Client client, int days) {
    if (client.dateOfBirth == null) return false;
    
    final now = DateTime.now();
    final birthday = client.dateOfBirth!;
    
    // Create this year's birthday
    final thisYearBirthday = DateTime(now.year, birthday.month, birthday.day);
    
    // If birthday has passed this year, check next year
    final nextBirthday = thisYearBirthday.isBefore(now) 
        ? DateTime(now.year + 1, birthday.month, birthday.day)
        : thisYearBirthday;
    
    final difference = nextBirthday.difference(now).inDays;
    return difference >= 0 && difference <= days;
  }

  // Get upcoming birthdays
  static List<Client> getUpcomingBirthdays(List<Client> clients, int days) {
    return clients.where((client) => isBirthdayUpcoming(client, days)).toList();
  }

  // Get today's birthdays
  static List<Client> getTodayBirthdays(List<Client> clients) {
    return clients.where((client) => isBirthdayToday(client)).toList();
  }
}
