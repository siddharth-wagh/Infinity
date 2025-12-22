import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../services/amc_meeting_service.dart';

/// Main screen for AMC Meeting Recorder
class AmcMeetingsScreen extends StatefulWidget {
  const AmcMeetingsScreen({super.key});

  @override
  State<AmcMeetingsScreen> createState() => _AmcMeetingsScreenState();
}

class _AmcMeetingsScreenState extends State<AmcMeetingsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<AmcMeeting> _meetings = [];
  List<Amc> _amcs = [];
  bool _isLoading = true;
  String? _selectedAmcId;
  String? _selectedMeetingType;
  String _searchQuery = '';
  bool _showStarredOnly = false;
  Map<String, dynamic>? _stats;

  final _meetingTypes = [
    {'id': 'general', 'label': 'General'},
    {'id': 'nfo', 'label': 'NFO Launch'},
    {'id': 'review', 'label': 'Fund Review'},
    {'id': 'training', 'label': 'Training'},
    {'id': 'webinar', 'label': 'Webinar'},
    {'id': 'one_on_one', 'label': '1-on-1'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    final results = await Future.wait([
      AmcMeetingService.getAmcList(),
      AmcMeetingService.getMeetings(
        amcId: _selectedAmcId,
        meetingType: _selectedMeetingType,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        starredOnly: _showStarredOnly,
      ),
      AmcMeetingService.getStats(),
    ]);
    
    if (mounted) {
      setState(() {
        _amcs = results[0] as List<Amc>;
        _meetings = results[1] as List<AmcMeeting>;
        _stats = results[2] as Map<String, dynamic>?;
        _isLoading = false;
      });
    }
  }

  void _onSearch(String query) {
    setState(() => _searchQuery = query);
    _loadData();
  }

  void _toggleStar(AmcMeeting meeting) async {
    final newStatus = await AmcMeetingService.toggleStar(meeting.id);
    _loadData();
  }

  void _deleteMeeting(AmcMeeting meeting) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[850],
        title: const Text('Delete Meeting', style: TextStyle(color: Colors.white)),
        content: Text(
          'Are you sure you want to delete "${meeting.title}"?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    
    if (confirm == true) {
      await AmcMeetingService.deleteMeeting(meeting.id);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Meeting deleted')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildMeetingsList(),
                _buildStatsView(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateMeetingDialog(),
        backgroundColor: const Color(0xFF00D9A5),
        icon: const Icon(Icons.add, color: Colors.black),
        label: const Text('New Meeting', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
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
              color: const Color(0xFF00D9A5).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.mic, color: Color(0xFF00D9A5), size: 24),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AMC Meeting Recorder',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              Text(
                'Record, transcribe & summarize',
                style: TextStyle(fontSize: 12, color: Colors.white54),
              ),
            ],
          ),
        ],
      ),
      bottom: TabBar(
        controller: _tabController,
        indicatorColor: const Color(0xFF00D9A5),
        labelColor: const Color(0xFF00D9A5),
        unselectedLabelColor: Colors.white54,
        tabs: const [
          Tab(text: 'Meetings', icon: Icon(Icons.list_alt, size: 20)),
          Tab(text: 'Stats', icon: Icon(Icons.bar_chart, size: 20)),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF16213E),
      child: Column(
        children: [
          // Search
          TextField(
            onChanged: _onSearch,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search meetings...',
              hintStyle: const TextStyle(color: Colors.white38),
              prefixIcon: const Icon(Icons.search, color: Colors.white38),
              filled: true,
              fillColor: Colors.white.withOpacity(0.1),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
          const SizedBox(height: 12),
          // Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // AMC Filter
                _buildFilterChip(
                  icon: Icons.business,
                  label: _selectedAmcId == null ? 'All AMCs' : _amcs.firstWhere((a) => a.id == _selectedAmcId, orElse: () => Amc(id: '', name: 'All AMCs')).shortName ?? 'AMC',
                  isActive: _selectedAmcId != null,
                  onTap: () => _showAmcPicker(),
                ),
                const SizedBox(width: 8),
                // Type Filter
                _buildFilterChip(
                  icon: Icons.category,
                  label: _selectedMeetingType == null ? 'All Types' : _meetingTypes.firstWhere((t) => t['id'] == _selectedMeetingType, orElse: () => {'label': 'Type'})['label']!,
                  isActive: _selectedMeetingType != null,
                  onTap: () => _showTypePicker(),
                ),
                const SizedBox(width: 8),
                // Starred Filter
                _buildFilterChip(
                  icon: _showStarredOnly ? Icons.star : Icons.star_border,
                  label: 'Starred',
                  isActive: _showStarredOnly,
                  onTap: () {
                    setState(() => _showStarredOnly = !_showStarredOnly);
                    _loadData();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF00D9A5).withOpacity(0.2) : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? const Color(0xFF00D9A5) : Colors.white24,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isActive ? const Color(0xFF00D9A5) : Colors.white54),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isActive ? const Color(0xFF00D9A5) : Colors.white54,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeetingsList() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF00D9A5)),
      );
    }

    if (_meetings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.meeting_room_outlined, size: 80, color: Colors.white.withOpacity(0.2)),
            const SizedBox(height: 16),
            const Text(
              'No meetings yet',
              style: TextStyle(color: Colors.white54, fontSize: 18),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap + to record your first AMC meeting',
              style: TextStyle(color: Colors.white38, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: const Color(0xFF00D9A5),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _meetings.length,
        itemBuilder: (context, index) => _buildMeetingCard(_meetings[index]),
      ),
    );
  }

  Widget _buildMeetingCard(AmcMeeting meeting) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(0xFF1F2940),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _openMeetingDetail(meeting),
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
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Color(meeting.meetingTypeColorValue).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      meeting.meetingTypeLabel,
                      style: TextStyle(color: Color(meeting.meetingTypeColorValue), fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Spacer(),
                  if (meeting.hasSummary)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check, color: Colors.green, size: 14),
                    ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(
                      meeting.isStarred ? Icons.star : Icons.star_border,
                      color: meeting.isStarred ? Colors.amber : Colors.white38,
                      size: 22,
                    ),
                    onPressed: () => _toggleStar(meeting),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white38, size: 20),
                    color: const Color(0xFF2D3A52),
                    onSelected: (value) {
                      if (value == 'delete') _deleteMeeting(meeting);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red, size: 18),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Title
              Text(
                meeting.title,
                style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              // AMC & Fund Manager
              Row(
                children: [
                  const Icon(Icons.business, color: Colors.white38, size: 14),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      meeting.displayAmcName,
                      style: const TextStyle(color: Colors.white54, fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (meeting.fundManagerName != null) ...[
                    const SizedBox(width: 12),
                    const Icon(Icons.person, color: Colors.white38, size: 14),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        meeting.fundManagerName!,
                        style: const TextStyle(color: Colors.white54, fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              // Date & Key Points Count
              Row(
                children: [
                  const Icon(Icons.calendar_today, color: Colors.white38, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    DateFormat('MMM dd, yyyy').format(meeting.meetingDate),
                    style: const TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                  const Spacer(),
                  if (meeting.keyPoints.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00D9A5).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.lightbulb_outline, color: Color(0xFF00D9A5), size: 12),
                          const SizedBox(width: 4),
                          Text(
                            '${meeting.keyPoints.length} key points',
                            style: const TextStyle(color: Color(0xFF00D9A5), fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              // Summary Preview
              if (meeting.hasSummary) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    meeting.summary!,
                    style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsView() {
    if (_isLoading || _stats == null) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF00D9A5)));
    }

    final total = _stats!['total_meetings'] ?? 0;
    final byType = Map<String, int>.from(_stats!['by_type'] ?? {});
    final byAmc = Map<String, int>.from(_stats!['by_amc'] ?? {});

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Total Meetings
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [const Color(0xFF00D9A5).withOpacity(0.3), const Color(0xFF00D9A5).withOpacity(0.1)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Icon(Icons.mic, size: 40, color: Color(0xFF00D9A5)),
                const SizedBox(height: 12),
                Text(
                  '$total',
                  style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold),
                ),
                const Text(
                  'Total Meetings Recorded',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // By Type
          const Text('By Meeting Type', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...byType.entries.map((e) => _buildStatBar(
            label: _meetingTypes.firstWhere((t) => t['id'] == e.key, orElse: () => {'label': e.key})['label']!,
            value: e.value,
            maxValue: total,
            color: Color(_getTypeColor(e.key)),
          )),
          const SizedBox(height: 24),
          // Top AMCs
          const Text('Top AMCs', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...byAmc.entries.take(5).map((e) => _buildStatBar(
            label: e.key,
            value: e.value,
            maxValue: total,
            color: const Color(0xFF00D9A5),
          )),
        ],
      ),
    );
  }

  int _getTypeColor(String type) {
    switch (type) {
      case 'nfo': return 0xFF4CAF50;
      case 'review': return 0xFF2196F3;
      case 'training': return 0xFF9C27B0;
      case 'webinar': return 0xFFFF9800;
      case 'one_on_one': return 0xFFE91E63;
      default: return 0xFF607D8B;
    }
  }

  Widget _buildStatBar({required String label, required int value, required int maxValue, required Color color}) {
    final percentage = maxValue > 0 ? value / maxValue : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
              Text('$value', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              widthFactor: percentage,
              alignment: Alignment.centerLeft,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAmcPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F2940),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.clear, color: Colors.white54),
            title: const Text('All AMCs', style: TextStyle(color: Colors.white)),
            selected: _selectedAmcId == null,
            selectedTileColor: const Color(0xFF00D9A5).withOpacity(0.1),
            onTap: () {
              setState(() => _selectedAmcId = null);
              Navigator.pop(context);
              _loadData();
            },
          ),
          ..._amcs.map((amc) => ListTile(
            leading: const Icon(Icons.business, color: Colors.white54),
            title: Text(amc.name, style: const TextStyle(color: Colors.white)),
            subtitle: amc.shortName != null ? Text(amc.shortName!, style: const TextStyle(color: Colors.white38)) : null,
            selected: _selectedAmcId == amc.id,
            selectedTileColor: const Color(0xFF00D9A5).withOpacity(0.1),
            onTap: () {
              setState(() => _selectedAmcId = amc.id);
              Navigator.pop(context);
              _loadData();
            },
          )),
        ],
      ),
    );
  }

  void _showTypePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F2940),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.clear, color: Colors.white54),
            title: const Text('All Types', style: TextStyle(color: Colors.white)),
            selected: _selectedMeetingType == null,
            onTap: () {
              setState(() => _selectedMeetingType = null);
              Navigator.pop(context);
              _loadData();
            },
          ),
          ..._meetingTypes.map((type) => ListTile(
            leading: const Icon(Icons.category, color: Colors.white54),
            title: Text(type['label']!, style: const TextStyle(color: Colors.white)),
            selected: _selectedMeetingType == type['id'],
            onTap: () {
              setState(() => _selectedMeetingType = type['id']);
              Navigator.pop(context);
              _loadData();
            },
          )),
        ],
      ),
    );
  }

  void _showCreateMeetingDialog() {
    context.go('/amc-meetings/new');
  }

  void _openMeetingDetail(AmcMeeting meeting) {
    context.go('/amc-meetings/${meeting.id}');
  }
}











