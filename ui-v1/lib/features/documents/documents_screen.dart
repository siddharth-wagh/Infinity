import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'kyc/kyc_documents_screen.dart';
import 'cheques/cheque_management_screen.dart';
import 'sip_renewals/sip_renewals_screen.dart';

/// Government-style Documents screen - Plain, Bold, Powerful
class DocumentsScreen extends StatefulWidget {
  final int initialTab;
  
  const DocumentsScreen({super.key, this.initialTab = 0});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Government color palette
  static const Color primaryNavy = Color(0xFF1A237E);
  static const Color darkNavy = Color(0xFF0D1442);
  static const Color accentSaffron = Color(0xFFFF9933);
  static const Color accentGreen = Color(0xFF138808);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color borderGray = Color(0xFFE0E0E0);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTab,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGray,
      body: Column(
        children: [
          // Government-style Header
          _buildOfficialHeader(),
          
          // Navigation Tabs
          _buildTabBar(),
          
          // Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                KycDocumentsScreen(),
                ChequeManagementScreen(),
                SipRenewalsScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfficialHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [darkNavy, primaryNavy],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top bar with back and help
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => context.go('/dashboard'),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: accentGreen,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_user, color: Colors.white, size: 14),
                        SizedBox(width: 4),
                        Text(
                          'SECURE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.help_outline, color: Colors.white70),
                    onPressed: () => _showHelpDialog(),
                  ),
                ],
              ),
            ),
            
            // Main header content
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Row(
                children: [
                  // Official emblem/logo
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: accentSaffron, width: 2),
                    ),
                    child: const Icon(
                      Icons.account_balance,
                      color: primaryNavy,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Title section
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'DOCUMENT MANAGEMENT SYSTEM',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'KYC Verification • Cheque Processing • SIP Renewals',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 11,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Saffron-White-Green stripe
                        Row(
                          children: [
                            Container(width: 40, height: 3, color: accentSaffron),
                            Container(width: 40, height: 3, color: Colors.white),
                            Container(width: 40, height: 3, color: accentGreen),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          TabBar(
            controller: _tabController,
            indicatorColor: primaryNavy,
            indicatorWeight: 4,
            labelColor: primaryNavy,
            unselectedLabelColor: Colors.grey.shade600,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              letterSpacing: 0.5,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
            tabs: [
              _buildTab('KYC DOCUMENTS', Icons.badge, 0),
              _buildTab('CHEQUES', Icons.account_balance_wallet, 1),
              _buildTab('SIP RENEWALS', Icons.autorenew, 2),
            ],
          ),
          Container(height: 1, color: borderGray),
        ],
      ),
    );
  }

  Widget _buildTab(String label, IconData icon, int index) {
    final isSelected = _tabController.index == index;
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryNavy,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(Icons.help, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            const Text(
              'HELP & GUIDELINES',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHelpSection('KYC Documents', [
                'Upload identity proofs (Aadhaar, PAN, Passport)',
                'Resize to standard dimensions',
                'Add digital signature',
                'Compress for submission',
              ]),
              const Divider(height: 24),
              _buildHelpSection('Cheque Processing', [
                'Scan cancelled cheques',
                'Auto-crop to standard size',
                'Store bank details securely',
              ]),
              const Divider(height: 24),
              _buildHelpSection('SIP Renewals', [
                'Track renewal due dates',
                'Get timely alerts',
                'Mark renewals complete',
              ]),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryNavy,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            child: const Text('CLOSE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpSection(String title, List<String> points) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: primaryNavy,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        ...points.map((p) => Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.check_circle, size: 14, color: accentGreen),
              const SizedBox(width: 8),
              Expanded(
                child: Text(p, style: const TextStyle(fontSize: 13)),
              ),
            ],
          ),
        )),
      ],
    );
  }
}









