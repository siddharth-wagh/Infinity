import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart' as launcher;
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/pdf_service.dart';
import '../../shared/universal_original_wrapper.dart';
import 'goals_screen.dart';
import 'touchpoints_screen.dart';
import 'meetings_screen.dart';
// Removed tools_screen.dart import
import '../../shared/section_card.dart';
import '../../shared/timeline.dart';
import '../../shared/timeline_horizontal.dart';
import 'client_profile_screen.dart';
import '../../shared/uppercase_text_formatter.dart';
import '../../shared/indian_currency_utils.dart';
import '../clients/widgets/client_avatar.dart';
import '../clients/widgets/debug_avatar_info.dart';
import 'widgets/client_attachments_panel.dart';
import '../../services/client_completion_service.dart';

// Helper class for tool type information
class ToolTypeInfo {
  final String name;
  final IconData icon;
  final Color color;
  
  ToolTypeInfo(this.name, this.icon, this.color);
}

class ClientDetailScreen extends ConsumerStatefulWidget {
  final String clientId;
  final String? returnRoute;

  const ClientDetailScreen({
    super.key,
    required this.clientId,
    this.returnRoute,
  });

  @override
  ConsumerState<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends ConsumerState<ClientDetailScreen> {
  int _currentIndex = 0;
  late ScrollController _scrollController;

  // Premium color palette
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color deepBlue = Color(0xFF1E3A8A);
  static const Color softWhite = Color(0xFFFAFAFA);
  static const Color subtleGrey = Color(0xFF6B7280);
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color clientTeal = Color(0xFF14B8A6);

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _refreshClientData() {
    // Check if widget is still mounted before using ref
    if (mounted) {
      ref.invalidate(clientsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Client data refreshed')),
      );
    }
  }

  void _returnToTool() {
    if (widget.returnRoute == null) return;
    
    // Navigate back to the appropriate calculator
    switch (widget.returnRoute) {
      case 'cash-surplus-calculator':
        context.go('/goal-identification');
        break;
      case 'child-education-calculator':
      case 'child-education-calculator-old':
        context.go('/goal-identification');
        break;
      case 'retirement-calculator':
        context.go('/goal-identification');
        break;
      case 'risk-appetite-tracker':
        context.go('/goal-identification');
        break;
      case 'insurance-calculator':
        context.go('/goal-identification');
        break;
      default:
        context.go('/goal-identification');
    }
  }

  @override
  Widget build(BuildContext context) {
    try {
      final clientAsync = ref.watch(selectedClientProvider(widget.clientId));
      
      // CRITICAL: Always show something to prevent blank page
      return Scaffold(
        backgroundColor: softWhite,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.black.withOpacity(0.05),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: deepBlue),
            onPressed: () => context.go('/clients'),
            tooltip: 'Back to Clients',
          ),
          title: Consumer(
            builder: (context, ref, _) {
              final clientAsync = ref.watch(selectedClientProvider(widget.clientId));
              if (clientAsync == null) {
                return const Text('Loading...');
              }
              final isIncomplete = ClientCompletionService.isIncomplete(clientAsync);
              return Row(
                children: [
                  if (isIncomplete) ...[
                    Tooltip(
                      message: 'Incomplete Profile\n\nMissing fields:\n${ClientCompletionService.getIncompleteFields(clientAsync).join('\n')}',
                      waitDuration: const Duration(milliseconds: 300),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.red,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.warning,
                          size: 20,
                          color: Colors.red,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      clientAsync.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              );
            },
          ),
          actions: [
            if (widget.returnRoute != null) ...[
              Container(
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [successGreen, successGreen.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: successGreen.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                  onPressed: () => _returnToTool(),
                  tooltip: 'Return to Tool',
                  style: IconButton.styleFrom(
                    padding: const EdgeInsets.all(12),
                  ),
                ),
              ),
            ],
            Container(
              margin: const EdgeInsets.only(right: 8),
              child: IconButton(
                icon: const Icon(Icons.refresh, color: subtleGrey),
                onPressed: _refreshClientData,
                tooltip: 'Refresh',
              ),
            ),
            Container(
              margin: const EdgeInsets.only(right: 16),
              child: ElevatedButton.icon(
                onPressed: () async {
                  if (clientAsync != null) {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ClientProfileScreen(
                          clientId: widget.clientId,
                          isNewClient: false,
                        ),
                      ),
                    );
                    if (result == true) {
                      _refreshClientData();
                    }
                  }
                },
                icon: const Icon(Icons.edit, size: 18),
                label: const Text('Edit'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGold,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
        body: UniversalOriginalWrapper.dashboard(
          scrollController: _scrollController,
          child: clientAsync == null 
            ? _buildLoadingState()
            : _buildClientContent(clientAsync),
        ),
      );
    } catch (e) {
      // CRITICAL: Fallback to prevent blank page
      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.grey),
            onPressed: () => context.go('/clients'),
            tooltip: 'Back to Clients',
          ),
          title: const Text(
            'Client Details',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'Something went wrong',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              SizedBox(height: 8),
              Text(
                'Please try refreshing the page',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(
            'Loading client data...',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildClientContent(Client client) {
    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          // Tab bar (pinned under app bar)
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TabBar(
              labelColor: Colors.white,
              unselectedLabelColor: Colors.grey[600],
              indicatorColor: const Color(0xFFFF6B35),
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorWeight: 3,
              labelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              tabs: const [
                Tab(text: 'Overview'),
                Tab(text: 'Goals'),
                Tab(text: 'Touchpoints'),
                Tab(text: 'MOM'),
              ],
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
            ),
          ),
          
          // Tab content fills viewport for better readability
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: [
                _buildOverviewTab(client),
                GoalsScreen(clientId: widget.clientId, embedded: true, heroTagSuffix: 'tab'),
                TouchpointsScreen(clientId: widget.clientId),
                MeetingsScreen(clientId: widget.clientId),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _closeDialogsSafely(BuildContext context) async {
    try {
      // Close all dialogs by popping until we reach the main screen
      while (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
        // Add a small delay to prevent rapid popping
        await Future.delayed(const Duration(milliseconds: 50));
      }
    } catch (e) {
      print('Error closing dialogs: $e');
    }
  }

  Color _getRiskColor(String riskProfile) {
    switch (riskProfile.toLowerCase()) {
      case 'conservative':
        return Colors.green;
      case 'moderately conservative':
        return const Color(0xFF8BC34A); // Light green
      case 'moderate':
        return Colors.orange;
      case 'moderately aggressive':
        return const Color(0xFFFF9800); // Orange
      case 'aggressive':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildGoogleSheetsDisclaimer() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF3B82F6).withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.info_outline,
              color: Color(0xFF3B82F6),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Data Synchronization Notice',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E40AF),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Any data added or updated in Google Sheets may take up to a minute to reflect in this application. Please be patient while the synchronization completes.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClientSummaryCard(Client client) {
    // Format AUM value
    final aumDisplay = client.aum != null
        ? client.aum! >= 10000000
            ? '\u20B9${(client.aum! / 10000000).toStringAsFixed(2)} Cr'
            : client.aum! >= 100000
                ? '\u20B9${(client.aum! / 100000).toStringAsFixed(2)} L'
                : '\u20B9${client.aum!.toStringAsFixed(2)}'
        : 'N/A';
    
    // Get risk profile color
    Color riskColor;
    switch (client.riskProfile.toLowerCase()) {
      case 'conservative':
        riskColor = successGreen;
        break;
      case 'moderately conservative':
        riskColor = Colors.lightGreen;
        break;
      case 'moderate':
        riskColor = warningOrange;
        break;
      case 'moderately aggressive':
        riskColor = Colors.deepOrange;
        break;
      case 'aggressive':
        riskColor = errorRed;
        break;
      default:
        riskColor = subtleGrey;
    }
    
    // Compact, sleek design
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: subtleGrey.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 600;
            
            return isWide 
              ? _buildWideClientSummary(context, client, aumDisplay, riskColor)
              : _buildNarrowClientSummary(context, client, aumDisplay, riskColor);
          }
        ),
      ),
    );
  }
  
  Widget _buildWideClientSummary(BuildContext context, Client client, String aumDisplay, Color riskColor) {
    final flagBadges = _buildClientFlagBadges(client);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left side: Compact Avatar
        Container(
          width: 100,
          padding: const EdgeInsets.only(right: 16),
          child: Column(
            children: [
              Container(
                height: 100,
                width: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: (client.aum ?? 0) > 50000
                          ? Colors.amber.withOpacity(0.2)
                          : Colors.black.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: InfinityClientAvatar(
                    aum: client.aum,
                    avatarModelUrl: 'https://models.readyplayer.me/68f361a4f0f0fcd4b7722957.glb',
                    profileImageUrl: client.profilePicturePath,
                    size: 100,
                    showBadge: true,
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // Right side: All info in bubble boxes filling the space
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Client name - larger and prominent
              Text(
                client.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A8A),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),

              if (flagBadges != null) ...[
                flagBadges,
                const SizedBox(height: 12),
              ],
              
              // All fields in bubble boxes - organized grid
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildEditableBubbleBox(
                    context,
                    label: 'Age',
                    value: client.age.toString(),
                    icon: Icons.cake,
                    color: deepBlue,
                    onSave: (value) async {
                      final age = int.tryParse(value);
                      if (age != null) {
                        await _updateClientField('age', age);
                      }
                    },
                  ),
                  _buildEditableBubbleBox(
                    context,
                    label: 'Risk',
                    value: client.riskProfile,
                    icon: Icons.trending_up,
                    color: riskColor,
                    isDropdown: true,
                    dropdownOptions: const ['conservative', 'moderate', 'aggressive'],
                    onSave: (value) async {
                      await _updateClientField('risk_profile', value);
                    },
                  ),
                  _buildEditableBubbleBox(
                    context,
                    label: 'AUM',
                    value: aumDisplay,
                    icon: Icons.account_balance_wallet,
                    color: Colors.green,
                    isCurrency: true,
                    onSave: (value) async {
                      final numValue = double.tryParse(value.replaceAll(RegExp('[^0-9.]'), ''));
                      if (numValue != null) {
                        await _updateClientField('aum', numValue);
                      }
                    },
                  ),
                  _buildEditableBubbleBox(
                    context,
                    label: 'SIP',
                    value: client.sipAmount != null
                        ? '\u20B9${NumberFormat('#,##,###').format(client.sipAmount)}'
                        : 'N/A',
                    icon: Icons.repeat,
                    color: primaryGold,
                    isCurrency: true,
                    onSave: (value) async {
                      final numValue = double.tryParse(value.replaceAll(RegExp('[^0-9.]'), ''));
                      if (numValue != null) {
                        await _updateClientField('sip_amount', numValue);
                      }
                    },
                  ),
                  _buildEditableBubbleBox(
                    context,
                    label: 'Area',
                    value: client.area ?? 'N/A',
                    icon: Icons.location_on,
                    color: errorRed,
                    onSave: (value) async {
                      await _updateClientField('area', value);
                    },
                  ),
                  _buildEditableBubbleBox(
                    context,
                    label: 'Source',
                    value: client.source ?? 'N/A',
                    icon: Icons.source,
                    color: subtleGrey,
                    onSave: (value) async {
                      await _updateClientField('source', value);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildCompactInfoChip(String label, String value, IconData icon, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: (color ?? deepBlue).withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: (color ?? deepBlue).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color ?? deepBlue),
          const SizedBox(width: 4),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 11,
              color: subtleGrey,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              color: color ?? deepBlue,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // New Notion-style editable bubble box
  Widget _buildEditableBubbleBox(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required Function(String) onSave,
    bool isDropdown = false,
    List<String>? dropdownOptions,
    bool isCurrency = false,
  }) {
    return InkWell(
      onTap: () async {
        if (isDropdown && dropdownOptions != null) {
          // Show dropdown menu
          await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: Text('Select $label'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: dropdownOptions.map((option) {
                  return ListTile(
                    title: Text(option),
                    selected: value.toLowerCase() == option.toLowerCase(),
                    selectedTileColor: color.withOpacity(0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      onSave(option);
                    },
                  );
                }).toList(),
              ),
            ),
          );
        } else {
          // Show text input dialog
          final controller = TextEditingController(text: value == 'N/A' ? '' : value.replaceAll(RegExp('[^0-9.]'), ''));
          await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: Text('Edit $label'),
              content: TextField(
                controller: controller,
                autofocus: true,
                keyboardType: isCurrency ? TextInputType.number : TextInputType.text,
                decoration: InputDecoration(
                  hintText: 'Enter $label',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: color, width: 2),
                  ),
                  prefixText: isCurrency ? '\u20B9 ' : null,
                ),
                onSubmitted: (val) {
                  Navigator.pop(context);
                  if (val.isNotEmpty) onSave(val);
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    if (controller.text.isNotEmpty) onSave(controller.text);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Save'),
                ),
              ],
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, size: 14, color: color),
            ),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 9,
                    color: subtleGrey,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    color: deepBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
            Icon(
              isDropdown ? Icons.arrow_drop_down : Icons.edit,
              size: 14,
              color: subtleGrey.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }
  
  
  Widget _buildNarrowClientSummary(BuildContext context, Client client, String aumDisplay, Color riskColor) {
    final flagBadges = _buildClientFlagBadges(client);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Compact centered avatar
        Container(
          height: 100,
          width: 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: (client.aum ?? 0) > 50000
                    ? Colors.amber.withOpacity(0.2)
                    : Colors.black.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: InfinityClientAvatar(
              aum: client.aum,
              avatarModelUrl: 'https://models.readyplayer.me/68f361a4f0f0fcd4b7722957.glb',
              profileImageUrl: client.profilePicturePath,
              size: 100,
              showBadge: true,
            ),
          ),
        ),
        const SizedBox(height: 12),
        
        // Client name
        Text(
          client.name,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E3A8A),
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 12),

        if (flagBadges != null) ...[
          flagBadges,
          const SizedBox(height: 12),
        ],
        
        // Original 6 core fields - Clean structured layout
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _buildEditableBubbleBox(
              context,
              label: 'Age',
              value: client.age.toString(),
              icon: Icons.cake,
              color: deepBlue,
              onSave: (value) async {
                final age = int.tryParse(value);
                if (age != null) {
                  await _updateClientField('age', age);
                }
              },
            ),
            _buildEditableBubbleBox(
              context,
              label: 'Risk',
              value: client.riskProfile,
              icon: Icons.trending_up,
              color: riskColor,
              isDropdown: true,
              dropdownOptions: const ['conservative', 'moderate', 'aggressive'],
              onSave: (value) async {
                await _updateClientField('risk_profile', value);
              },
            ),
            _buildEditableBubbleBox(
              context,
              label: 'AUM',
              value: aumDisplay,
              icon: Icons.account_balance_wallet,
              color: Colors.green,
              isCurrency: true,
              onSave: (value) async {
                final numValue = double.tryParse(value.replaceAll(RegExp('[^0-9.]'), ''));
                if (numValue != null) {
                  await _updateClientField('aum', numValue);
                }
              },
            ),
            _buildEditableBubbleBox(
              context,
              label: 'SIP',
              value: client.sipAmount != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.sipAmount)}'
                  : 'N/A',
              icon: Icons.repeat,
              color: primaryGold,
              isCurrency: true,
              onSave: (value) async {
                final numValue = double.tryParse(value.replaceAll(RegExp('[^0-9.]'), ''));
                if (numValue != null) {
                  await _updateClientField('sip_amount', numValue);
                }
              },
            ),
            _buildEditableBubbleBox(
              context,
              label: 'Area',
              value: client.area ?? 'N/A',
              icon: Icons.location_on,
              color: errorRed,
              onSave: (value) async {
                await _updateClientField('area', value);
              },
            ),
            _buildEditableBubbleBox(
              context,
              label: 'Source',
              value: client.source ?? 'N/A',
              icon: Icons.source,
              color: subtleGrey,
              onSave: (value) async {
                await _updateClientField('source', value);
              },
            ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildContactRow(IconData icon, String text, String url) {
    return GestureDetector(
      onTap: () async {
        try {
          final uri = Uri.parse(url);
          if (await launcher.canLaunchUrl(uri)) {
            await launcher.launchUrl(uri, mode: launcher.LaunchMode.platformDefault);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Cannot open this link')),
            );
          }
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error opening link: $e')),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFF6B35).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFFF6B35).withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: const Color(0xFFFF6B35)),
              const SizedBox(width: 10),
              Text(
                text,
                style: const TextStyle(
                  color: Color(0xFFFF6B35),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildQuickActionButton(BuildContext context, IconData icon, String tooltip, VoidCallback onPressed) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFF6B35).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFFF6B35).withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            color: const Color(0xFFFF6B35),
            size: 20,
          ),
        ),
      ),
    );
  }

  // bottom client bar removed per new layout; client summary shown in Overview instead

  Widget _buildInfoItem(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    Color? valueColor,
  }) {
    return Expanded(
      child: _HoverableInfoCard(
        label: label,
        value: value,
        icon: icon,
        valueColor: valueColor,
        onTap: label.toLowerCase() == 'risk profile' 
            ? () => _showRiskProfileDetails(context, value)
            : null,
      ),
    );
  }

  Widget? _buildClientFlagBadges(Client client) {
    final chips = <Widget>[];

    final bool zeroSipFlag = client.zeroSip ?? ((client.sipAmount ?? 0) <= 0);
    final bool zeroAumFlag = client.zeroAum ?? ((client.aum ?? 0) <= 0);
    final bool noGoalsFlag = client.noGoals ?? (client.goals == null || client.goals!.isEmpty);

    if (zeroSipFlag) {
      chips.add(_buildFlagChip('Zero SIP', errorRed));
    }

    if (zeroAumFlag) {
      chips.add(_buildFlagChip('Zero AUM', warningOrange));
    }

    if (noGoalsFlag) {
      chips.add(_buildFlagChip('No Goals', clientTeal));
    }

    if (chips.isEmpty) return null;

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: chips,
    );
  }

  Widget _buildFlagChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  String _formatBestCallTime(String bestCallTime) {
    final value = bestCallTime.toLowerCase();
    switch (value) {
      case 'morning':
        return 'Morning';
      case 'afternoon':
        return 'Afternoon';
      case 'evening':
        return 'Evening';
      default:
        // Custom time in HH:mm format
        try {
          final parts = value.split(':');
          if (parts.length == 2) {
            final hour = int.parse(parts[0]);
            final minute = int.parse(parts[1]);
            final period = hour >= 12 ? 'PM' : 'AM';
            final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
            return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
          }
        } catch (e) {
          // Invalid format, return as is
        }
        return bestCallTime;
    }
  }

  Widget _buildOverviewTab(Client client) {
    return PrimaryScrollController(
      controller: _scrollController,
      child: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Google Sheets Sync Disclaimer - At the top
          _buildGoogleSheetsDisclaimer(),
          const SizedBox(height: 16),
          
          // Client quick banner (compact)
          _buildClientSummaryCard(client),
          const SizedBox(height: 24),

          // Two-column responsive layout for overview and goals
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 900;
              return isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left column: personal + financial + IDs + tasks
                        Expanded(child: _buildOverviewLeftColumn(client)),
                        const SizedBox(width: 16),
                        // Right column: goals snapshot (embedded list with FAB in tab)
                        Expanded(
                          child: Card(
                            elevation: 1,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(child: _buildSectionHeader(context, 'Goals')),
                                      IconButton(
                                        icon: const Icon(Icons.add),
                                        onPressed: () => _showAddGoalDialog(context),
                                        tooltip: 'Add Goal',
                                        style: IconButton.styleFrom(
                                          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                          foregroundColor: Theme.of(context).primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  GoalsScreen(clientId: widget.clientId, embedded: true, heroTagSuffix: 'overview_wide'),
                                  const SizedBox(height: 16),
                                  _buildSectionHeader(context, 'Goal Identification Tools Used'),
                                  const SizedBox(height: 8),
                                  _buildToolsUsedSection(widget.clientId),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildOverviewLeftColumn(client),
                        const SizedBox(height: 16),
                        Card(
                          elevation: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: _buildSectionHeader(context, 'Goals')),
                                    IconButton(
                                      icon: const Icon(Icons.add),
                                      onPressed: () => _showAddGoalDialog(context),
                                      tooltip: 'Add Goal',
                                      style: IconButton.styleFrom(
                                        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                        foregroundColor: Theme.of(context).primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                GoalsScreen(clientId: widget.clientId, embedded: true, heroTagSuffix: 'overview_narrow'),
                                const SizedBox(height: 16),
                                _buildSectionHeader(context, 'Goal Identification Tools Used'),
                                const SizedBox(height: 8),
                                _buildToolsUsedSection(widget.clientId),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
            },
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildOverviewLeftColumn(Client client) {
    // Helper to get month name from date
    String getMonthName(DateTime? date) {
      if (date == null) return 'N/A';
      const monthNames = ['January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'];
      return monthNames[date.month - 1];
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Source Profile
        _buildAccordionCard(
          title: 'Source Profile',
          children: [
            _buildEditableInfoRow(
              label: 'Client Creation Year',
              value: client.clientCreationYear != null 
                  ? client.clientCreationYear.toString() 
                  : 'N/A',
              fieldName: 'client_creation_year',
              isInteger: true,
              onSave: (value) async {
                await _updateClientField('client_creation_year', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'Source',
              value: client.source ?? 'N/A',
              fieldName: 'source',
              onSave: (value) async {
                await _updateClientField('source', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'Source Description',
              value: client.sourceDescription ?? 'N/A',
              fieldName: 'source_description',
              onSave: (value) async {
                await _updateClientField('source_description', value);
              },
            ),
          ],
        ),
        const SizedBox(height: 24),
        // 2. Client Personal Profile
        _buildAccordionCard(
          title: 'Client Personal Profile',
          children: [
            _buildEditableInfoRow(
              label: 'Client Name',
              value: client.name,
              fieldName: 'name',
              onSave: (value) async {
                await _updateClientField('name', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'Notes',
              value: client.notes ?? 'N/A',
              fieldName: 'notes',
              onSave: (value) async {
                await _updateClientField('notes', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'Birthdate',
              value: client.dateOfBirth != null
                  ? DateFormat('dd/MM/yyyy').format(client.dateOfBirth!)
                  : 'N/A',
              fieldName: 'date_of_birth',
              isDate: true,
              onSave: (value) async {
                await _updateClientField('date_of_birth', value);
              },
            ),
            const Divider(),
            _buildInfoRow('Birthmonth', client.dateOfBirth != null
                ? getMonthName(client.dateOfBirth)
                : 'N/A'),
            const Divider(),
            _buildEditableInfoRow(
              label: 'Gender',
              value: client.gender ?? 'N/A',
              fieldName: 'gender',
              isDropdown: true,
              dropdownOptions: const ['MALE', 'FEMALE', 'OTHER'],
              onSave: (value) async {
                await _updateClientField('gender', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'Marital Status',
              value: client.maritalStatus ?? 'N/A',
              fieldName: 'marital_status',
              isDropdown: true,
              dropdownOptions: const ['SINGLE', 'MARRIED', 'DIVORCED', 'WIDOWED'],
              onSave: (value) async {
                await _updateClientField('marital_status', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'Occupation',
              value: client.occupation ?? 'N/A',
              fieldName: 'occupation',
              onSave: (value) async {
                await _updateClientField('occupation', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'Income Group',
              value: client.incomeGroup ?? 'N/A',
              fieldName: 'income_group',
              onSave: (value) async {
                await _updateClientField('income_group', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'Dependants',
              value: client.dependants != null ? '${client.dependants}' : 'N/A',
              fieldName: 'dependants',
              isInteger: true,
              onSave: (value) async {
                await _updateClientField('dependants', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'Contact no.',
              value: client.phone ?? 'N/A',
              fieldName: 'phone',
              onSave: (value) async {
                await _updateClientField('phone', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'Email ID',
              value: client.email ?? 'N/A',
              fieldName: 'email',
              onSave: (value) async {
                await _updateClientField('email', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'Area',
              value: client.area ?? 'N/A',
              fieldName: 'area',
              onSave: (value) async {
                await _updateClientField('area', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'Client Risk Profile',
              value: (client.riskProfile.isNotEmpty)
                  ? '${client.riskProfile[0].toUpperCase()}${client.riskProfile.substring(1)}'
                  : 'N/A',
              fieldName: 'risk_profile',
              isDropdown: true,
              dropdownOptions: const ['conservative', 'moderate', 'aggressive'],
              onSave: (value) async {
                await _updateClientField('risk_profile', value);
              },
            ),
          ],
        ),
        const SizedBox(height: 24),
        // 3. Product Profile
        _buildAccordionCard(
          title: 'Product Profile',
          children: [
            _buildEditableInfoRow(
              label: 'Total AUM of Client',
              value: client.aum != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.aum)}'
                  : 'N/A',
              fieldName: 'aum',
              isCurrency: true,
              displayValue: client.aum != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.aum)}'
                  : 'N/A',
              onSave: (value) async {
                await _updateClientField('aum', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'SIP',
              value: client.sipAmount != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.sipAmount)}'
                  : 'N/A',
              fieldName: 'sip_amount',
              isCurrency: true,
              displayValue: client.sipAmount != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.sipAmount)}'
                  : 'N/A',
              onSave: (value) async {
                await _updateClientField('sip_amount', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'Term',
              value: client.term != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.term)}'
                  : 'N/A',
              fieldName: 'term',
              isCurrency: true,
              displayValue: client.term != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.term)}'
                  : 'N/A',
              onSave: (value) async {
                await _updateClientField('term', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'Health',
              value: client.health != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.health)}'
                  : 'N/A',
              fieldName: 'health',
              isCurrency: true,
              displayValue: client.health != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.health)}'
                  : 'N/A',
              onSave: (value) async {
                await _updateClientField('health', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'PA',
              value: client.pa != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.pa)}'
                  : 'N/A',
              fieldName: 'pa',
              isCurrency: true,
              displayValue: client.pa != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.pa)}'
                  : 'N/A',
              onSave: (value) async {
                await _updateClientField('pa', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'SWP Corpus',
              value: client.swpCorpus != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.swpCorpus)}'
                  : 'N/A',
              fieldName: 'swp_corpus',
              isCurrency: true,
              displayValue: client.swpCorpus != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.swpCorpus)}'
                  : 'N/A',
              onSave: (value) async {
                await _updateClientField('swp_corpus', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'PMS AIF',
              value: client.pmsAif != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.pmsAif)}'
                  : 'N/A',
              fieldName: 'pms_aif',
              isCurrency: true,
              displayValue: client.pmsAif != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.pmsAif)}'
                  : 'N/A',
              onSave: (value) async {
                await _updateClientField('pms_aif', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'LAS',
              value: client.las != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.las)}'
                  : 'N/A',
              fieldName: 'las',
              isCurrency: true,
              displayValue: client.las != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.las)}'
                  : 'N/A',
              onSave: (value) async {
                await _updateClientField('las', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'LI Premium (Savings Plan)',
              value: client.liPremium != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.liPremium)}'
                  : 'N/A',
              fieldName: 'li_premium',
              isCurrency: true,
              displayValue: client.liPremium != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.liPremium)}'
                  : 'N/A',
              onSave: (value) async {
                await _updateClientField('li_premium', value);
              },
            ),
            const Divider(),
            _buildEditableInfoRow(
              label: 'ULIPs',
              value: client.ulips != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.ulips)}'
                  : 'N/A',
              fieldName: 'ulips',
              isCurrency: true,
              displayValue: client.ulips != null
                  ? '\u20B9${NumberFormat('#,##,###').format(client.ulips)}'
                  : 'N/A',
              onSave: (value) async {
                await _updateClientField('ulips', value);
              },
            ),
          ],
        ),
        const SizedBox(height: 24),
        // 4. Servicing
        _buildAccordionCard(
          title: 'Servicing',
          children: [
            _buildInfoRow('Touchpoints', '${client.touchpoints?.length ?? 0}'),
            const Divider(),
            _buildInfoRow('Goals Mapped', '${client.goals?.length ?? 0}'),
          ],
        ),
        const SizedBox(height: 24),
        SectionCard(
          title: 'Attachments',
          child: ClientAttachmentsPanel(clientId: client.id),
        ),
        const SizedBox(height: 24),
        SectionCard(
          title: 'Pending Tasks',
          child: client.tasks.isEmpty
              ? const Center(child: Text('No pending tasks'))
              : Column(
                children: client.tasks
                    .where((task) => task.status == TaskStatus.pending)
                    .map((task) => Card(
                          elevation: 1,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(Icons.check_circle_outline),
                            title: Text(task.title),
                            subtitle: Text('Due: ${task.dueDate}'),
                            trailing: const Icon(Icons.chevron_right),
                          ),
                        ))
                    .toList(),
              ),
        ),
        const SizedBox(height: 24),
        // Life Events Timeline (Horizontal)
        SectionCard(
          title: 'Life Events Timeline',
          child: HorizontalTimelineWidget(
            events: client.events,
            title: 'Timeline',
          ),
        ),
      ],
    );
  }



  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableInfoRow({
    required String label,
    required String value,
    required String fieldName,
    required Function(dynamic) onSave,
    bool isCurrency = false,
    bool isNumber = false,
    bool isInteger = false,
    bool isDate = false,
    bool isDropdown = false,
    List<String>? dropdownOptions,
    String? displayValue,
  }) {
    final display = displayValue ?? value;
    final isEditable = value != 'N/A' && value != '-';
    
    return InkWell(
      onTap: () async {
        if (isDropdown && dropdownOptions != null) {
          // Show dropdown menu
          await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: Text('Select $label'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: dropdownOptions.map((option) {
                  return ListTile(
                    title: Text(option),
                    selected: display.toLowerCase() == option.toLowerCase(),
                    selectedTileColor: Theme.of(context).primaryColor.withOpacity(0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      onSave(option);
                    },
                  );
                }).toList(),
              ),
            ),
          );
        } else if (isDate) {
          // Show date picker
          final DateTime? picked = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(1900),
            lastDate: DateTime.now(),
          );
          if (picked != null) {
            onSave(picked);
          }
        } else {
          // Show text input dialog
          final controller = TextEditingController(
            text: isEditable ? (isCurrency || isNumber || isInteger 
              ? display.replaceAll(RegExp('[^0-9.]'), '') 
              : display) : '',
          );
          await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: Text('Edit $label'),
              content: TextField(
                controller: controller,
                autofocus: true,
                keyboardType: isCurrency || isNumber || isInteger 
                  ? TextInputType.number 
                  : TextInputType.text,
                decoration: InputDecoration(
                  hintText: 'Enter $label',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixText: isCurrency ? '\u20B9 ' : null,
                ),
                onSubmitted: (val) {
                  Navigator.pop(context);
                  if (val.isNotEmpty) {
                    if (isInteger) {
                      final intVal = int.tryParse(val);
                      if (intVal != null) onSave(intVal);
                    } else if (isNumber || isCurrency) {
                      final numVal = double.tryParse(val.replaceAll(RegExp('[^0-9.]'), ''));
                      if (numVal != null) onSave(numVal);
                    } else {
                      onSave(val);
                    }
                  }
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    if (controller.text.isNotEmpty) {
                      if (isInteger) {
                        final intVal = int.tryParse(controller.text);
                        if (intVal != null) onSave(intVal);
                      } else if (isNumber || isCurrency) {
                        final numVal = double.tryParse(controller.text.replaceAll(RegExp('[^0-9.]'), ''));
                        if (numVal != null) onSave(numVal);
                      } else {
                        onSave(controller.text);
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Save'),
                ),
              ],
            ),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 120,
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      display,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isDropdown ? Icons.arrow_drop_down : Icons.edit,
                    size: 16,
                    color: Colors.grey[400],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _normalizeToAllowed(String? value, List<String> options) {
    if (value == null) return null;
    final trimmed = value.trim();
    // Try exact match
    if (options.contains(trimmed)) return trimmed;
    // Try case-insensitive matches commonly used
    final lower = trimmed.toLowerCase();
    final upper = trimmed.toUpperCase();
    if (options.contains(lower)) return lower;
    if (options.contains(upper)) return upper;
    // Gender short codes mapping
    if (options.contains('MALE') || options.contains('FEMALE') || options.contains('OTHER')) {
      if (upper == 'M') return 'MALE';
      if (upper == 'F') return 'FEMALE';
      if (upper == 'O' || upper == 'OTHERS' || upper == 'OTHER') return 'OTHER';
    }
    return null; // let user choose
  }

  Widget _buildDropdownRow(String label, String? currentValue, List<String> options, Function(String?) onChanged, {Map<String, String>? displayNames}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _normalizeToAllowed(currentValue, options),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                isDense: true,
              ),
              items: options.map((option) {
                final displayText = displayNames?[option.toLowerCase()] ?? option;
                return DropdownMenuItem<String>(
                  value: option,
                  child: Text(displayText),
                );
              }).toList(),
              onChanged: onChanged,
              isExpanded: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccordionCard({required String title, required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 6)),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          title: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
          ],
        ),
      ),
    );
  }

  Future<void> _updateClientField(String fieldName, dynamic value) async {
    try {
      final currentClient = ref.read(selectedClientProvider(widget.clientId));
      if (currentClient == null) return;
      
      // Create updated client with new field value
      final updatedClient = currentClient.copyWith(
        // Basic fields
        age: fieldName == 'age' ? value as int : currentClient.age,
        riskProfile: fieldName == 'risk_profile' ? value as String : currentClient.riskProfile,
        aum: fieldName == 'aum' ? value as double : currentClient.aum,
        sipAmount: fieldName == 'sip_amount' ? value as double : currentClient.sipAmount,
        area: fieldName == 'area' ? value as String : currentClient.area,
        source: fieldName == 'source' ? value as String : currentClient.source,
        phone: fieldName == 'phone' ? value as String : currentClient.phone,
        email: fieldName == 'email' ? value as String : currentClient.email,
        name: fieldName == 'name' ? value as String : currentClient.name,
        notes: fieldName == 'notes' ? value as String : currentClient.notes,
        // Personal profile fields
        dateOfBirth: fieldName == 'date_of_birth' ? value as DateTime : currentClient.dateOfBirth,
        gender: fieldName == 'gender' ? value as String : currentClient.gender,
        maritalStatus: fieldName == 'marital_status' ? value as String : currentClient.maritalStatus,
        occupation: fieldName == 'occupation' ? value as String : currentClient.occupation,
        incomeGroup: fieldName == 'income_group' ? value as String : currentClient.incomeGroup,
        dependants: fieldName == 'dependants' ? value as int : currentClient.dependants,
        // Source profile fields
        clientCreationYear: fieldName == 'client_creation_year' ? value as int : currentClient.clientCreationYear,
        sourceDescription: fieldName == 'source_description' ? value as String : currentClient.sourceDescription,
        // Product profile fields
        term: fieldName == 'term' ? value as double : currentClient.term,
        health: fieldName == 'health' ? value as double : currentClient.health,
        pa: fieldName == 'pa' ? value as double : currentClient.pa,
        swpCorpus: fieldName == 'swp_corpus' ? value as double : currentClient.swpCorpus,
        pmsAif: fieldName == 'pms_aif' ? value as double : currentClient.pmsAif,
        las: fieldName == 'las' ? value as double : currentClient.las,
        liPremium: fieldName == 'li_premium' ? value as double : currentClient.liPremium,
        ulips: fieldName == 'ulips' ? value as double : currentClient.ulips,
      );
      
      // Update in database - use provider to trigger auto-sync
      await ref.read(updateClientProvider(updatedClient).future);
      
      // Refresh the client data to reflect changes everywhere
      ref.invalidate(selectedClientProvider(widget.clientId));
      ref.invalidate(clientsProvider);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Client information updated'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating client: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }



  Widget? _buildFloatingActionButton() {
    switch (_currentIndex) {
      case 0: // Overview
        return FloatingActionButton(
          heroTag: 'overviewFab_${widget.clientId}',
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ClientProfileScreen(
                  clientId: widget.clientId,
                  isNewClient: false,
                ),
              ),
            );
            
            // If client was updated, refresh the data
            if (result == true) {
              _refreshClientData();
            }
          },
          child: const Icon(Icons.edit),
          tooltip: 'Edit Client',
        );
      case 1: // Goals/Timeline
        return FloatingActionButton(
          heroTag: 'goalsTabFab_${widget.clientId}',
          onPressed: () => _showAddGoalDialog(context),
          child: const Icon(Icons.add),
          tooltip: 'Add Goal',
        );
      case 2: // Touchpoints
        return null; // TouchpointsScreen has its own FAB
      default:
        return null;
    }
  }

  void _showDeleteClientDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Client'),
          content: const Text(
            'Are you sure you want to delete this client? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                // TODO: Implement client deletion
                Navigator.pop(context); // Return to clients list
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _showAddGoalDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final targetAmountController = TextEditingController();
    final currentAmountController = TextEditingController();
    final notesController = TextEditingController();
    
    GoalType selectedType = GoalType.retirement;
    DateTime selectedDate = DateTime.now().add(const Duration(days: 365 * 5)); // Default to 5 years from now
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Add New Goal'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Goal name
                      TextFormField(
controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Goal Name',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a goal name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Goal type
                      DropdownButtonFormField<GoalType>(
                        value: selectedType,
                        decoration: const InputDecoration(
                          labelText: 'Goal Type',
                          border: OutlineInputBorder(),
                        ),
                        items: GoalType.values.map((type) {
                          return DropdownMenuItem<GoalType>(
                            value: type,
                            child: Text(type.name.toUpperCase()),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              selectedType = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Target date
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setState(() {
                              selectedDate = picked;
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Target Date',
                            border: OutlineInputBorder(),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(DateFormat('dd/MM/yyyy').format(selectedDate)),
                              const Icon(Icons.calendar_today),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Target amount
                      TextFormField(
controller: targetAmountController,
                        decoration: const InputDecoration(
                          labelText: 'Target Amount',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter target amount';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Current amount
                      TextFormField(
controller: currentAmountController,
                        decoration: const InputDecoration(
                          labelText: 'Current Amount',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Notes
                      TextFormField(
controller: notesController,
                        decoration: const InputDecoration(
                          labelText: 'Notes',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(context);
                      
                      try {
                        final goal = Goal(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          clientId: widget.clientId,
                          name: nameController.text,
                          type: selectedType,
                          targetDate: selectedDate,
                          targetAmount: double.tryParse(targetAmountController.text) ?? 0.0,
                          currentAmount: currentAmountController.text.isNotEmpty
                              ? (double.tryParse(currentAmountController.text) ?? 0.0)
                              : 0,
                          notes: notesController.text.isNotEmpty
                              ? notesController.text
                              : null,
                        );
                        
                        // Check if widget is still mounted before using ref
                        if (!mounted) return;
                        
                        // Save goal to database
                        await ref.read(addGoalProvider(goal).future);
                        
                        // Check if widget is still mounted before using ref
                        if (mounted) {
                          // Refresh the goals data and timeline
                          ref.invalidate(clientGoalsProvider(widget.clientId));
                          ref.invalidate(selectedClientProvider(widget.clientId));
                        }
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Goal created successfully!')),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error adding goal: $e')),
                        );
                      }
                    }
                  },
                  child: const Text('Add Goal'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _exportClientReport() async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // Check if widget is still mounted before using ref
      if (!mounted) return;
      
      // Get client data
      final clientAsync = ref.read(selectedClientProvider(widget.clientId));
      if (clientAsync == null) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Client not found')),
        );
        return;
      }

      // Check if widget is still mounted before using ref
      if (!mounted) return;
      
      // Get related data (resolve AsyncValues)
      final goals = await ref.read(clientGoalsProvider(widget.clientId).future);
      final touchpoints = await ref.read(clientTouchpointsProvider(widget.clientId).future);
      final tools = await ref.read(clientUsedToolsProvider(widget.clientId).future);

      // Close loading dialog
      Navigator.pop(context);

      // Offer download/share cross-platform
      try {
        // Web-friendly download via bytes
        final bytes = await PdfService.generateClientReportBytes(
          clientAsync,
          goals,
          touchpoints,
          tools,
        );
        await Printing.layoutPdf(
          onLayout: (format) async => bytes,
          name: 'Client Report - ${clientAsync.name}',
        );
      } catch (_) {}

    } catch (e) {
      // Close loading dialog if still open
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating PDF: $e')),
      );
    }
  }

  Widget _buildToolsUsedSection(String clientId) {
    return Consumer(
      builder: (context, ref, child) {
        // Check if widget is still mounted before using ref
        if (!mounted) {
          return const SizedBox.shrink();
        }
        
        return FutureBuilder<List<UsedTool>>(
          future: ref.read(clientUsedToolsProvider(clientId).future),
          builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (snapshot.hasError) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.red[600]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Error loading tools: ${snapshot.error}',
                    style: TextStyle(color: Colors.red[600]),
                  ),
                ),
              ],
            ),
          );
        }
        
        final tools = snapshot.data ?? [];
        
        if (tools.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.analytics_outlined,
                  size: 48,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No tools used yet',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Use financial calculators to generate tools for this client',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[500],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }
        
        // Display tools in a simple list format for now
        return Column(
          children: tools.map((tool) => _buildSimpleToolCard(context, tool)).toList(),
        );
          },
        );
      },
    );
  }

  Widget _buildToolCard(BuildContext context, UsedTool tool) {
    try {
      final toolType = _getToolTypeInfo(tool.type, notes: tool.notes);
      final results = tool.results ?? {};
      
      return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            toolType.color.withValues(alpha: 0.1),
            toolType.color.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: toolType.color.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: toolType.color.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showToolDetails(context, tool),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with icon and type
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: toolType.color.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        toolType.icon,
                        color: toolType.color,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _extractToolName(tool.notes, results: tool.results) ?? toolType.name,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: toolType.color,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Key result display
                if (results.isNotEmpty) ...[
                  _buildKeyResult(context, results, toolType),
                  const SizedBox(height: 8),
                ],
                
                // Date and notes
                Text(
                  DateFormat('MMM dd, yyyy').format(tool.date),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (tool.notes != null && tool.notes!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    tool.notes!,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                
                const Spacer(),
                
                // View details button
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: toolType.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.visibility_outlined,
                            size: 12,
                            color: toolType.color,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'View',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: toolType.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    } catch (e) {
      print('Error building tool card: $e');
      // Fallback to simple card
        return Card(
        child: ListTile(
          leading: Icon(_getToolTypeIcon(tool.type)),
          title: Text(_extractToolName(tool.notes, results: tool.results) ?? 'Financial Tool'),
          subtitle: Text(DateFormat('MMM dd, yyyy').format(tool.date)),
          onTap: () => _showToolDetails(context, tool),
        ),
      );
    }
  }

  Widget _buildSimpleToolCard(BuildContext context, UsedTool tool) {
    final toolType = _getToolTypeInfo(tool.type, notes: tool.notes);
    final keyResult = _getKeyResult(tool.results ?? {});
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: toolType.color.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _showSimpleToolDetails(context, tool),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: toolType.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        toolType.icon,
                        color: toolType.color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            toolType.name,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: toolType.color,
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (keyResult.isNotEmpty)
                            Text(
                              keyResult,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('MMM dd, yyyy').format(tool.date),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.grey[400],
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Delete button
          IconButton(
            onPressed: () => _deleteTool(context, tool),
            icon: Icon(
              Icons.delete_outline,
              color: Colors.red[400],
              size: 20,
            ),
            tooltip: 'Delete tool',
            padding: const EdgeInsets.all(8),
            constraints: const BoxConstraints(
              minWidth: 40,
              minHeight: 40,
            ),
          ),
        ],
      ),
    );
  }

  String _getKeyResult(Map<String, dynamic> results) {
    // Handle risk appetite results
    if (results.containsKey('category') && results.containsKey('totalScore')) {
      final category = results['category'] as String;
      final totalScore = results['totalScore'] as int;
      return '$category (Score: $totalScore)';
    }
    
    // Handle other tool results
    if (results.containsKey('corpusNeeded')) {
      return 'Corpus: ${_formatCurrency(results['corpusNeeded'])}';
    } else if (results.containsKey('monthlyRequired')) {
      return 'Monthly: ${_formatCurrency(results['monthlyRequired'])}';
    } else if (results.containsKey('monthlySurplus')) {
      return 'Surplus: ${_formatCurrency(results['monthlySurplus'])}';
    } else if (results.containsKey('totalCostOverDuration')) {
      return 'Total Cost: ${_formatCurrency(results['totalCostOverDuration'])}';
    }
    return '';
  }

  void _showSimpleToolDetails(BuildContext context, UsedTool tool) {
    final toolType = _getToolTypeInfo(tool.type);
    final results = tool.results ?? {};
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
            maxWidth: MediaQuery.of(context).size.width * 0.9,
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: toolType.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      toolType.icon,
                      color: toolType.color,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _extractToolName(tool.notes, results: tool.results) ?? toolType.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                DateFormat('MMMM dd, yyyy â€¢ h:mm a').format(tool.date),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 16),
              if (results.isNotEmpty) ...[
                Text(
                  'Key Results',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: toolType.color,
                  ),
                ),
                const SizedBox(height: 12),
                ..._buildKeyResults(results, toolType),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: toolType.color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Close'),
                ),
              ),
            ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildKeyResults(Map<String, dynamic> results, ToolTypeInfo toolType) {
    // Special handling for risk appetite results
    if (toolType.name.toLowerCase().contains('risk') || 
        results.containsKey('totalScore') || 
        results.containsKey('category')) {
      return _buildRiskAppetiteResults(results, toolType);
    }
    
    // Special handling for child education results
    if (toolType.name.toLowerCase().contains('education') || 
        toolType.name.toLowerCase().contains("'s education") ||
        results.containsKey('totalMonthlySip') ||
        results.containsKey('stage8th10th') ||
        results.containsKey('stage11th12th') ||
        results.containsKey('stageGraduation') ||
        results.containsKey('stagePostGrad')) {
      return _buildChildEducationResults(results, toolType);
    }
    
    final importantKeys = [
      // Old calculator keys
      'corpusNeeded', 'monthlyRequired', 'yearlyRequired', 'lumpSumNow',
      'monthlySurplus', 'annualSurplus', 'totalCostOverDuration',
      'shortfall', 'fvExisting',
      // New Cash Surplus Calculator keys
      'totalInsurance', 'totalInvestments', 'totalLoansEmi', 'totalMonthlyExpenses',
      'totalInvestmentSummary', 'monthlyOutflow', 'monthlyInvestmentAllocation',
      'expenseToInvestmentRatio', 'totalMonthlyCommitment',
      // New Child Education Calculator keys
      'totalFutureValue', 'totalMonthlySip', 'totalCurrentCost', 'totalInflationAdjustedCost',
      'averageYearsToEducation', 'weightedAverageReturn'
    ];
    
    final widgets = <Widget>[];
    for (final key in importantKeys) {
      if (results.containsKey(key)) {
        widgets.add(_buildKeyResultItem(key, results[key], toolType));
      }
    }
    
    return widgets;
  }

  List<Widget> _buildChildEducationResults(Map<String, dynamic> results, ToolTypeInfo toolType) {
    final widgets = <Widget>[];
    
    // Extract child name from tool type or results
    final childName = _extractChildNameFromResults(results) ?? 'Child';
    
    // Summary section
    widgets.add(_buildEducationSummaryCard(results, toolType, childName));
    
    // SIP breakdown by education stage
    widgets.add(_buildSIPBreakdownCard(results, toolType));
    
    // Analytics and insights
    widgets.add(_buildEducationAnalyticsCard(results, toolType));
    
    // Timeline and milestones
    widgets.add(_buildEducationTimelineCard(results, toolType));
    
    return widgets;
  }

  Widget _buildEducationSummaryCard(Map<String, dynamic> results, ToolTypeInfo toolType, String childName) {
    final totalMonthlySip = results['totalMonthlySip'] ?? 0.0;
    final totalFutureValue = results['totalFutureValue'] ?? 0.0;
    final totalCurrentCost = results['totalCurrentCost'] ?? 0.0;
    final inflationAdjustedCost = results['totalInflationAdjustedCost'] ?? 0.0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: toolType.color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: toolType.color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.school, color: toolType.color, size: 20),
              const SizedBox(width: 8),
              Text(
                '$childName\'s Education Plan Summary',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: toolType.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  'Monthly SIP Required',
                  _formatCurrency(totalMonthlySip),
                  Icons.trending_up,
                  toolType.color,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSummaryItem(
                  'Total Future Cost',
                  _formatCurrency(totalFutureValue),
                  Icons.account_balance_wallet,
                  toolType.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  'Current Cost',
                  _formatCurrency(totalCurrentCost),
                  Icons.money,
                  Colors.grey[600]!,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSummaryItem(
                  'Inflation Impact',
                  _formatCurrency(inflationAdjustedCost - totalCurrentCost),
                  Icons.trending_up,
                  Colors.orange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSIPBreakdownCard(Map<String, dynamic> results, ToolTypeInfo toolType) {
    final stages = [
      {'name': '8th-10th Standard', 'key': 'stage8th10th', 'icon': Icons.school},
      {'name': '11th-12th Standard', 'key': 'stage11th12th', 'icon': Icons.school},
      {'name': 'Graduation', 'key': 'stageGraduation', 'icon': Icons.emoji_events},
      {'name': 'Post-Graduation', 'key': 'stagePostGrad', 'icon': Icons.workspace_premium},
    ];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics, color: toolType.color, size: 20),
              const SizedBox(width: 8),
              Text(
                'SIP Breakdown by Education Stage',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: toolType.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...stages.map((stage) {
            final stageData = results[stage['key']] as Map<String, dynamic>?;
            if (stageData == null) return const SizedBox.shrink();
            
            final monthlySip = stageData['monthlySip'] ?? 0.0;
            final futureCost = stageData['futureCost'] ?? 0.0;
            final remainingYears = stageData['remainingYears'] ?? 0;
            final percentage = results['totalMonthlySip'] != null && results['totalMonthlySip'] > 0 
                ? (monthlySip / results['totalMonthlySip'] * 100) : 0.0;
            
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: toolType.color.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: toolType.color.withValues(alpha: 0.1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(stage['icon'] as IconData, color: toolType.color, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          stage['name'] as String,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: toolType.color,
                          ),
                        ),
                      ),
                      Text(
                        '${percentage.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStageDetail(
                          'Monthly SIP',
                          _formatCurrency(monthlySip),
                          Icons.trending_up,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStageDetail(
                          'Future Cost',
                          _formatCurrency(futureCost),
                          Icons.account_balance_wallet,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStageDetail(
                          'Years to Goal',
                          '$remainingYears years',
                          Icons.schedule,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStageDetail(
                          'Annual SIP',
                          _formatCurrency(monthlySip * 12),
                          Icons.calendar_month,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildEducationAnalyticsCard(Map<String, dynamic> results, ToolTypeInfo toolType) {
    final totalMonthlySip = results['totalMonthlySip'] ?? 0.0;
    final totalFutureValue = results['totalFutureValue'] ?? 0.0;
    final totalCurrentCost = results['totalCurrentCost'] ?? 0.0;
    final inflationRate = 10.0; // Hard-coded as per calculator
    final returnRate = results['rateOfReturn'] ?? 12.0;
    
    // Calculate analytics
    final inflationMultiplier = totalFutureValue / totalCurrentCost;
    final yearsToEducation = results['averageYearsToEducation'] ?? 0.0;
    final totalInvestment = totalMonthlySip * yearsToEducation * 12;
    final investmentEfficiency = totalFutureValue / totalInvestment;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.insights, color: toolType.color, size: 20),
              const SizedBox(width: 8),
              Text(
                'Analytics & Insights',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: toolType.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildAnalyticsItem(
                  'Inflation Impact',
                  '${(inflationMultiplier - 1) * 100}%',
                  Icons.trending_up,
                  Colors.orange,
                  'Cost increases due to ${inflationRate}% education inflation',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildAnalyticsItem(
                  'Investment Efficiency',
                  '${(investmentEfficiency * 100).toStringAsFixed(1)}%',
                  Icons.speed,
                  Colors.green,
                  'Return on total investment',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildAnalyticsItem(
                  'Total Investment',
                  _formatCurrency(totalInvestment),
                  Icons.account_balance,
                  Colors.blue,
                  'Total amount to be invested',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildAnalyticsItem(
                  'Average Years',
                  '${yearsToEducation.toStringAsFixed(1)} years',
                  Icons.schedule,
                  Colors.purple,
                  'Average time to education goals',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: toolType.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb, color: toolType.color, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      'Key Insights',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: toolType.color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildInsightItem('â€¢ Start investing early to benefit from compound growth'),
                _buildInsightItem('â€¢ Education inflation at ${inflationRate}% significantly impacts costs'),
                _buildInsightItem('â€¢ Expected return of ${returnRate}% helps beat inflation'),
                _buildInsightItem('â€¢ Consider increasing SIP if returns are higher than expected'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEducationTimelineCard(Map<String, dynamic> results, ToolTypeInfo toolType) {
    final stages = [
      {'name': '8th-10th Standard', 'key': 'stage8th10th', 'age': results['age8th10th'] ?? 14},
      {'name': '11th-12th Standard', 'key': 'stage11th12th', 'age': results['age11th12th'] ?? 16},
      {'name': 'Graduation', 'key': 'stageGraduation', 'age': results['ageGraduation'] ?? 19},
      {'name': 'Post-Graduation', 'key': 'stagePostGrad', 'age': results['agePostGrad'] ?? 22},
    ];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timeline, color: toolType.color, size: 20),
              const SizedBox(width: 8),
              Text(
                'Education Timeline',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: toolType.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...stages.asMap().entries.map((entry) {
            final index = entry.key;
            final stage = entry.value;
            final stageData = results[stage['key']] as Map<String, dynamic>?;
            
            if (stageData == null) return const SizedBox.shrink();
            
            final remainingYears = stageData['remainingYears'] ?? 0;
            final futureCost = stageData['futureCost'] ?? 0.0;
            final monthlySip = stageData['monthlySip'] ?? 0.0;
            
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  // Timeline indicator
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: toolType.color,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Stage details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stage['name'] as String,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Age ${stage['age']} â€¢ ${remainingYears} years to go',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              'SIP: ${_formatCurrency(monthlySip)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: toolType.color,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              'Cost: ${_formatCurrency(futureCost)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildStageDetail(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticsItem(String label, String value, IconData icon, Color color, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          description,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[500],
          ),
        ),
      ],
    );
  }

  Widget _buildInsightItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey[700],
        ),
      ),
    );
  }

  String? _extractChildNameFromResults(Map<String, dynamic> results) {
    // Try to extract child name from various possible keys
    if (results.containsKey('childName')) {
      return results['childName'] as String?;
    }
    
    // Look in stage data
    for (final key in ['stage8th10th', 'stage11th12th', 'stageGraduation', 'stagePostGrad']) {
      final stageData = results[key] as Map<String, dynamic>?;
      if (stageData != null && stageData.containsKey('childName')) {
        return stageData['childName'] as String?;
      }
    }
    
    return null;
  }

  Widget _buildKeyResultItem(String key, dynamic value, ToolTypeInfo toolType) {
    final displayKey = _formatKeyName(key);
    final displayValue = _formatValue(key, value);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            displayKey,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
          Text(
            displayValue,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: toolType.color,
            ),
          ),
        ],
      ),
    );
  }

  String _getToolTypeDisplayName(String type) {
    switch (type.toLowerCase()) {
      case 'risk':
        return 'Retirement Calculator';
      case 'other':
        return 'Education Calculator';
      case 'surplus':
        return 'Surplus Calculator';
      default:
        return type.toUpperCase();
    }
  }

  Color _getToolTypeColor(ToolType type) {
    switch (type) {
      case ToolType.risk:
        return Colors.blue;
      case ToolType.other:
        return Colors.green;
      case ToolType.surplus:
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getToolTypeIcon(ToolType type) {
    switch (type) {
      case ToolType.risk:
        return Icons.work_off;
      case ToolType.other:
        return Icons.school;
      case ToolType.surplus:
        return Icons.account_balance_wallet;
      default:
        return Icons.analytics;
    }
  }

  ToolTypeInfo _getToolTypeInfo(ToolType type, {String? notes}) {
    print('DEBUG: Getting tool type info for type: $type, notes: ${notes?.substring(0, notes.length > 50 ? 50 : notes.length)}...');
    
    // Check if it's a calculator based on notes first - PRIORITIZE RETIREMENT PLANNING
    if (notes != null) {
      // RETIREMENT PLANNING - CHECK FIRST TO PREVENT MISIDENTIFICATION
      if (notes.contains('Retirement Calculator') || 
          notes.contains('Retirement Planning') || 
          notes.contains('ðŸ–ï¸ RETIREMENT PLANNING CALCULATOR') ||
          notes.contains('RETIREMENT PLANNING') ||
          notes.contains('retirement planning') ||
          notes.contains('RETIREMENT CALCULATOR') ||
          notes.contains('retirement calculator') ||
          notes.contains('Retirement') ||
          notes.contains('retirement')) {
        print('DEBUG: Detected Retirement Planning Calculator');
        return ToolTypeInfo('Retirement Planning Calculator', Icons.beach_access, Colors.orange);
      } else if (notes.contains('Child Education Calculator') || notes.contains('CHILD EDUCATION') || notes.contains('Child Education')) {
        // Try to extract child's name for personalized naming
        final childName = _extractChildName(notes);
        if (childName != null && childName.isNotEmpty) {
          print('DEBUG: Detected Child Education with name: $childName');
          return ToolTypeInfo("$childName's Education", Icons.school, Colors.green);
        }
        print('DEBUG: Detected Child Education without name');
        return ToolTypeInfo('Child Education Calculator', Icons.school, Colors.green);
      } else if (notes.contains('Cash Surplus Calculator') || notes.contains('Cash Surplus') || notes.contains('ðŸ’° CASH SURPLUS') || notes.contains('Surplus:') || notes.contains('Surplus: â‚¹')) {
        print('DEBUG: Detected Cash Surplus Tool from notes');
        return ToolTypeInfo('Cash Surplus Tool', Icons.calculate, Colors.purple);
      } else if (notes.contains('Risk Appetite Assessment') || notes.contains('Risk Appetite Assessment Result')) {
        print('DEBUG: Detected Risk Appetite Assessment');
        return ToolTypeInfo('Risk Appetite Assessment', Icons.psychology, Colors.red);
      } else if (notes.contains('Human Life Value')) {
        print('DEBUG: Detected Human Life Value Calculator');
        return ToolTypeInfo('Human Life Value Calculator', Icons.person, Colors.blue);
      }
    }
    
    switch (type) {
      case ToolType.risk:
        return ToolTypeInfo('Risk Appetite Assessment', Icons.assessment, Colors.purple);
      case ToolType.hlv:
        return ToolTypeInfo('Education', Icons.school, Colors.green);
      case ToolType.surplus:
        return ToolTypeInfo('Cash Surplus', Icons.trending_up, Colors.orange);
      case ToolType.cashSurplus:
        return ToolTypeInfo('Cash Surplus Calculator', Icons.calculate, Colors.orange);
      case ToolType.childEducation:
        // Try to extract child's name for personalized naming
        if (notes != null) {
          final childName = _extractChildName(notes);
          if (childName != null && childName.isNotEmpty) {
            return ToolTypeInfo("$childName's Education", Icons.school, Colors.green);
          }
        }
        return ToolTypeInfo('Child Education Calculator', Icons.school, Colors.green);
      case ToolType.other:
        print('DEBUG: ToolType.other detected, checking notes for cash surplus patterns...');
        // Check if it's a cash surplus tool based on notes content
        if (notes != null && (notes.contains('Cash Surplus') || notes.contains('ðŸ’° CASH SURPLUS') || notes.contains('Surplus:') || notes.contains('Surplus: â‚¹'))) {
          print('DEBUG: Cash surplus patterns found in notes, returning Cash Surplus Tool');
          return ToolTypeInfo('Cash Surplus Tool', Icons.calculate, Colors.purple);
        }
        print('DEBUG: No cash surplus patterns found, returning Financial Tool');
        return ToolTypeInfo('Financial Tool', Icons.calculate, Colors.purple);
      default:
        return ToolTypeInfo('Tool', Icons.analytics, Colors.grey);
    }
  }
  
  Widget _buildKeyResult(BuildContext context, Map<String, dynamic> results, ToolTypeInfo toolType) {
    String keyResult = '';
    String keyLabel = '';
    
    // Extract the most important result based on tool type
    if (results.containsKey('corpusNeeded')) {
      keyResult = _formatCurrency(results['corpusNeeded']);
      keyLabel = 'Corpus Needed';
    } else if (results.containsKey('monthlyRequired')) {
      keyResult = _formatCurrency(results['monthlyRequired']);
      keyLabel = 'Monthly Required';
    } else if (results.containsKey('monthlySurplus')) {
      keyResult = _formatCurrency(results['monthlySurplus']);
      keyLabel = 'Monthly Surplus';
    } else if (results.containsKey('totalCostOverDuration')) {
      keyResult = _formatCurrency(results['totalCostOverDuration']);
      keyLabel = 'Total Cost';
    }
    
    if (keyResult.isEmpty) return const SizedBox.shrink();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          keyLabel,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          keyResult,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: toolType.color,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
  
  String _formatCurrency(dynamic value) {
    if (value == null) return '\u20B9 0';
    final numValue = value is num ? value : double.tryParse(value.toString()) ?? 0;
    
    if (numValue >= 10000000) { // 1 Crore
      return '\u20B9 ${(numValue / 10000000).toStringAsFixed(1)}Cr';
    } else if (numValue >= 100000) { // 1 Lakh
      return '\u20B9 ${(numValue / 100000).toStringAsFixed(1)}L';
    } else if (numValue >= 1000) { // 1 Thousand
      // Use Indian comma system (no K suffix)
      return '\u20B9 ${IndianCurrencyUtils.formatNumberFull(numValue.toDouble())}';
    } else {
      return '\u20B9 ${numValue.toStringAsFixed(0)}';
    }
  }

  String? _extractChildName(String? notes) {
    if (notes == null || notes.isEmpty) return null;
    
    // Look for common patterns that might contain child's name
    final lines = notes.split('\n');
    
    for (final line in lines) {
      final trimmedLine = line.trim();
      
      // Look for patterns like "Child Name: Maya" or "Name: Shardul"
      if (trimmedLine.toLowerCase().contains('child name:') || 
          trimmedLine.toLowerCase().contains('name:')) {
        final parts = trimmedLine.split(':');
        if (parts.length > 1) {
          final name = parts[1].trim();
          if (name.isNotEmpty && name.length < 50) { // Reasonable name length
            return name;
          }
        }
      }
      
      // Look for patterns like "Maya's Education Plan" or "Shardul's Future"
      final nameMatch = RegExp(r"([A-Za-z]+)'s (Education|Future|Plan)", caseSensitive: false);
      final match = nameMatch.firstMatch(trimmedLine);
      if (match != null && match.groupCount > 0) {
        final name = match.group(1);
        if (name != null && name.isNotEmpty) {
          return name;
        }
      }
      
      // Look for standalone names (first word that looks like a name)
      if (trimmedLine.length > 2 && trimmedLine.length < 20 && 
          RegExp(r'^[A-Za-z]+$').hasMatch(trimmedLine)) {
        return trimmedLine;
      }
    }
    
    return null;
  }

  String? _extractToolName(String? notes, {Map<String, dynamic>? results}) {
    // First, try to extract from results if available (for child education with multiple children)
    if (results != null && results.containsKey('children')) {
      final children = results['children'] as List<dynamic>?;
      if (children != null && children.isNotEmpty) {
        print('DEBUG: Found ${children.length} children in results');
        
        // Extract all child names, preserving order and handling empty names
        final childNames = <String>[];
        final childIndices = <int>[]; // Track which indices have valid names
        for (int i = 0; i < children.length; i++) {
          final child = children[i];
          if (child is Map<String, dynamic>) {
            final name = child['childName'] as String?;
            if (name != null && name.trim().isNotEmpty) {
              childNames.add(name.trim());
              childIndices.add(i);
              print('DEBUG: Added child name at index $i: $name');
            } else {
              print('DEBUG: Skipped empty child name at index $i');
            }
          }
        }
        
        print('DEBUG: Total children in array: ${children.length}');
        print('DEBUG: Total valid child names: ${childNames.length}');
        print('DEBUG: Child names: $childNames');
        print('DEBUG: Child indices with names: $childIndices');
        
        // If we have multiple children but some names are missing, still try to show what we have
        if (childNames.isEmpty) {
          print('DEBUG: No valid child names found, falling back to notes');
        } else if (children.length == 1 || childNames.length == 1) {
          // Single child or only one name found
          final result = "${childNames.first}'s Education";
          print('DEBUG: Returning single child name: $result');
          return result;
        } else if (children.length == 2 || childNames.length == 2) {
          // Two children - show both names
          // If we have 2 children but only found 1 name, check if we can infer the other
          if (childNames.length == 1 && children.length == 2) {
            // Only one name found but we know there are 2 children
            // Use "Child 1" or "Child 2" as placeholder for the missing name
            final foundIndex = childIndices.first;
            if (foundIndex == 0) {
              // First child has name, second doesn't
              final result = "${childNames.first} and Child 2's Education";
              print('DEBUG: Returning two children (one name found, first child): $result');
              return result;
            } else {
              // Second child has name, first doesn't
              final result = "Child 1 and ${childNames.first}'s Education";
              print('DEBUG: Returning two children (one name found, second child): $result');
              return result;
            }
          } else {
            // Both names found
            final result = "${childNames[0]} and ${childNames[1]}'s Education";
            print('DEBUG: Returning two children names: $result');
            return result;
          }
        } else if (childNames.length > 2) {
          final allButLast = childNames.sublist(0, childNames.length - 1).join(', ');
          final result = '$allButLast, and ${childNames.last}\'s Education';
          print('DEBUG: Returning multiple children names: $result');
          return result;
        }
      }
    }
    
    if (notes == null || notes.isEmpty) return null;
    
    print('DEBUG: Extracting tool name from notes: ${notes.substring(0, notes.length > 100 ? 100 : notes.length)}...');
    
    // Check if it's one of our new detailed summaries - PRIORITIZE RETIREMENT PLANNING
    // RETIREMENT PLANNING - CHECK FIRST TO PREVENT MISIDENTIFICATION
    if (notes.contains('ðŸ–ï¸ RETIREMENT PLANNING CALCULATOR') || 
        notes.contains('RETIREMENT PLANNING') || 
        notes.contains('Retirement Planning') ||
        notes.contains('Retirement Calculator') ||
        notes.contains('retirement planning') ||
        notes.contains('RETIREMENT CALCULATOR') ||
        notes.contains('retirement calculator') ||
        notes.contains('Retirement') ||
        notes.contains('retirement')) {
      print('DEBUG: Detected Retirement Planning Calculator');
      return 'Retirement Planning Calculator';
    } else if (notes.contains('ðŸŽ“ CHILD EDUCATION PLANNING CALCULATOR') || 
               notes.contains('CHILD EDUCATION') || 
               notes.contains('Child Education') ||
               notes.contains('child education') ||
               notes.contains('ðŸŽ“')) {
      // Try to extract children's names from the notes
      // Look for pattern like "ðŸŽ“ Child1 and Child2's Education" or "ðŸŽ“ Child1's Education"
      final lines = notes.split('\n');
      for (final line in lines) {
        if (line.contains('ðŸŽ“')) {
          // Extract the text after ðŸŽ“ emoji - match until end of line or next section marker
          final match = RegExp(r'ðŸŽ“\s*(.+?)(?:\n|$)').firstMatch(line);
          if (match != null) {
            final nameText = match.group(1)?.trim();
            if (nameText != null && nameText.isNotEmpty) {
              // Remove any trailing newlines, emojis, or section markers
              var cleanName = nameText.split('\n').first.trim();
              // Remove any trailing emojis or markers
              cleanName = cleanName.replaceAll(RegExp(r'[ðŸ“ŠðŸ’¡ðŸ‘¶â”â”â”â€¢]+'), '').trim();
              if (cleanName.isNotEmpty && cleanName.length < 150) {
                print('DEBUG: Detected Child Education with names: $cleanName');
                return cleanName;
              }
            }
          }
          
          // Also try a more flexible pattern that matches "ðŸŽ“" followed by names and "Education"
          final flexibleMatch = RegExp(r'ðŸŽ“\s*([^ðŸ“ŠðŸ’¡ðŸ‘¶\n]+?Education)', caseSensitive: false).firstMatch(line);
          if (flexibleMatch != null) {
            final nameText = flexibleMatch.group(1)?.trim();
            if (nameText != null && nameText.isNotEmpty && nameText.length < 150) {
              print('DEBUG: Detected Child Education with names (flexible): $nameText');
              return nameText;
            }
          }
        }
      }
      
      // Fallback: Try to extract single child's name
      final childName = _extractChildName(notes);
      if (childName != null && childName.isNotEmpty) {
        print('DEBUG: Detected Child Education with name: $childName');
        return "$childName's Education";
      }
      print('DEBUG: Detected Child Education without name');
      return 'Child Education Planning Calculator';
    } else if (notes.contains('ðŸ’° CASH SURPLUS ANALYSIS') || 
               notes.contains('CASH SURPLUS') ||
               notes.contains('Cash Surplus') ||
               notes.contains('cash surplus') ||
               notes.contains('Cash Surplus') || notes.contains('ðŸ’° CASH SURPLUS') || notes.contains('Surplus:') || notes.contains('Surplus: â‚¹')) {
      print('DEBUG: Detected Cash Surplus Analysis');
      return 'Cash Surplus Analysis';
    } else if (notes.contains('Risk Appetite Assessment Result') ||
               notes.contains('Risk Appetite Assessment') ||
               notes.contains('risk appetite')) {
      print('DEBUG: Detected Risk Appetite Assessment');
      return 'Risk Appetite Assessment';
    } else if (notes.contains('Human Life Value') ||
               notes.contains('human life value')) {
      print('DEBUG: Detected Human Life Value Calculator');
      return 'Human Life Value Calculator';
    } else if (notes.contains('Financial Tool')) {
      print('DEBUG: Detected Financial Tool');
      return 'Financial Tool';
    }
    
    // For old tools or simple notes, use the first line or the whole notes
    final lines = notes.split('\n');
    if (lines.isNotEmpty && lines.first.trim().isNotEmpty) {
      return lines.first.trim();
    }
    
    return notes;
  }

  void _showToolDetails(BuildContext context, UsedTool tool) {
    final toolType = _getToolTypeInfo(tool.type);
    final results = tool.results ?? {};
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: toolType.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                toolType.icon,
                color: toolType.color,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _extractToolName(tool.notes, results: tool.results) ?? 'Tool Details',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
              // Date
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('MMMM dd, yyyy â€¢ h:mm a').format(tool.date),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // Results
              if (results.isNotEmpty) ...[
                Text(
                  'Calculation Results',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: toolType.color,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: toolType.color.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: toolType.color.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: _buildKeyResults(results, toolType),
                  ),
                ),
              ],
            ],
          ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => _deleteTool(context, tool),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Delete'),
          ),
          TextButton(
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: toolType.color,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteTool(BuildContext context, UsedTool tool) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Tool'),
        content: Text('Are you sure you want to delete this ${_getToolTypeInfo(tool.type, notes: tool.notes).name.toLowerCase()} calculation? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // Show global loading overlay to prevent blank page
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Material(
          color: Colors.black54,
          child: Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Deleting tool...'),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      try {
        // Check if widget is still mounted before using ref
        if (!mounted) return;
        
        // Delete the tool
        final supabaseService = ref.read(supabaseDataServiceProvider);
        await supabaseService.deleteUsedTool(tool.id);
        
        // Close dialogs safely
        await _closeDialogsSafely(context);
        
        // Check if widget is still mounted before using ref
        if (mounted) {
          // Refresh data immediately
          ref.invalidate(selectedClientProvider(widget.clientId));
          ref.invalidate(clientUsedToolsProvider(widget.clientId));
          ref.invalidate(clientsProvider);
        }
        
        // Force UI rebuild
        if (mounted) {
          setState(() {});
        }
        
        // Show success message
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${_getToolTypeInfo(tool.type, notes: tool.notes).name} calculation deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        // Close loading dialog safely
        await _closeDialogsSafely(context);
        
        // Show error message
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete calculation: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
  
  List<Widget> _buildResultsList(Map<String, dynamic> results, ToolTypeInfo toolType) {
    // Special handling for risk appetite results
    if (toolType.name.toLowerCase().contains('risk') || 
        results.containsKey('totalScore') || 
        results.containsKey('category')) {
      return _buildRiskAppetiteResults(results, toolType);
    }
    
    final importantKeys = [
      'corpusNeeded', 'monthlyRequired', 'yearlyRequired', 'lumpSumNow',
      'monthlySurplus', 'annualSurplus', 'totalCostOverDuration',
      'shortfall', 'fvExisting', 'monthlyExpenseAtRet', 'yearsToRetire'
    ];
    
    final widgets = <Widget>[];
    
    // Show important results first
    for (final key in importantKeys) {
      if (results.containsKey(key)) {
        widgets.add(_buildResultItem(key, results[key], toolType));
      }
    }
    
    // Show other results
    for (final entry in results.entries) {
      if (!importantKeys.contains(entry.key)) {
        widgets.add(_buildResultItem(entry.key, entry.value, toolType));
      }
    }
    
    return widgets;
  }
  
  Widget _buildResultItem(String key, dynamic value, ToolTypeInfo toolType) {
    final displayKey = _formatKeyName(key);
    final displayValue = _formatValue(key, value);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              displayKey,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              displayValue,
              style: TextStyle(
                fontSize: 13,
                color: toolType.color,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildRiskAppetiteResults(Map<String, dynamic> results, ToolTypeInfo toolType) {
    final widgets = <Widget>[];
    
    // Risk Category and Score
    if (results.containsKey('category') && results.containsKey('totalScore')) {
      final category = results['category'] as String;
      final totalScore = results['totalScore'] as int;
      
      widgets.add(
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _getRiskCategoryColor(category).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _getRiskCategoryColor(category).withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getRiskCategoryColor(category),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getRiskCategoryIcon(category),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Risk Profile: $category',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _getRiskCategoryColor(category),
                          ),
                        ),
                        Text(
                          'Score: $totalScore/50',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _getRiskCategoryDescription(category),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    // Assessment Date
    if (results.containsKey('assessmentDate')) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 8),
              Text(
                'Assessment Date: ${DateFormat('MMM dd, yyyy').format(DateTime.parse(results['assessmentDate']))}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    // Client Name
    if (results.containsKey('clientName')) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(Icons.person, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 8),
              Text(
                'Client: ${results['clientName']}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    // Score Justification
    widgets.add(
      Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.psychology, size: 20, color: Colors.blue[700]),
                const SizedBox(width: 8),
                Text(
                  'Assessment Justification',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _getRiskJustification(results),
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
    
    return widgets;
  }
  
  String _formatKeyName(String key) {
    return key
        .replaceAllMapped(RegExp(r'([A-Z])'), (match) => ' ${match.group(1)}')
        .replaceAll(RegExp(r'^ '), '')
        .split(' ')
        .map((word) => word.isNotEmpty ? word[0].toUpperCase() + word.substring(1).toLowerCase() : word)
        .join(' ');
  }
  
  String _formatValue(String key, dynamic value) {
    if (value == null) return 'N/A';
    
    // Format currency values
    if (key.toLowerCase().contains('corpus') || 
        key.toLowerCase().contains('required') || 
        key.toLowerCase().contains('surplus') || 
        key.toLowerCase().contains('cost') ||
        key.toLowerCase().contains('shortfall') ||
        key.toLowerCase().contains('existing') ||
        key.toLowerCase().contains('expense') ||
        key.toLowerCase().contains('insurance') ||
        key.toLowerCase().contains('investment') ||
        key.toLowerCase().contains('loan') ||
        key.toLowerCase().contains('emi') ||
        key.toLowerCase().contains('outflow') ||
        key.toLowerCase().contains('commitment') ||
        key.toLowerCase().contains('sip') ||
        key.toLowerCase().contains('value')) {
      return _formatCurrency(value);
    }
    
    // Format percentage values
    if (key.toLowerCase().contains('percent') || 
        key.toLowerCase().contains('return') ||
        key.toLowerCase().contains('ratio')) {
      return '${value.toStringAsFixed(1)}%';
    }
    
    // Format years
    if (key.toLowerCase().contains('year')) {
      return '${value.toStringAsFixed(0)} years';
    }
    
    // Format dates
    if (value is String && value.contains('T')) {
      try {
        final date = DateTime.parse(value);
        return DateFormat('MMM dd, yyyy').format(date);
      } catch (e) {
        return value.toString();
      }
    }
    
    return value.toString();
  }

  // Risk Appetite Helper Methods
  Color _getRiskCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'conservative':
        return Colors.green;
      case 'moderately conservative':
        return const Color(0xFF8BC34A);
      case 'moderate':
        return Colors.orange;
      case 'moderately aggressive':
        return const Color(0xFFFF9800);
      case 'aggressive':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getRiskCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'conservative':
        return 'ðŸ›¡ï¸';
      case 'moderately conservative':
        return 'âš–ï¸';
      case 'moderate':
        return 'ðŸ“Š';
      case 'moderately aggressive':
        return 'ðŸš€';
      case 'aggressive':
        return 'âš¡';
      default:
        return 'ðŸ“ˆ';
    }
  }

  String _getRiskCategoryDescription(String category) {
    switch (category.toLowerCase()) {
      case 'conservative':
        return 'You prefer low-risk investments with stable returns. Focus on capital preservation and steady income generation.';
      case 'moderately conservative':
        return 'You prefer a balanced approach with some growth potential while maintaining stability. Suitable for moderate risk tolerance.';
      case 'moderate':
        return 'You\'re comfortable with moderate risk for balanced growth and income generation. Good balance between risk and return.';
      case 'moderately aggressive':
        return 'You\'re willing to take higher risks for potentially higher returns over the long term. Growth-oriented approach.';
      case 'aggressive':
        return 'You\'re comfortable with high-risk, high-reward investments for maximum growth potential. Suitable for long-term wealth building.';
      default:
        return 'Risk profile assessment completed.';
    }
  }

  String _getRiskJustification(Map<String, dynamic> results) {
    final category = results['category'] as String? ?? 'Unknown';
    final totalScore = results['totalScore'] as int? ?? 0;
    
    String justification = 'Based on the comprehensive risk assessment questionnaire, ';
    
    switch (category.toLowerCase()) {
      case 'conservative':
        justification += 'the client scored $totalScore/50, indicating a conservative risk profile. This suggests they prioritize capital preservation over growth, prefer stable and predictable returns, and are comfortable with lower-risk investment options such as fixed deposits, government bonds, and conservative mutual funds.';
        break;
      case 'moderately conservative':
        justification += 'the client scored $totalScore/50, indicating a moderately conservative risk profile. This suggests they are willing to accept some risk for modest growth while maintaining a focus on capital preservation. They may be suitable for balanced mutual funds and some equity exposure.';
        break;
      case 'moderate':
        justification += 'the client scored $totalScore/50, indicating a moderate risk profile. This suggests they are comfortable with a balanced approach to investing, seeking both growth and income while accepting moderate levels of risk. They may be suitable for diversified portfolios with a mix of equity and debt instruments.';
        break;
      case 'moderately aggressive':
        justification += 'the client scored $totalScore/50, indicating a moderately aggressive risk profile. This suggests they are willing to take higher risks for potentially higher returns over the long term. They may be suitable for growth-oriented investments with higher equity allocation.';
        break;
      case 'aggressive':
        justification += 'the client scored $totalScore/50, indicating an aggressive risk profile. This suggests they are comfortable with high-risk, high-reward investments and are focused on long-term wealth building. They may be suitable for equity-heavy portfolios and growth-oriented investment strategies.';
        break;
      default:
        justification += 'the client\'s risk profile has been assessed based on their responses to the questionnaire.';
    }
    
    return justification;
  }

  void _showRiskProfileDetails(BuildContext context, String riskProfile) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _getRiskCategoryColor(riskProfile).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _getRiskCategoryIcon(riskProfile),
                style: const TextStyle(fontSize: 20),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Risk Profile: $riskProfile',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _getRiskCategoryColor(riskProfile).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _getRiskCategoryColor(riskProfile).withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profile Description',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _getRiskCategoryColor(riskProfile),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getRiskCategoryDescription(riskProfile),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 20, color: Colors.blue[700]),
                      const SizedBox(width: 8),
                      Text(
                        'Investment Recommendations',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getInvestmentRecommendations(riskProfile),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: _getRiskCategoryColor(riskProfile),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _getInvestmentRecommendations(String riskProfile) {
    switch (riskProfile.toLowerCase()) {
      case 'conservative':
        return 'Recommended investments: Fixed deposits, government bonds, conservative mutual funds, and debt funds. Focus on capital preservation with stable returns.';
      case 'moderately conservative':
        return 'Recommended investments: Balanced mutual funds, hybrid funds, and some exposure to large-cap equity funds. Maintain 60-70% debt allocation.';
      case 'moderate':
        return 'Recommended investments: Diversified portfolio with 50-60% equity and 40-50% debt. Include large-cap and mid-cap mutual funds, balanced funds.';
      case 'moderately aggressive':
        return 'Recommended investments: Growth-oriented portfolio with 70-80% equity allocation. Include mid-cap and small-cap funds, sectoral funds.';
      case 'aggressive':
        return 'Recommended investments: High equity allocation (80-90%) with focus on growth. Include small-cap funds, sectoral funds, and direct equity investments.';
      default:
        return 'Please consult with your financial advisor for personalized investment recommendations based on your risk profile.';
    }
  }

}

class _HoverableInfoCard extends StatefulWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;
  final VoidCallback? onTap;

  // Premium color palette
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color deepBlue = Color(0xFF1E3A8A);
  static const Color subtleGrey = Color(0xFF6B7280);

  const _HoverableInfoCard({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
    this.onTap,
  });

  @override
  State<_HoverableInfoCard> createState() => _HoverableInfoCardState();
}

class _HoverableInfoCardState extends State<_HoverableInfoCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: MouseRegion(
        cursor: widget.onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(24),
        margin: const EdgeInsets.symmetric(horizontal: 6),
        transform: Matrix4.identity(),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                    spreadRadius: 0,
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                    spreadRadius: 0,
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                    spreadRadius: 0,
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                    spreadRadius: 0,
                  ),
                ],
          border: Border.all(
            color: _isHovered
                ? _HoverableInfoCard.primaryGold.withOpacity(0.3)
                : _HoverableInfoCard.subtleGrey.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _isHovered 
                    ? _HoverableInfoCard.primaryGold.withOpacity(0.15)
                    : _HoverableInfoCard.primaryGold.withOpacity(0.1),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: _HoverableInfoCard.primaryGold.withOpacity(_isHovered ? 0.25 : 0.15),
                    blurRadius: _isHovered ? 12 : 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                widget.icon,
                color: _HoverableInfoCard.primaryGold,
                size: _isHovered ? 30 : 28,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.label,
              style: TextStyle(
                color: _HoverableInfoCard.subtleGrey,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              widget.value,
              style: TextStyle(
                fontSize: _isHovered ? 22 : 20,
                fontWeight: FontWeight.w700,
                color: widget.valueColor ?? _HoverableInfoCard.deepBlue,
                letterSpacing: 0.3,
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
}

class _ClientDetailShimmer extends StatelessWidget {
  const _ClientDetailShimmer();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: const [
          _ShimmerBox(width: double.infinity, height: 120),
          SizedBox(height: 16),
          _ShimmerBox(width: double.infinity, height: 220),
          SizedBox(height: 16),
          _ShimmerBox(width: double.infinity, height: 220),
        ],
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  const _ShimmerBox({required this.width, required this.height});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: width == double.infinity ? MediaQuery.of(context).size.width : width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey[200],
      ),
    );
  }
}
