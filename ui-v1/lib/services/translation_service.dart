class TranslationService {
  static const Map<String, Map<String, String>> _translations = {
    'en': {
      'settings': 'Settings',
      'language': 'Language',
      'choose_language': 'Choose your preferred language',
      'dashboard': 'Dashboard',
      'ebu': 'EBU',
      'diary': 'Diary',
      'profile': 'Profile',
      'logout': 'Logout',
      'dark_mode': 'Dark Mode',
      'font_size': 'Font Size',
      'currency': 'Currency',
      'auto_backup': 'Auto Backup',
      'biometric_auth': 'Biometric Authentication',
      'save_settings': 'Save Settings',
      'apply_settings': 'Apply Settings',
      'language_changed': 'Language changed to',
      'welcome': 'Welcome',
      'total_clients': 'Total Clients',
      'total_aum': 'Total AUM',
      'priority_tasks': 'Priority Tasks',
      'recent_activities': 'Recent Activities',
    },
    'hi': {
      'settings': 'सेटिंग्स',
      'language': 'भाषा',
      'choose_language': 'अपनी पसंदीदा भाषा चुनें',
      'dashboard': 'डैशबोर्ड',
      'ebu': 'EBU',
      'diary': 'डायरी',
      'profile': 'प्रोफ़ाइल',
      'logout': 'लॉग आउट',
      'dark_mode': 'डार्क मोड',
      'font_size': 'फॉन्ट साइज़',
      'currency': 'मुद्रा',
      'auto_backup': 'ऑटो बैकअप',
      'biometric_auth': 'बायोमेट्रिक प्रमाणीकरण',
      'save_settings': 'सेटिंग्स सेव करें',
      'apply_settings': 'सेटिंग्स लागू करें',
      'language_changed': 'भाषा बदल गई',
      'welcome': 'स्वागत है',
      'total_clients': 'कुल ग्राहक',
      'total_aum': 'कुल AUM',
      'priority_tasks': 'प्राथमिकता कार्य',
      'recent_activities': 'हाल की गतिविधियां',
    },
    'gu': {
      'settings': 'સેટિંગ્સ',
      'language': 'ભાષા',
      'choose_language': 'તમારી પસંદગીની ભાષા પસંદ કરો',
      'dashboard': 'ડેશબોર્ડ',
      'ebu': 'EBU',
      'diary': 'ડાયરી',
      'profile': 'પ્રોફાઇલ',
      'logout': 'લોગ આઉટ',
      'dark_mode': 'ડાર્ક મોડ',
      'font_size': 'ફોન્ટ સાઇઝ',
      'currency': 'ચલણ',
      'auto_backup': 'ઓટો બેકઅપ',
      'biometric_auth': 'બાયોમેટ્રિક પ્રમાણીકરણ',
      'save_settings': 'સેટિંગ્સ સેવ કરો',
      'apply_settings': 'સેટિંગ્સ લાગુ કરો',
      'language_changed': 'ભાષા બદલાઈ ગઈ',
      'welcome': 'સ્વાગત છે',
      'total_clients': 'કુલ ક્લાયન્ટ',
      'total_aum': 'કુલ AUM',
      'priority_tasks': 'પ્રાથમિકતા કાર્યો',
      'recent_activities': 'તાજેતરની પ્રવૃત્તિઓ',
    },
    'mr': {
      'settings': 'सेटिंग्ज',
      'language': 'भाषा',
      'choose_language': 'तुमची आवडती भाषा निवडा',
      'dashboard': 'डॅशबोर्ड',
      'ebu': 'EBU',
      'diary': 'डायरी',
      'profile': 'प्रोफाइल',
      'logout': 'लॉग आउट',
      'dark_mode': 'डार्क मोड',
      'font_size': 'फॉन्ट साइज',
      'currency': 'चलन',
      'auto_backup': 'ऑटो बॅकअप',
      'biometric_auth': 'बायोमेट्रिक प्रमाणीकरण',
      'save_settings': 'सेटिंग्ज सेव्ह करा',
      'apply_settings': 'सेटिंग्ज लागू करा',
      'language_changed': 'भाषा बदलली',
      'welcome': 'स्वागत आहे',
      'total_clients': 'एकूण क्लायंट',
      'total_aum': 'एकूण AUM',
      'priority_tasks': 'प्राधान्य कार्ये',
      'recent_activities': 'अलीकडील क्रियाकलाप',
    },
  };

  static String translate(String key, String languageCode) {
    return _translations[languageCode]?[key] ?? _translations['en']?[key] ?? key;
  }

  static List<String> getSupportedLanguages() {
    return ['English', 'हिंदी (Hindi)', 'ગુજરાતી (Gujarati)', 'मराठी (Marathi)'];
  }

  static String getLanguageCode(String languageName) {
    if (languageName.contains('हिंदी') || languageName.contains('Hindi')) {
      return 'hi';
    } else if (languageName.contains('ગુજરાતી') || languageName.contains('Gujarati')) {
      return 'gu';
    } else if (languageName.contains('मराठी') || languageName.contains('Marathi')) {
      return 'mr';
    }
    return 'en';
  }
}
