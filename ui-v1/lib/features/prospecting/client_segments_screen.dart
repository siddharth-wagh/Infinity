import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../data/providers.dart';
import '../../data/models.dart';
import 'client_segmentation_service.dart';

/// Main screen showing SIP and AUM segments
class ClientSegmentsScreen extends ConsumerStatefulWidget {
  const ClientSegmentsScreen({super.key});

  @override
  ConsumerState<ClientSegmentsScreen> createState() => _ClientSegmentsScreenState();
}

class _ClientSegmentsScreenState extends ConsumerState<ClientSegmentsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<ClientSegment> _sipSegments = [];
  List<ClientSegment> _aumSegments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _processClients(List<Client> clients) {
    setState(() {
      _sipSegments = ClientSegmentationService.segmentBySip(clients);
      _aumSegments = ClientSegmentationService.segmentByAum(clients);
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(clientsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go('/dashboard'),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.pie_chart, color: Colors.orange, size: 24),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Client Segments',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                Text(
                  'Prospecting by SIP & AUM',
                  style: TextStyle(fontSize: 12, color: Colors.white54),
                ),
              ],
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.orange,
          labelColor: Colors.orange,
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(icon: Icon(Icons.payments, size: 20), text: 'By SIP'),
            Tab(icon: Icon(Icons.account_balance_wallet, size: 20), text: 'By AUM'),
          ],
        ),
      ),
      body: clientsAsync.when(
        data: (clients) {
          if (_isLoading) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _processClients(clients);
            });
          }
          
          if (_isLoading) {
            return const Center(child: CircularProgressIndicator(color: Colors.orange));
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildSegmentsList(_sipSegments, 'SIP'),
              _buildSegmentsList(_aumSegments, 'AUM'),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: Colors.orange)),
        error: (e, st) => Center(
          child: Text('Error loading clients: $e', style: const TextStyle(color: Colors.red)),
        ),
      ),
    );
  }

  Widget _buildSegmentsList(List<ClientSegment> segments, String type) {
    final totalClients = segments.fold<int>(0, (sum, s) => sum + s.clientCount);
    
    return Column(
      children: [
        // Summary Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange.withOpacity(0.2), const Color(0xFF1A1A2E)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSummaryItem('Total Clients', totalClients.toString(), Icons.people),
              _buildSummaryItem('Segments', segments.length.toString(), Icons.category),
              _buildSummaryItem('Type', type, Icons.label),
            ],
          ),
        ),
        
        // Segments List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: segments.length,
            itemBuilder: (context, index) {
              final segment = segments[index];
              return _buildSegmentCard(segment, type, totalClients);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.orange, size: 24),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ],
    );
  }

  Widget _buildSegmentCard(ClientSegment segment, String type, int totalClients) {
    final percentage = totalClients > 0 ? (segment.clientCount / totalClients * 100) : 0.0;
    final stats = ClientSegmentationService.getSegmentStats(segment);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(0xFF1F2940),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: segment.color.withOpacity(0.3)),
      ),
      child: InkWell(
        onTap: segment.clientCount > 0
            ? () => _openSegmentDetail(segment, type)
            : null,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: segment.color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(segment.icon, color: segment.color, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          segment.label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          segment.shortLabel,
                          style: TextStyle(color: segment.color, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${segment.clientCount}',
                        style: TextStyle(
                          color: segment.color,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'clients',
                        style: const TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Description
              Text(
                segment.description,
                style: const TextStyle(color: Colors.white54, fontSize: 13),
              ),
              const SizedBox(height: 12),
              
              // Progress Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: percentage / 100,
                  backgroundColor: Colors.white.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(segment.color),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${percentage.toStringAsFixed(1)}% of total clients',
                style: const TextStyle(color: Colors.white38, fontSize: 11),
              ),
              
              // Stats Row
              if (segment.clientCount > 0) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildStatChip(
                      'Avg ${type == 'SIP' ? 'SIP' : 'AUM'}',
                      ClientSegmentationService.formatCurrency(
                        type == 'SIP' ? stats['avgSip'] : stats['avgAum'],
                      ),
                      segment.color,
                    ),
                    const SizedBox(width: 8),
                    _buildStatChip(
                      'Total ${type == 'SIP' ? 'SIP' : 'AUM'}',
                      ClientSegmentationService.formatCurrency(
                        type == 'SIP' ? stats['totalSip'] : stats['totalAum'],
                      ),
                      Colors.white54,
                    ),
                    const Spacer(),
                    // View & Campaign buttons
                    if (segment.clientCount > 0) ...[
                      IconButton(
                        icon: const Icon(Icons.campaign, color: Colors.orange, size: 22),
                        onPressed: () => _createCampaign(segment),
                        tooltip: 'Create Campaign',
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.all(8),
                      ),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward, color: Colors.white54, size: 22),
                        onPressed: () => _openSegmentDetail(segment, type),
                        tooltip: 'View Clients',
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.all(8),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
          Text(
            value,
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _openSegmentDetail(ClientSegment segment, String type) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SegmentDetailScreen(segment: segment, segmentType: type),
      ),
    );
  }

  void _createCampaign(ClientSegment segment) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F2940),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => CampaignCreationSheet(segment: segment),
    );
  }
}


