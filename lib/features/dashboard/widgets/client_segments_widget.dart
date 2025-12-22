import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../data/providers.dart';
import '../../../data/models.dart';
import '../../prospecting/client_segmentation_service.dart';

/// Dashboard widget showing SIP/AUM segments as clickable tiles
class ClientSegmentsWidget extends ConsumerStatefulWidget {
  const ClientSegmentsWidget({super.key});

  @override
  ConsumerState<ClientSegmentsWidget> createState() => _ClientSegmentsWidgetState();
}

class _ClientSegmentsWidgetState extends ConsumerState<ClientSegmentsWidget> {
  bool _showSip = true;

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(clientsProvider);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2940),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.pie_chart, color: Colors.orange, size: 20),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Client Segments',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Tap a segment to view clients',
                        style: TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                // Toggle
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16213E),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      _buildToggleButton('SIP', _showSip, () => setState(() => _showSip = true)),
                      _buildToggleButton('AUM', !_showSip, () => setState(() => _showSip = false)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Segments
          clientsAsync.when(
            data: (clients) {
              final segments = _showSip
                  ? ClientSegmentationService.segmentBySip(clients)
                  : ClientSegmentationService.segmentByAum(clients);

              return Column(
                children: [
                  // Segment Grid
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 1.0,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: segments.length,
                      itemBuilder: (context, index) {
                        final segment = segments[index];
                        return _buildSegmentTile(context, segment);
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  // View All Button
                  InkWell(
                    onTap: () => context.push('/client-segments'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.visibility, size: 16, color: Colors.orange),
                          SizedBox(width: 8),
                          Text(
                            'View All Segments & Create Campaign',
                            style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward, size: 16, color: Colors.orange),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator(color: Colors.orange)),
            ),
            error: (e, st) => Padding(
              padding: const EdgeInsets.all(20),
              child: Text('Error: $e', style: const TextStyle(color: Colors.red)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton(String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? Colors.orange : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white54,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildSegmentTile(BuildContext context, ClientSegment segment) {
    return InkWell(
      onTap: segment.clientCount > 0
          ? () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => _QuickSegmentDetail(
                    segment: segment,
                    segmentType: _showSip ? 'SIP' : 'AUM',
                  ),
                ),
              )
          : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: segment.clientCount > 0
              ? segment.color.withOpacity(0.15)
              : const Color(0xFF16213E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: segment.clientCount > 0
                ? segment.color.withOpacity(0.4)
                : Colors.white.withOpacity(0.1),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              segment.icon,
              color: segment.clientCount > 0 ? segment.color : Colors.white24,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              '${segment.clientCount}',
              style: TextStyle(
                color: segment.clientCount > 0 ? segment.color : Colors.white38,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              segment.shortLabel,
              style: TextStyle(
                color: segment.clientCount > 0 ? Colors.white54 : Colors.white24,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


/// Quick popup to show segment clients
class _QuickSegmentDetail extends StatelessWidget {
  final ClientSegment segment;
  final String segmentType;

  const _QuickSegmentDetail({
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
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: segment.color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(segment.icon, color: segment.color, size: 18),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  segment.label,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                Text(
                  '${segment.clientCount} clients • ${segment.shortLabel}',
                  style: TextStyle(color: segment.color, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              context.push('/client-segments');
            },
            icon: const Icon(Icons.campaign, color: Colors.orange, size: 18),
            label: const Text('Campaign', style: TextStyle(color: Colors.orange, fontSize: 12)),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: segment.clients.length,
        itemBuilder: (context, index) {
          final client = segment.clients[index];
          final value = segmentType == 'SIP' ? client.sipAmount : client.aum;

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: const Color(0xFF1F2940),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              onTap: () {
                Navigator.pop(context);
                context.push('/clients/${client.id}');
              },
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: segment.color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: segment.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              title: Text(
                client.name,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                client.phone ?? client.email ?? '',
                style: const TextStyle(color: Colors.white38, fontSize: 12),
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    ClientSegmentationService.formatCurrency(value ?? 0),
                    style: TextStyle(
                      color: segment.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    segmentType,
                    style: const TextStyle(color: Colors.white38, fontSize: 10),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}


