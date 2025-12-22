import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Hindi Text Processing Tests', () {
    test('should detect Hindi language from text', () {
      // Test Hindi text detection using regex
      final hindiRegex = RegExp(r'[\u0900-\u097F]');
      final hindiText = 'मैं एक नया टास्क बनाना चाहता हूं';
      final englishText = 'I want to create a new task';
      
      expect(hindiRegex.hasMatch(hindiText), true);
      expect(hindiRegex.hasMatch(englishText), false);
    });

    test('should normalize Hindi text correctly', () {
      // Test Hindi text normalization
      String normalizeHindiText(String text) {
        return text
            .replaceAll('क्लाइंट', 'client')
            .replaceAll('ग्राहक', 'client')
            .replaceAll('प्रोफाइल', 'profile')
            .replaceAll('सारांश', 'summary')
            .replaceAll('सार', 'summary')
            .replaceAll('दिखाओ', 'show')
            .replaceAll('बताओ', 'tell')
            .replaceAll('दे दो', 'give')
            .replaceAll('टास्क', 'task')
            .replaceAll('कार्य', 'task')
            .replaceAll('नया', 'new')
            .replaceAll('बनाओ', 'create')
            .replaceAll('जोड़ो', 'add')
            .replaceAll('टचपॉइंट', 'touchpoint')
            .replaceAll('संपर्क', 'touchpoint')
            .replaceAll('एनसीए', 'nca')
            .replaceAll('ईबीयू', 'ebu')
            .replaceAll('सिप', 'sip')
            .replaceAll('एयूएम', 'aum')
            .replaceAll('संपत्ति', 'assets')
            .replaceAll('दैनिक', 'daily')
            .replaceAll('योजनाकार', 'planner')
            .replaceAll('अधूरा', 'incomplete')
            .replaceAll('लंबित', 'pending');
      }

      final hindiText = 'क्लाइंट का सारांश दिखाओ';
      final normalized = normalizeHindiText(hindiText);
      
      // Should contain normalized English equivalents
      expect(normalized, contains('client'));
      expect(normalized, contains('summary'));
      expect(normalized, contains('show'));
    });

    test('should detect intent patterns in Hindi text', () {
      // Test intent detection patterns
      String normalizeHindiText(String text) {
        return text
            .replaceAll('क्लाइंट', 'client')
            .replaceAll('ग्राहक', 'client')
            .replaceAll('प्रोफाइल', 'profile')
            .replaceAll('सारांश', 'summary')
            .replaceAll('सार', 'summary')
            .replaceAll('दिखाओ', 'show')
            .replaceAll('बताओ', 'tell')
            .replaceAll('दे दो', 'give')
            .replaceAll('टास्क', 'task')
            .replaceAll('कार्य', 'task')
            .replaceAll('नया', 'new')
            .replaceAll('बनाओ', 'create')
            .replaceAll('जोड़ो', 'add')
            .replaceAll('टचपॉइंट', 'touchpoint')
            .replaceAll('संपर्क', 'touchpoint')
            .replaceAll('एनसीए', 'nca')
            .replaceAll('ईबीयू', 'ebu')
            .replaceAll('सिप', 'sip')
            .replaceAll('एयूएम', 'aum')
            .replaceAll('संपत्ति', 'assets')
            .replaceAll('दैनिक', 'daily')
            .replaceAll('योजनाकार', 'planner')
            .replaceAll('अधूरा', 'incomplete')
            .replaceAll('लंबित', 'pending');
      }

      // Test task intent detection
      final taskHindiText = 'मैं एक नया टास्क बनाना चाहता हूं';
      final normalizedTask = normalizeHindiText(taskHindiText.toLowerCase());
      expect(normalizedTask.contains('task'), true);
      expect(normalizedTask.contains('new'), true);

      // Test client profile intent detection
      final clientHindiText = 'क्लाइंट का प्रोफाइल दिखाओ';
      final normalizedClient = normalizeHindiText(clientHindiText.toLowerCase());
      expect(normalizedClient.contains('client'), true);
      expect(normalizedClient.contains('profile'), true);
      expect(normalizedClient.contains('show'), true);

      // Test summary intent detection
      final summaryHindiText = 'सारांश दिखाओ';
      final normalizedSummary = normalizeHindiText(summaryHindiText.toLowerCase());
      expect(normalizedSummary.contains('summary'), true);
      expect(normalizedSummary.contains('show'), true);
    });
  });
}





























