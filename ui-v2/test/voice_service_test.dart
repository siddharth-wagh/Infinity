import 'package:flutter_test/flutter_test.dart';
import 'package:advisor_360/services/voice_service.dart';

void main() {
  group('VoiceService Tests', () {
    late VoiceService voiceService;

    setUp(() {
      voiceService = VoiceService();
    });

    test('should detect Hindi language from text', () {
      // Test Hindi text detection
      final hindiText = 'मैं एक नया टास्क बनाना चाहता हूं';
      final detectedLang = voiceService.detectLanguageFromText(hindiText);
      expect(detectedLang, 'hi_IN');
    });

    test('should detect English language from text', () {
      // Test English text detection
      final englishText = 'I want to create a new task';
      final detectedLang = voiceService.detectLanguageFromText(englishText);
      expect(detectedLang, 'en_US');
    });

    test('should get supported locales', () {
      final supportedLocales = voiceService.getSupportedLocales();
      expect(supportedLocales.length, 3);
      
      final localeIds = supportedLocales.map((l) => l.localeId).toList();
      expect(localeIds, contains('en_US'));
      expect(localeIds, contains('en_IN'));
      expect(localeIds, contains('hi_IN'));
    });

    test('should check if locale is supported', () {
      expect(voiceService.isLocaleSupported('en_US'), true);
      expect(voiceService.isLocaleSupported('hi_IN'), true);
      expect(voiceService.isLocaleSupported('fr_FR'), false);
    });

    test('should have correct current locale default', () {
      expect(voiceService.currentLocale, 'en_US');
    });
  });
}





























