import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../services/amc_meeting_service.dart';

/// Detail screen for viewing a meeting's summary and insights
class MeetingDetailScreen extends StatefulWidget {
  final String meetingId;

  const MeetingDetailScreen({super.key, required this.meetingId});

  @override
  State<MeetingDetailScreen> createState() => _MeetingDetailScreenState();
}

class _MeetingDetailScreenState extends State<MeetingDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  AmcMeeting? _meeting;
  bool _isLoading = true;
  bool _isRegenerating = false;
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadMeeting();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadMeeting() async {
    setState(() => _isLoading = true);
    final meeting = await AmcMeetingService.getMeeting(widget.meetingId);
    setState(() {
      _meeting = meeting;
      _isLoading = false;
    });
  }

  Future<void> _regenerateSummary() async {
    if (_meeting == null || !_meeting!.hasTranscript) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No transcript available to summarize')),
      );
      return;
    }

    setState(() => _isRegenerating = true);
    final updated = await AmcMeetingService.regenerateSummary(widget.meetingId);
    if (updated != null) {
      setState(() => _meeting = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Summary regenerated!')),
      );
    }
    setState(() => _isRegenerating = false);
  }

  Future<void> _addNote() async {
    if (_noteController.text.trim().isEmpty) return;
    
    final note = await AmcMeetingService.addNote(
      meetingId: widget.meetingId,
      content: _noteController.text.trim(),
    );
    
    if (note != null) {
      _noteController.clear();
      _loadMeeting();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note added')),
      );
    }
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFF1A1A2E),
        appBar: AppBar(
          backgroundColor: const Color(0xFF16213E),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.go('/amc-meetings'),
          ),
        ),
        body: const Center(child: CircularProgressIndicator(color: Color(0xFF00D9A5))),
      );
    }

    if (_meeting == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF1A1A2E),
        appBar: AppBar(
          backgroundColor: const Color(0xFF16213E),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.go('/amc-meetings'),
          ),
        ),
        body: const Center(
          child: Text('Meeting not found', style: TextStyle(color: Colors.white54)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            backgroundColor: const Color(0xFF16213E),
            expandedHeight: 200,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => context.go('/amc-meetings'),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  _meeting!.isStarred ? Icons.star : Icons.star_border,
                  color: _meeting!.isStarred ? Colors.amber : Colors.white,
                ),
                onPressed: () async {
                  await AmcMeetingService.toggleStar(widget.meetingId);
                  _loadMeeting();
                },
              ),
              if (_meeting!.hasTranscript)
                IconButton(
                  icon: _isRegenerating
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.refresh, color: Colors.white),
                  tooltip: 'Regenerate Summary',
                  onPressed: _isRegenerating ? null : _regenerateSummary,
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(_meeting!.meetingTypeColorValue).withOpacity(0.3),
                      const Color(0xFF16213E),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 80, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Color(_meeting!.meetingTypeColorValue).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _meeting!.meetingTypeLabel,
                          style: TextStyle(
                            color: Color(_meeting!.meetingTypeColorValue),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _meeting!.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.business, color: Colors.white54, size: 14),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              _meeting!.displayAmcName,
                              style: const TextStyle(color: Colors.white54),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Icon(Icons.calendar_today, color: Colors.white54, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            DateFormat('MMM dd, yyyy').format(_meeting!.meetingDate),
                            style: const TextStyle(color: Colors.white54),
                          ),
                        ],
                      ),
                      if (_meeting!.fundManagerName != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.person, color: Colors.white54, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              '${_meeting!.fundManagerName}${_meeting!.fundManagerDesignation != null ? ' (${_meeting!.fundManagerDesignation})' : ''}',
                              style: const TextStyle(color: Colors.white54),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: const Color(0xFF00D9A5),
              labelColor: const Color(0xFF00D9A5),
              unselectedLabelColor: Colors.white54,
              isScrollable: true,
              tabs: const [
                Tab(text: 'Summary'),
                Tab(text: 'Key Points'),
                Tab(text: 'Insights'),
                Tab(text: 'Transcript'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildSummaryTab(),
            _buildKeyPointsTab(),
            _buildInsightsTab(),
            _buildTranscriptTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_meeting!.hasSummary) ...[
            _buildCard(
              title: 'AI Summary',
              icon: Icons.auto_awesome,
              iconColor: const Color(0xFF00D9A5),
              child: Text(
                _meeting!.summary!,
                style: const TextStyle(color: Colors.white70, height: 1.6, fontSize: 15),
              ),
              onCopy: () => _copyToClipboard(_meeting!.summary!, 'Summary'),
            ),
          ] else
            _buildEmptyState(
              icon: Icons.summarize,
              title: 'No Summary Available',
              subtitle: 'Add a recording or transcript to generate an AI summary',
            ),
          const SizedBox(height: 24),
          // Action Items
          if (_meeting!.actionItems.isNotEmpty) ...[
            _buildSectionTitle('Action Items'),
            const SizedBox(height: 12),
            ...(_meeting!.actionItems.map((item) => _buildActionItemCard(item))),
          ],
          const SizedBox(height: 24),
          // Notes
          _buildSectionTitle('Your Notes'),
          const SizedBox(height: 12),
          _buildNoteInput(),
          if (_meeting!.notes?.isNotEmpty ?? false) ...[
            const SizedBox(height: 12),
            ...(_meeting!.notes!.map((note) => _buildNoteCard(note))),
          ],
        ],
      ),
    );
  }

  Widget _buildKeyPointsTab() {
    if (_meeting!.keyPoints.isEmpty) {
      return _buildEmptyState(
        icon: Icons.lightbulb_outline,
        title: 'No Key Points',
        subtitle: 'Key points will appear here after transcription',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _meeting!.keyPoints.length,
      itemBuilder: (context, index) {
        final point = _meeting!.keyPoints[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1F2940),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFF00D9A5).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Color(0xFF00D9A5),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  point,
                  style: const TextStyle(color: Colors.white, height: 1.5),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInsightsTab() {
    if (_meeting!.fundInsights.isEmpty) {
      return _buildEmptyState(
        icon: Icons.analytics,
        title: 'No Fund Insights',
        subtitle: 'Fund-specific insights will appear here',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _meeting!.fundInsights.length,
      itemBuilder: (context, index) {
        final insight = _meeting!.fundInsights[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF1F2940),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Color(insight.outlookColorValue).withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Color(insight.outlookColorValue).withOpacity(0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.analytics, color: Color(insight.outlookColorValue), size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        insight.fundName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Color(insight.outlookColorValue),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        (insight.outlook ?? 'neutral').toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      insight.insight,
                      style: const TextStyle(color: Colors.white70, height: 1.5),
                    ),
                    if (insight.recommendation != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.lightbulb, color: Colors.amber, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                insight.recommendation!,
                                style: const TextStyle(color: Colors.amber, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTranscriptTab() {
    if (!_meeting!.hasTranscript) {
      return _buildEmptyState(
        icon: Icons.text_snippet,
        title: 'No Transcript',
        subtitle: 'Record or add a transcript to see it here',
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: _buildCard(
        title: 'Full Transcript',
        icon: Icons.text_snippet,
        iconColor: Colors.blue,
        child: SelectableText(
          _meeting!.rawTranscript!,
          style: const TextStyle(color: Colors.white70, height: 1.6, fontSize: 14),
        ),
        onCopy: () => _copyToClipboard(_meeting!.rawTranscript!, 'Transcript'),
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Widget child,
    VoidCallback? onCopy,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1F2940),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: iconColor, size: 20),
                const SizedBox(width: 8),
                Text(title, style: TextStyle(color: iconColor, fontWeight: FontWeight.w600)),
                const Spacer(),
                if (onCopy != null)
                  IconButton(
                    icon: const Icon(Icons.copy, color: Colors.white38, size: 18),
                    onPressed: onCopy,
                    tooltip: 'Copy',
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: Colors.white12),
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _buildActionItemCard(ActionItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2940),
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: Color(item.priorityColorValue), width: 3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.circle_outlined,
            color: Color(item.priorityColorValue),
            size: 18,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.action, style: const TextStyle(color: Colors.white)),
                if (item.due != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Due: ${item.due}',
                    style: const TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Color(item.priorityColorValue).withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              item.priority.toUpperCase(),
              style: TextStyle(color: Color(item.priorityColorValue), fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteInput() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _noteController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Add a note...',
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: const Color(0xFF1F2940),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: _addNote,
          icon: const Icon(Icons.send, color: Color(0xFF00D9A5)),
          style: IconButton.styleFrom(
            backgroundColor: const Color(0xFF00D9A5).withOpacity(0.2),
          ),
        ),
      ],
    );
  }

  Widget _buildNoteCard(MeetingNote note) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2940),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(note.content, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Text(
            DateFormat('MMM dd, yyyy • HH:mm').format(note.createdAt),
            style: const TextStyle(color: Colors.white38, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF00D9A5),
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildEmptyState({required IconData icon, required String title, required String subtitle}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 60, color: Colors.white.withOpacity(0.15)),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(color: Colors.white54, fontSize: 18)),
          const SizedBox(height: 8),
          Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 14)),
        ],
      ),
    );
  }
}











