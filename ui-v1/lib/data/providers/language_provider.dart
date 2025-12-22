import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../services/language_service.dart';

// Language state provider
final currentLanguageProvider = StateNotifierProvider<LanguageNotifier, Locale>((ref) {
  return LanguageNotifier();
});

// Language notifier for managing language state
class LanguageNotifier extends StateNotifier<Locale> {
  LanguageNotifier() : super(const Locale('en', '')) {
    _loadCurrentLanguage();
  }
  
  // Load current language from storage
  Future<void> _loadCurrentLanguage() async {
    final currentLocale = await LanguageService.getCurrentLanguage();
    state = currentLocale;
  }
  
  // Change language
  Future<void> changeLanguage(String languageCode) async {
    if (LanguageService.isLanguageSupported(languageCode)) {
      await LanguageService.setLanguage(languageCode);
      state = Locale(languageCode, '');
    }
  }
  
  // Get current language code
  String get currentLanguageCode => state.languageCode;
  
  // Check if current language is the specified language
  bool isCurrentLanguage(String languageCode) {
    return state.languageCode == languageCode;
  }
}

// Provider for getting all supported languages
final supportedLanguagesProvider = Provider<Map<String, String>>((ref) {
  return LanguageService.getAllLanguages();
});

// Provider for getting current language name
final currentLanguageNameProvider = Provider<String>((ref) {
  final currentLocale = ref.watch(currentLanguageProvider);
  return LanguageService.getLanguageName(currentLocale.languageCode);
});
































