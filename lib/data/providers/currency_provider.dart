import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Currency state provider
final currentCurrencyProvider = StateNotifierProvider<CurrencyNotifier, String>((ref) {
  return CurrencyNotifier();
});

// Currency notifier for managing currency state
class CurrencyNotifier extends StateNotifier<String> {
  CurrencyNotifier() : super('INR') {
    _loadCurrentCurrency();
  }
  
  // Load current currency from storage
  Future<void> _loadCurrentCurrency() async {
    final prefs = await SharedPreferences.getInstance();
    final currency = prefs.getString('selected_currency') ?? 'INR';
    state = currency;
  }
  
  // Change currency
  Future<void> changeCurrency(String currencyCode) async {
    state = currencyCode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_currency', currencyCode);
  }
  
  // Get current currency code
  String get currentCurrencyCode => state;
  
  // Check if current currency is the specified currency
  bool isCurrentCurrency(String currencyCode) {
    return state == currencyCode;
  }
}

// Provider for getting all supported currencies
final supportedCurrenciesProvider = Provider<Map<String, String>>((ref) {
  return {
    'INR': 'Indian Rupee',
    'USD': 'US Dollar',
    'EUR': 'Euro',
    'GBP': 'British Pound',
  };
});

// Provider for getting current currency name
final currentCurrencyNameProvider = Provider<String>((ref) {
  final currentCurrency = ref.watch(currentCurrencyProvider);
  final supportedCurrencies = ref.watch(supportedCurrenciesProvider);
  return supportedCurrencies[currentCurrency] ?? 'Indian Rupee';
});
