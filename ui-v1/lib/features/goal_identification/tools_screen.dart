import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'retirement_calculator.dart';
import 'cash_surplus_calculator.dart';
import 'child_education_calculator_new.dart';
import 'risk_appetite_tracker.dart';
import 'insurance_calculator_screen.dart';
import 'swp_calculator.dart';
import 'calculators/las/las_page.dart';
import 'lifestyle_goal_calculator/lifestyle_goal_calculator_screen.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../widgets/infinity_navigation_header.dart';
import '../../widgets/calculator_disclaimer.dart';

// Premium color palette
const Color primaryGold = Color(0xFFD4AF37);
const Color deepBlue = Color(0xFF1E3A8A);
const Color softWhite = Color(0xFFF8FAFC);
const Color subtleGrey = Color(0xFF64748B);
const Color successGreen = Color(0xFF10B981);
const Color warningOrange = Color(0xFFF59E0B);
const Color errorRed = Color(0xFFEF4444);
const Color cashTeal = Color(0xFF14B8A6);
const Color riskPurple = Color(0xFF8B5CF6);
const Color educationIndigo = Color(0xFF6366F1);
const Color retirementBlue = Color(0xFF3B82F6);
const Color insuranceGreen = Color(0xFF10B981);

class GoalIdentificationScreen extends ConsumerStatefulWidget {
  const GoalIdentificationScreen({super.key});

  @override
  ConsumerState<GoalIdentificationScreen> createState() => _GoalIdentificationScreenState();
}

