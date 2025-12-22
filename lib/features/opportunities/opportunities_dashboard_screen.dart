import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/providers.dart';
import 'models/opportunity_type.dart';
import 'services/opportunity_service.dart';
import 'widgets/opportunity_card.dart';
import 'widgets/clients_table_dialog.dart';
import 'widgets/campaigns_section.dart';

class OpportunitiesDashboardScreen extends ConsumerStatefulWidget {
  const OpportunitiesDashboardScreen({super.key});

  @override
  ConsumerState<OpportunitiesDashboardScreen> createState() =>
      _OpportunitiesDashboardScreenState();
}

class _OpportunitiesDashboardScreenState
    extends ConsumerState<OpportunitiesDashboardScreen> {
  final OpportunityService _opportunityService = OpportunityService();
  Map<OpportunityType, List<OpportunityClient>> _opportunities = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOpportunities();
  }

  Future<void> _loadOpportunities() async {
    setState(() => _isLoading = true);
    
    // Get all clients
    final clientsAsync = ref.read(clientsProvider);
    
    clientsAsync.when(
      data: (clients) {
        setState(() {
          _opportunities = _opportunityService.getAllOpportunities(clients);
          _isLoading = false;
        });
      },
      loading: () {
        setState(() => _isLoading = true);
      },
      error: (error, stack) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading opportunities: $error'),
            backgroundColor: Colors.red,
          ),
        );
      },
    );
  }

  void _showClientsForOpportunity(OpportunityType type) {
    final clients = _opportunities[type] ?? [];
    
    showDialog(
      context: context,
      builder: (context) => ClientsTableDialog(
        opportunityType: type,
        clients: clients,
        onCallStatusChanged: (clientId, called) {
          setState(() {
            // Update call status
            final clientList = _opportunities[type];
            if (clientList != null) {
              final index = clientList.indexWhere((c) => c.id == clientId);
              if (index != -1) {
                clientList[index] = clientList[index].copyWith(callMade: called);
              }
            }
          });
        },
        onClientDeleted: (clientId) {
          setState(() {
            // Remove client from opportunity list
            final clientList = _opportunities[type];
            if (clientList != null) {
              clientList.removeWhere((c) => c.id == clientId);
            }
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'),
          tooltip: 'Back',
        ),
        title: const Text('Opportunities Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Opportunities',
            onPressed: _loadOpportunities,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildDashboardContent(),
    );
  }

  Widget _buildDashboardContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          _buildHeaderSection(),
          
          const SizedBox(height: 24),
          
          // Bifurcated Layout: Opportunities and Campaigns
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left side: Opportunities (existing)
              Expanded(
                flex: 2,
                child: _buildOpportunitiesSection(),
              ),
              
              const SizedBox(width: 12),
              
              // Right side: Campaigns (new)
              Expanded(
                flex: 1,
                child: _buildCampaignsSection(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection() {
    final totalOpportunities = _opportunities.values
        .fold<int>(0, (sum, list) => sum + list.length);
    
    final criticalCount = _opportunities.entries
        .where((e) => e.key.urgency == OpportunityUrgency.critical)
        .fold<int>(0, (sum, entry) => sum + entry.value.length);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF667eea), // Beautiful purple-blue
            Color(0xFF764ba2), // Deep purple
            Color(0xFFf093fb), // Pink accent
          ],
          stops: [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667eea).withOpacity(0.4),
            blurRadius: 30,
            offset: const Offset(0, 15),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: const Color(0xFF764ba2).withOpacity(0.2),
            blurRadius: 50,
            offset: const Offset(0, 25),
            spreadRadius: -10,
          ),
        ],
      ),
      child: Row(
        children: [
          // Enhanced Icon with Glassmorphism
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.trending_up_rounded,
              size: 40,
              color: Colors.white,
            ),
          ),
          
          const SizedBox(width: 24),
          
          // Enhanced Stats with Better Typography
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Opportunities',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$totalOpportunities',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -2,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        offset: Offset(0, 4),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFff6b6b), Color(0xFFee5a52)],
                        ),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFff6b6b).withOpacity(0.4),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.priority_high_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$criticalCount Critical',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.trending_up_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Growing',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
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
        ],
      ),
    );
  }

  Widget _buildOpportunitiesSection() {
    final sortedOpportunities = _opportunities.entries.toList()
      ..sort((a, b) {
        // Sort by urgency: critical first, then medium, then variable
        final urgencyOrder = {
          OpportunityUrgency.critical: 0,
          OpportunityUrgency.medium: 1,
          OpportunityUrgency.variable: 2,
        };
        return urgencyOrder[a.key.urgency]!
            .compareTo(urgencyOrder[b.key.urgency]!);
      });

    return LayoutBuilder(
      builder: (context, constraints) {
        // Determine grid columns based on width
        int crossAxisCount;
        if (constraints.maxWidth > 1200) {
          crossAxisCount = 3;
        } else if (constraints.maxWidth > 800) {
          crossAxisCount = 2;
        } else {
          crossAxisCount = 1;
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: 1.8,
          ),
          itemCount: sortedOpportunities.length,
          itemBuilder: (context, index) {
            final entry = sortedOpportunities[index];
            return OpportunityCard(
              type: entry.key,
              count: entry.value.length,
              onTap: () => _showClientsForOpportunity(entry.key),
            );
          },
        );
      },
    );
  }

  Widget _buildCampaignsSection() {
    return const CampaignsSection();
  }
}
