import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/pdf_service.dart';
import 'goals_screen.dart';
import 'touchpoints_screen.dart';
import 'tools_screen.dart';

class ClientDetailScreen extends ConsumerStatefulWidget {
  final String clientId;

  const ClientDetailScreen({
    super.key,
    required this.clientId,
  });

  @override
  ConsumerState<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends ConsumerState<ClientDetailScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final clientAsync = ref.watch(selectedClientProvider(widget.clientId));
    
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'),
          tooltip: 'Back to Dashboard',
        ),
        title: Text(clientAsync?.name ?? 'Client Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              context.go('/clients/${widget.clientId}/edit');
            },
            tooltip: 'Edit Client',
          ),
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () => _exportClientReport(),
            tooltip: 'Export PDF',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'delete':
                  _showDeleteClientDialog(context);
                  break;
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete Client', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: clientAsync == null
          ? const Center(child: CircularProgressIndicator())
          : DefaultTabController(
              length: 4,
              child: Column(
                children: [
                  // Tab bar (pinned under app bar)
                  Container(
                    color: Theme.of(context).colorScheme.surface,
              child: TabBar(
                      labelColor: Theme.of(context).colorScheme.primary,
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: Theme.of(context).colorScheme.primary,
                      tabs: const [
                        Tab(text: 'Overview'),
                    Tab(text: 'Goals'),
                        Tab(text: 'Touchpoints'),
                        Tab(text: 'Tools'),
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
                        _buildOverviewTab(clientAsync),
                        GoalsScreen(clientId: widget.clientId, embedded: true),
                        TouchpointsScreen(clientId: widget.clientId),
                        ToolsScreen(clientId: widget.clientId),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Color _getRiskColor(String riskProfile) {
    switch (riskProfile.toLowerCase()) {
      case 'conservative':
        return Colors.green;
      case 'moderate':
        return Colors.orange;
      case 'aggressive':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildClientSummaryCard(Client client) {
    // Format AUM value
    final aumDisplay = client.aum != null
        ? client.aum! >= 10000000
            ? '₹${(client.aum! / 10000000).toStringAsFixed(2)} Cr'
            : client.aum! >= 100000
                ? '₹${(client.aum! / 100000).toStringAsFixed(2)} L'
                : '₹${client.aum!.toStringAsFixed(2)}'
        : 'N/A';
    
    // Get risk profile color
    Color riskColor;
    switch (client.riskProfile.toLowerCase()) {
      case 'conservative':
        riskColor = Colors.green;
        break;
      case 'moderate':
        riskColor = Colors.orange;
        break;
      case 'aggressive':
        riskColor = Colors.red;
        break;
      default:
        riskColor = Colors.grey;
    }
    
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Client name and avatar
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    client.name.isNotEmpty ? client.name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        client.name,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        client.email ?? 'No email',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            
            // Client details in grid
            Row(
              children: [
                _buildInfoItem(
                  context,
                  'Age',
                  client.age.toString(),
                  Icons.cake,
                ),
                _buildInfoItem(
                  context,
                  'Risk Profile',
                  client.riskProfile,
                  Icons.trending_up,
                  valueColor: riskColor,
                ),
                _buildInfoItem(
                  context,
                  'AUM',
                  aumDisplay,
                  Icons.account_balance_wallet,
                  valueColor: Colors.green,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildInfoItem(
                  context,
                  'SIP',
                  client.sipAmount != null
                      ? '₹${NumberFormat('#,##,###').format(client.sipAmount)}'
                      : 'N/A',
                  Icons.repeat,
                ),
                _buildInfoItem(
                  context,
                  'Phone',
                  client.phone ?? 'N/A',
                  Icons.phone,
                ),
                _buildInfoItem(
                  context,
                  'Newsletter',
                  client.newsletterOptIn == true ? 'Subscribed' : 'Not Subscribed',
                  Icons.mail,
                  valueColor: client.newsletterOptIn == true ? Colors.green : Colors.grey,
                ),
              ],
            ),
          ],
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
      child: Column(
        children: [
          Icon(
            icon,
            color: Colors.grey[600],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: valueColor,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(Client client) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                                  _buildSectionHeader(context, 'Goals'),
                                  const SizedBox(height: 8),
                                  GoalsScreen(clientId: widget.clientId, embedded: true),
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
                                _buildSectionHeader(context, 'Goals'),
                                const SizedBox(height: 8),
                                GoalsScreen(clientId: widget.clientId, embedded: true),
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
    );
  }

  Widget _buildOverviewLeftColumn(Client client) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'Personal Information'),
        Card(
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Date of Birth', client.dateOfBirth != null
                    ? DateFormat('dd/MM/yyyy').format(client.dateOfBirth!)
                    : 'N/A'),
                const Divider(),
                _buildInfoRow('Age', '${client.age}'),
                const Divider(),
                _buildInfoRow('Area', client.area ?? 'N/A'),
                const Divider(),
                _buildInfoRow('Source', client.source ?? 'N/A'),
                const Divider(),
                _buildInfoRow('Sourced by', client.sourcedBy ?? 'N/A'),
                const Divider(),
                _buildInfoRow('Phone', client.phone ?? 'N/A'),
                const Divider(),
                _buildInfoRow('Email', client.email ?? 'N/A'),
                const Divider(),
                _buildInfoRow('Address', client.address ?? 'N/A'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildSectionHeader(context, 'Financial Information'),
        Card(
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Risk Profile', client.riskProfile),
                const Divider(),
                _buildInfoRow('AUM', client.aum != null
                    ? '₹${NumberFormat('#,##,###').format(client.aum)}'
                    : 'N/A'),
                const Divider(),
                _buildInfoRow('SIP Amount', client.sipAmount != null
                    ? '₹${NumberFormat('#,##,###').format(client.sipAmount)}/month'
                    : 'N/A'),
                const Divider(),
                _buildInfoRow('HLV', client.hlv != null
                    ? '₹${NumberFormat('#,##,###').format(client.hlv)}'
                    : 'N/A'),
                const Divider(),
                _buildInfoRow('Mediclaim Need', client.mediclaimNeed != null
                    ? '₹${NumberFormat('#,##,###').format(client.mediclaimNeed)}'
                    : 'N/A'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildSectionHeader(context, 'ID Documents'),
        Card(
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Aadhaar', client.aadhaarNumber ?? 'N/A'),
                const Divider(),
                _buildInfoRow('PAN', client.panNumber ?? 'N/A'),
                const Divider(),
                _buildInfoRow('Demat', client.dematAccountNumber ?? 'N/A'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildSectionHeader(context, 'Pending Tasks'),
        client.tasks.isEmpty
            ? const Card(
                elevation: 1,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: Text('No pending tasks')),
                ),
              )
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



  Widget? _buildFloatingActionButton() {
    switch (_currentIndex) {
      case 0: // Overview
        return FloatingActionButton(
          heroTag: 'overviewFab_${widget.clientId}',
          onPressed: () {
            context.go('/clients/${widget.clientId}/edit');
          },
          child: const Icon(Icons.edit),
          tooltip: 'Edit Client',
        );
      case 1: // Goals
        return null; // GoalsScreen has its own FAB
      case 2: // Timeline
        return null; // No FAB for timeline
      case 3: // Touchpoints
        return null; // TouchpointsScreen has its own FAB
      case 4: // Tools
        return null; // ToolsScreen has its own FAB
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

      // Get client data
      final clientAsync = ref.read(selectedClientProvider(widget.clientId));
      if (clientAsync == null) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Client not found')),
        );
        return;
      }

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


}