class _GoalIdentificationScreenState extends ConsumerState<GoalIdentificationScreen> {
  String? _selectedClientId;
  Client? _selectedClient;
  final TextEditingController _clientSearchController = TextEditingController();
  List<Client> _clientSuggestions = [];
  bool _isSearching = false;
  Timer? _searchDebounceTimer;

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    _clientSearchController.dispose();
    super.dispose();
  }

  void _searchClients(String query) {
    // Cancel previous timer
    _searchDebounceTimer?.cancel();
    
    // Set new timer for debounced search
    _searchDebounceTimer = Timer(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      
      if (query.isEmpty) {
        setState(() {
          _clientSuggestions = [];
          _isSearching = false;
        });
        return;
      }

      setState(() {
        _isSearching = true;
      });

      // Get clients data properly
      ref.read(clientsProvider.future).then((clients) {
        if (!mounted) return;
        
        final filtered = clients.where((client) {
          return client.name.toLowerCase().startsWith(query.toLowerCase()) ||
                 client.email?.toLowerCase().startsWith(query.toLowerCase()) == true ||
                 client.phone?.startsWith(query) == true;
        }).take(10).toList();

        setState(() {
          _clientSuggestions = filtered;
          _isSearching = false;
        });
      }).catchError((error) {
        if (!mounted) return;
      
        print('Error loading clients for search: $error');
        setState(() {
          _clientSuggestions = [];
          _isSearching = false;
        });
      });
    });
  }

  void _selectClient(Client client) {
    setState(() {
      _selectedClient = client;
      _selectedClientId = client.id;
      _clientSearchController.text = client.name;
      _clientSuggestions = [];
      _isSearching = false;
    });
  }

  void _clearClientSelection() {
    setState(() {
      _selectedClient = null;
      _selectedClientId = null;
      _clientSearchController.clear();
      _clientSuggestions = [];
      _isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Goal Identification',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: deepBlue,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: deepBlue),
          onPressed: () => context.go('/dashboard'),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: IconButton(
              icon: const Icon(Icons.refresh, color: subtleGrey),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Goal Identification refreshed'),
                    backgroundColor: successGreen,
                  ),
                );
              },
              tooltip: 'Refresh',
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Infinity Navigation Header
            const InfinityNavigationHeader(),
            const SizedBox(height: 6),
            
            // Header Section
            _buildHeaderSection(),
            const SizedBox(height: 8),
            
            // Client Selection Section
            _buildClientSelectionSection(),
            const SizedBox(height: 8),
            
            // Financial Calculators Section
            _buildCalculatorsSection(),
            const SizedBox(height: 8),
            
            // Additional Tools Section
            _buildAdditionalToolsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [deepBlue, deepBlue.withOpacity(0.9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: deepBlue.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.analytics, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Financial Calculators',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculatorsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CalculatorDisclaimer(),
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: primaryGold,
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Icon(Icons.calculate, color: Colors.white, size: 14),
            ),
            const SizedBox(width: 6),
            const Text(
              'Financial Calculators',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: deepBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, constraints) {
            int crossAxisCount;
            double childAspectRatio;
            
            if (constraints.maxWidth >= 1200) {
              // Desktop: 4 columns
              crossAxisCount = 4;
              childAspectRatio = 1.4;
            } else if (constraints.maxWidth >= 768) {
              // Tablet: 2 columns
              crossAxisCount = 2;
              childAspectRatio = 1.3;
            } else {
              // Mobile: 1 column
              crossAxisCount = 1;
              childAspectRatio = 2.2;
            }
            
            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: childAspectRatio,
              children: [
            _buildModernCalculatorCard(
              'Cash Surplus',
              'Excel-based cash flow analysis',
              Icons.account_balance_wallet,
              cashTeal,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CashSurplusCalculatorScreen(clientId: _selectedClientId),
                ),
              ),
            ),
            _buildModernCalculatorCard(
              'Child Education',
              'PMT/FV based education planning',
              Icons.school,
              educationIndigo,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChildEducationCalculatorNewScreen(clientId: _selectedClientId),
                ),
              ),
            ),
            _buildModernCalculatorCard(
              'Retirement',
              'Plan your retirement with precision',
              Icons.work_off,
              retirementBlue,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RetirementCalculatorScreen(clientId: _selectedClientId),
                ),
              ),
            ),
            _buildModernCalculatorCard(
              'Risk Appetite',
              'Assess your investment risk tolerance',
              Icons.psychology,
              riskPurple,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RiskAppetiteTrackerScreen(clientId: _selectedClientId),
                ),
              ),
            ),
            _buildModernCalculatorCard(
              'Insurance Calculator',
              'Calculate HLV and MediClaim needs',
              Icons.shield,
              insuranceGreen,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => InsuranceCalculatorScreen(clientId: _selectedClientId),
                ),
              ),
            ),
            _buildModernCalculatorCard(
              'SWP Calculator',
              'Systematic Withdrawal Plan analysis',
              Icons.trending_down,
              const Color(0xFF14B8A6),
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SWPCalculatorScreen(clientId: _selectedClientId),
                ),
              ),
            ),
            _buildModernCalculatorCard(
              'LAS Calculator',
              'Loan Against Securities - Redeem vs Loan',
              Icons.account_balance,
              const Color(0xFF5A4FF3),
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => LasPage(clientId: _selectedClientId),
                ),
              ),
            ),
            _buildModernCalculatorCard(
              'Lifestyle Goal Calculator',
              'Marriage, New Child, Child\'s Marriage & more',
              Icons.favorite,
              const Color(0xFFEC4899),
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => LifestyleGoalCalculatorScreen(clientId: _selectedClientId),
                ),
              ),
            ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildAdditionalToolsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: warningOrange,
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Icon(Icons.build, color: Colors.white, size: 14),
            ),
            const SizedBox(width: 6),
            const Text(
              'Additional Tools',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: deepBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _buildModernCalculatorCard(
          'Seed Data',
          'Manage and seed application data',
          Icons.cloud_upload,
          Colors.purple,
          () => context.go('/tools/seed'),
        ),
      ],
    );
  }

  Widget _buildModernCalculatorCard(
    String title,
    String description,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, color.withOpacity(0.02)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.black.withOpacity(0.06),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: color,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2C3E50),
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: 11,
                  color: const Color(0xFF6B7280),
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClientSelectionSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: successGreen,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 14),
              ),
              const SizedBox(width: 6),
              const Text(
                'Select Client',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: deepBlue,
                ),
              ),
              const Spacer(),
              if (_selectedClient != null)
                IconButton(
                  onPressed: _clearClientSelection,
                  icon: const Icon(Icons.close, size: 16),
                  color: errorRed,
                  tooltip: 'Clear',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: 6),
          
          // Client Search Field
          TextField(
            controller: _clientSearchController,
            onChanged: _searchClients,
            decoration: InputDecoration(
              hintText: 'Search clients by name, email, or phone...',
              prefixIcon: const Icon(Icons.search, color: primaryGold, size: 18),
              suffixIcon: _isSearching
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: subtleGrey.withOpacity(0.3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: subtleGrey.withOpacity(0.3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: primaryGold, width: 2),
              ),
              filled: true,
              fillColor: softWhite,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
          
          // Selected Client Display
          if (_selectedClient != null) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: successGreen.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: successGreen.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: successGreen,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _selectedClient!.name.isNotEmpty 
                          ? _selectedClient!.name[0].toUpperCase()
                          : 'C',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedClient!.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: deepBlue,
                          ),
                        ),
                        if (_selectedClient!.email != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            _selectedClient!.email!,
                            style: TextStyle(
                              fontSize: 11,
                              color: subtleGrey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        if (_selectedClient!.phone != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            _selectedClient!.phone!,
                            style: TextStyle(
                              fontSize: 11,
                              color: subtleGrey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.check_circle,
                    color: successGreen,
                    size: 16,
                  ),
                ],
              ),
            ),
          ],
          
          // Client Suggestions
          if (_clientSuggestions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              constraints: const BoxConstraints(maxHeight: 180),
              decoration: BoxDecoration(
                color: softWhite,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: subtleGrey.withOpacity(0.2)),
              ),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _clientSuggestions.length,
                itemBuilder: (context, index) {
                  final client = _clientSuggestions[index];
                  return Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: subtleGrey.withOpacity(0.1)),
                    ),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: primaryGold.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          client.name.isNotEmpty 
                              ? client.name[0].toUpperCase()
                              : 'C',
                          style: const TextStyle(
                            color: primaryGold,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      title: Text(
                        client.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: deepBlue,
                        ),
                      ),
                      subtitle: Text(
                        client.email ?? client.phone ?? '',
                        style: TextStyle(
                          color: subtleGrey,
                          fontSize: 12,
                        ),
                      ),
                      onTap: () => _selectClient(client),
                    ),
                  );
                },
              ),
            ),
          ],
          
          // No results found
          if (_clientSearchController.text.isNotEmpty && _clientSuggestions.isEmpty && _selectedClient == null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: softWhite,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: subtleGrey.withOpacity(0.2)),
              ),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.search_off, size: 32, color: subtleGrey),
                    SizedBox(height: 12),
                    Text(
                      'No results found',
                      style: TextStyle(
                        fontSize: 16,
                        color: deepBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Try a different search term',
                      style: TextStyle(
                        fontSize: 14,
                        color: subtleGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          
          // Info Text
          if (_selectedClient == null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: warningOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: warningOrange.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, color: warningOrange, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Select a client to save calculator results and track their financial planning progress.',
                      style: TextStyle(
                        fontSize: 12,
                        color: deepBlue,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