// ============================================================================
// SEGMENT DETAIL SCREEN - Shows all clients in a segment
// ============================================================================

class SegmentDetailScreen extends StatelessWidget {
  final ClientSegment segment;
  final String segmentType;

  const SegmentDetailScreen({
    super.key,
    required this.segment,
    required this.segmentType,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              segment.label,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
            Text(
              '${segment.clientCount} clients • ${segment.shortLabel}',
              style: TextStyle(color: segment.color, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _showCampaignSheet(context),
            icon: const Icon(Icons.campaign, color: Colors.orange),
            label: const Text('Campaign', style: TextStyle(color: Colors.orange)),
          ),
        ],
      ),
      body: Column(
        children: [
          // Segment Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: segment.color.withOpacity(0.1),
              border: Border(bottom: BorderSide(color: segment.color.withOpacity(0.3))),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: segment.color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(segment.icon, color: segment.color, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        segment.description,
                        style: const TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildInfoChip('Range', segment.shortLabel, segment.color),
                          const SizedBox(width: 8),
                          _buildInfoChip('Type', segmentType, Colors.white54),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Client List
          Expanded(
            child: segment.clients.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline, size: 60, color: Colors.white.withOpacity(0.2)),
                        const SizedBox(height: 16),
                        const Text(
                          'No clients in this segment',
                          style: TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: segment.clients.length,
                    itemBuilder: (context, index) {
                      final client = segment.clients[index];
                      return _buildClientCard(context, client, index + 1);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: segment.clients.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => _showCampaignSheet(context),
              backgroundColor: Colors.orange,
              icon: const Icon(Icons.campaign, color: Colors.white),
              label: Text(
                'Campaign (${segment.clientCount})',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            )
          : null,
    );
  }

  Widget _buildInfoChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(color: color, fontSize: 12),
      ),
    );
  }

  Widget _buildClientCard(BuildContext context, Client client, int rank) {
    final value = segmentType == 'SIP' ? client.sipAmount : client.aum;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: const Color(0xFF1F2940),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => context.push('/clients/${client.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Rank
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: segment.color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$rank',
                    style: TextStyle(
                      color: segment.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              
              // Client Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      client.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        if (client.phone != null) ...[
                          Icon(Icons.phone, size: 12, color: Colors.white38),
                          const SizedBox(width: 4),
                          Text(
                            client.phone!,
                            style: const TextStyle(color: Colors.white38, fontSize: 12),
                          ),
                          const SizedBox(width: 12),
                        ],
                        if (client.area != null) ...[
                          Icon(Icons.location_on, size: 12, color: Colors.white38),
                          const SizedBox(width: 4),
                          Text(
                            client.area!,
                            style: const TextStyle(color: Colors.white38, fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              
              // Value
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    ClientSegmentationService.formatCurrency(value ?? 0),
                    style: TextStyle(
                      color: segment.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    segmentType,
                    style: const TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                ],
              ),
              
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: Colors.white38),
            ],
          ),
        ),
      ),
    );
  }

  void _showCampaignSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F2940),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => CampaignCreationSheet(segment: segment),
    );
  }
}


