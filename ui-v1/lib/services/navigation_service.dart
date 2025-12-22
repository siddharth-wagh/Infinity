class NavigationService {
  static String? _lastNavigationSource;

  static String? get lastNavigationSource => _lastNavigationSource;

  static void setNavigationSource(String source) {
    _lastNavigationSource = source;
    print('NavigationService: Set source to $source');
  }

  static void clearNavigationSource() {
    _lastNavigationSource = null;
    print('NavigationService: Cleared source');
  }
}