// ============================================================================
// CAMPAIGN CREATION SHEET
// ============================================================================

class CampaignCreationSheet extends StatefulWidget {
  final ClientSegment segment;

  const CampaignCreationSheet({super.key, required this.segment});

  @override
  State<CampaignCreationSheet> createState() => _CampaignCreationSheetState();
}

class _CampaignCreationSheetState extends State<CampaignCreationSheet> {
  String _selectedChannel = 'whatsapp';
  String _selectedTemplate = 'custom';
  final _messageController = TextEditingController();
  bool _isCreating = false;

  final _templates = [
    {
      'id': 'sip_increase',
      'name': 'SIP Top-up',
      'message': 'Dear {name}, considering the current market opportunity, I recommend increasing your SIP by 10-20%. Small increments create big wealth! Let\'s discuss.',
    },
    {
      'id': 'review',
      'name': 'Portfolio Review',
      'message': 'Hi {name}! It\'s been a while since we reviewed your portfolio. I\'d love to schedule a quick call to ensure your investments align with your goals. When works for you?',
    },
    {
      'id': 'nfo',
      'name': 'NFO Opportunity',
      'message': 'Hi {name}, an exciting new fund is launching that aligns with your investment profile. Would you like to know more about this opportunity?',
    },
    {
      'id': 'tax_saving',
      'name': 'Tax Saving',
      'message': 'Dear {name}, the financial year end is approaching! Have you maximized your 80C benefits? Let me help you with ELSS investments that save tax + build wealth.',
    },
    {
      'id': 'custom',
      'name': 'Custom Message',
      'message': '',
    },
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _updateMessageForTemplate(String templateId) {
    final template = _templates.firstWhere((t) => t['id'] == templateId);
    _messageController.text = template['message'] ?? '';
  }

  Future<void> _createCampaign() async {
    if (_messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a message')),
      );
      return;
    }

    setState(() => _isCreating = true);

    // Simulate campaign creation
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Campaign created for ${widget.segment.clientCount} clients!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.campaign, color: Colors.orange),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Create Campaign',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${widget.segment.clientCount} clients in ${widget.segment.label}',
                      style: TextStyle(color: widget.segment.color, fontSize: 13),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white54),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Channel Selection
          const Text('Channel', style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildChannelChip('whatsapp', 'WhatsApp', Icons.chat, Colors.green),
              const SizedBox(width: 8),
              _buildChannelChip('sms', 'SMS', Icons.sms, Colors.blue),
              const SizedBox(width: 8),
              _buildChannelChip('email', 'Email', Icons.email, Colors.orange),
            ],
          ),
          const SizedBox(height: 16),

          // Template Selection
          const Text('Template', style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _templates.map((t) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _buildTemplateChip(t['id']!, t['name']!),
              )).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Message Input
          TextField(
            controller: _messageController,
            maxLines: 4,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Type your message... Use {name} for personalization',
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: const Color(0xFF16213E),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Create Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isCreating ? null : _createCampaign,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isCreating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(
                      'Send to ${widget.segment.clientCount} Clients',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildChannelChip(String id, String label, IconData icon, Color color) {
    final isSelected = _selectedChannel == id;
    return GestureDetector(
      onTap: () => setState(() => _selectedChannel = id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : const Color(0xFF16213E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? color : Colors.white24),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: isSelected ? color : Colors.white54),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(color: isSelected ? color : Colors.white54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplateChip(String id, String label) {
    final isSelected = _selectedTemplate == id;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedTemplate = id);
        _updateMessageForTemplate(id);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.orange.withOpacity(0.2) : const Color(0xFF16213E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? Colors.orange : Colors.white24),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.orange : Colors.white54,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}


