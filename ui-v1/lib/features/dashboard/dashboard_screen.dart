import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/photo_picker_service.dart';
import '../../services/auth_service.dart';
import '../../services/goal_reminder_service.dart';
import '../../services/recycle_bin_service.dart';
import '../../l10n/app_localizations.dart';
import '../../config.dart';
import '../../widgets/dashboard/sidebar.dart';
import '../../shared/date_utils.dart' as CustomDateUtils;
import '../../features/gamification/widgets/top_mission_banner.dart';
import '../../shared/universal_original_wrapper.dart';
import '../../widgets/infinity_navigation_header.dart';
import '../../widgets/incomplete_profiles_banner.dart';
import '../../widgets/aum_sip_card.dart';
import '../../widgets/centralization_status_card.dart';
import '../../widgets/market_news_widget.dart';
import '../../shared/indian_currency_utils.dart';



class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> with TickerProviderStateMixin {
  bool _isRefreshing = false;
  late AnimationController _chartAnimationController;
  late Animation<double> _chartAnimation;
  late ScrollController _scrollController;
  bool _isDiaryHovered = false;
  bool _isSidebarCollapsed = false;
  bool _isDiaryVideoPlaying = false;
  bool _isNavigating = false;
  VideoPlayerController? _diaryVideoController;
  AudioPlayer? _audioPlayer;
  
  // State management for 80-20 ratio analysis type (now handled by StatefulBuilder)
  
  // Premium color palette
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color deepBlue = Color(0xFF1E3A8A);
  static const Color softWhite = Color(0xFFFAFAFA);
  static const Color subtleGrey = Color(0xFF6B7280);
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color dashboardPurple = Color(0xFF8B5CF6);
  
  // Sorting state

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _chartAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _chartAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _chartAnimationController, curve: Curves.easeOutCubic),
    );
    _chartAnimationController.forward();

    // Refresh task data when dashboard loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshTaskData();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh task data when dashboard becomes visible (e.g., when navigating back from other screens)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshTaskData();
    });
  }

  void _refreshTaskData() {
    if (mounted) {
      print('DEBUG: Refreshing task data for dashboard');
      // Refresh all task-related providers to ensure accurate data for the selected date
      ref.invalidate(tasksBySelectedDateProvider);
      ref.invalidate(dailyScheduleProvider);
      ref.invalidate(touchpointsBySelectedDateProvider);
      ref.invalidate(ebuBySelectedDateProvider);
      ref.invalidate(ncaBySelectedDateProvider);
      
      // CRITICAL: Refresh clients to ensure they're loaded
      print('DEBUG: Invalidating clientsProvider to refresh client list');
      ref.invalidate(clientsProvider);
      ref.refresh(clientsProvider);
      
      // Also refresh recycle bin data to ensure it's up to date
      ref.invalidate(recycleBinRefreshProvider);
      
      // Explicitly load daily schedule data from database (same as Broker's Diary)
      final selectedDate = ref.read(selectedDateProvider);
      ref.read(dailyScheduleProvider.notifier).loadScheduleForDate(selectedDate);
      
      print('DEBUG: Task data refresh completed for dashboard');
    }
  }

  Widget _buildNonTodayBanner() {
    return Consumer(
      builder: (context, ref, _) {
        final selectedDate = ref.watch(selectedDateProvider);
        final isToday = CustomDateUtils.DateUtils.isSameLocalDay(selectedDate, DateTime.now());
        
        if (isToday) {
          return const SizedBox.shrink();
        }
        
        return Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B), // warningOrange
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF59E0B).withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Viewing ${DateFormat('EEEE, MMMM d, yyyy').format(selectedDate)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    final now = DateTime.now();
                    final today = DateTime(now.year, now.month, now.day);
                    ref.read(selectedDateProvider.notifier).state = today;
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  ),
                  child: const Text(
                    'Today',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _chartAnimationController.dispose();
    _diaryVideoController?.dispose();
    _audioPlayer?.dispose();
    super.dispose();
  }

  void _playFlipSound() async {
    try {
      print('🎵 Attempting to play flip sound...');
      
      // Try approach 1: Direct play with correct path (no "assets/" prefix)
      await _audioPlayer!.setVolume(1.0);
      await _audioPlayer!.play(AssetSource('assets/audio/Flip.mp3'));
      print('🎵 Audio played successfully');
      
    } catch (e) {
      print('🎵 Approach 1 failed: $e');
      
      try {
        // Try approach 2: Different method
        await _audioPlayer!.setVolume(1.0);
        _audioPlayer!.play(AssetSource('audio/Flip.mp3'));
        print('🎵 Audio played with approach 2');
        
      } catch (e2) {
        print('🎵 Approach 2 failed: $e2');
        
        try {
          // Try approach 3: Reset and try again
          await _audioPlayer!.stop();
          await _audioPlayer!.setVolume(1.0);
          await _audioPlayer!.play(AssetSource('assets/audio/Flip.mp3'));
          print('🎵 Audio played with approach 3');
          
        } catch (e3) {
          print('🎵 All approaches failed: $e3');
        }
      }
    }
  }

  void _showVideoTransitionAndNavigate() async {
    try {
      // Initialize video controller
      _diaryVideoController = VideoPlayerController.asset('assets/video/Animation_Diary.mp4');
      await _diaryVideoController!.initialize();
      
      if (mounted) {
        setState(() {
          _isDiaryVideoPlaying = true;
        });
        
        // Start playing the video
        _diaryVideoController!.play();
        
        // Initialize and play audio (non-blocking)
        _audioPlayer = AudioPlayer();
        
        // Try multiple approaches to play audio
        _playFlipSound();
        
        // Set a timer to navigate after 3 seconds regardless of video duration
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            // Set navigation flag to prevent static image flash
            setState(() {
              _isNavigating = true;
            });
            // Stop audio and navigate to broker diary
            _audioPlayer?.stop();
            context.go('/broker-diary');
          }
        });
      }
    } catch (e) {
      print('Error initializing diary video: $e');
      // If video fails to load, navigate directly
      context.go('/broker-diary');
    }
  }

  void _showSortedClientsModal(List<Client> clients, String sortBy, String sortTitle) {
    // For name sorting, use ascending order (A to Z), for others use descending (highest first)
    final isDescending = sortBy != 'clients';
    final sortedClients = _getSortedClients(clients, sortBy, isDescending);
    
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 30,
                offset: const Offset(0, 15),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.people,
                        color: Colors.blue[600],
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Clients Sorted by $sortTitle',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${sortedClients.length} clients found',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.close, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Client list
              Expanded(
                child: sortedClients.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_outline,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No clients found',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Add some clients to see them here',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: sortedClients.length,
                        itemBuilder: (context, index) {
                          final client = sortedClients[index];
                          return _buildClientListItem(client, sortBy);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTop20ClientsModal(List<Client> clients, {String initialAnalysisType = 'AUM'}) {
    showDialog(
      context: context,
      builder: (context) {
        // Initialize state variables outside StatefulBuilder to persist across rebuilds
        String selectedAnalysisType = initialAnalysisType;
        String selectedSegment = 'Top20'; // 'Top20' or 'Rest80'

        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              // Header
              Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        color: Color(0xFF1E3A8A),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                          const Icon(
                        Icons.trending_up,
                        color: Colors.white,
                        size: 24,
                      ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                            '80-20 Ratio Analysis',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),
              
              // Content
              Expanded(
                child: Padding(
                        padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                            // Analysis Type Selection
                            Row(
                          children: [
                            Expanded(
                                  child: _buildAnalysisTypeButton(
                                    'AUM Analysis',
                                    selectedAnalysisType == 'AUM',
                                    () {
                                      setState(() {
                                        selectedAnalysisType = 'AUM';
                                      });
                                    }
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildAnalysisTypeButton(
                                    'SIP Analysis',
                                    selectedAnalysisType == 'SIP',
                                    () {
                                      setState(() {
                                        selectedAnalysisType = 'SIP';
                                      });
                                    }
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // Segment Selection (Top 20% vs Rest 80%)
                            Row(
                                children: [
                                Expanded(
                                  child: _buildSegmentButton(
                                    'Top 20%',
                                    selectedSegment == 'Top20',
                                    () {
                                      setState(() {
                                        selectedSegment = 'Top20';
                                      });
                                    }
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildSegmentButton(
                                    'Rest 80%',
                                    selectedSegment == 'Rest80',
                                    () {
                                      setState(() {
                                        selectedSegment = 'Rest80';
                                      });
                                    }
                                    ),
                                  ),
                                ],
                              ),

                            const SizedBox(height: 20),

                            // Analysis Content
                            Expanded(
                              child: _buildAnalysisContent(clients, selectedAnalysisType, selectedSegment),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAnalysisTypeButton(String title, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFD4AF37) : Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[700],
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildSegmentButton(String title, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? primaryGold : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? primaryGold : Colors.grey[300]!,
                              width: 1,
          ),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : Colors.grey[700],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnalysisContent(List<Client> clients, String analysisType, String segment) {
    // Calculate total value
    final totalValue = analysisType == 'AUM' 
        ? _computeTotalAum(clients)
        : _computeTotalSip(clients);
    
    // Sort clients by value (descending)
    final sortedClients = List.from(clients);
    sortedClients.sort((a, b) {
      final valueA = analysisType == 'AUM' ? (a.aum ?? 0) : (a.sipAmount ?? 0);
      final valueB = analysisType == 'AUM' ? (b.aum ?? 0) : (b.sipAmount ?? 0);
      return valueB.compareTo(valueA);
    });
    
    // Calculate how many clients make up top 20%
    final top20PercentCount = (clients.length * 0.2).ceil();
    final top20Clients = sortedClients.take(top20PercentCount).toList();
    final rest80Clients = sortedClients.skip(top20PercentCount).toList();
    
    // Calculate value from top 20% clients
    final top20Value = top20Clients.fold<double>(0, (sum, client) {
      return sum + (analysisType == 'AUM' ? (client.aum ?? 0) : (client.sipAmount ?? 0));
    });
    
    // Calculate value from rest 80% clients
    final rest80Value = rest80Clients.fold<double>(0, (sum, client) {
      return sum + (analysisType == 'AUM' ? (client.aum ?? 0) : (client.sipAmount ?? 0));
    });
    
    final top20ValuePercentage = totalValue > 0 ? (top20Value / totalValue * 100) : 0;
    final rest80ValuePercentage = totalValue > 0 ? (rest80Value / totalValue * 100) : 0;
    
    // Get the clients to display based on selected segment
    final clientsToShow = segment == 'Top20' ? top20Clients : rest80Clients;
    final segmentValue = segment == 'Top20' ? top20Value : rest80Value;
    final segmentValuePercentage = segment == 'Top20' ? top20ValuePercentage : rest80ValuePercentage;
    
    return Column(
      children: [
        // Subtitle
                                  Text(
          '${segment == 'Top20' ? 'Top' : 'Rest'} ${segment == 'Top20' ? top20PercentCount : rest80Clients.length} clients (${segmentValuePercentage.toStringAsFixed(1)}% of ${analysisType})',
                                    style: TextStyle(
            fontSize: 14,
                                      color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Summary Cards
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                '₹${(segmentValue / 10000000).toStringAsFixed(1)}Cr',
                '${analysisType} from ${segment == 'Top20' ? 'Top 20%' : 'Rest 80%'}',
                segment == 'Top20' ? const Color(0xFF1E3A8A) : const Color(0xFFF59E0B),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildSummaryCard(
                '${segmentValuePercentage.toStringAsFixed(1)}%',
                'of Total ${analysisType}',
                segment == 'Top20' ? const Color(0xFF10B981) : const Color(0xFFEF4444),
              ),
            ),
          ],
                      ),
                      
                      const SizedBox(height: 24),
                      
        // Client List Header
        Text(
          '${segment == 'Top20' ? 'Top 20%' : 'Rest 80%'} Clients (${clientsToShow.length})',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
            color: segment == 'Top20' ? const Color(0xFF1E3A8A) : const Color(0xFFF59E0B),
                        ),
                      ),
        
                      const SizedBox(height: 16),
                      
        // Client List
                      Expanded(
          child: clientsToShow.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 48,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No clients in this segment',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: clientsToShow.length,
                          itemBuilder: (context, index) {
                    final client = clientsToShow[index];
                    final clientValue = analysisType == 'AUM' ? (client.aum ?? 0) : (client.sipAmount ?? 0);
                    final clientValuePercentage = totalValue > 0 ? (clientValue / totalValue * 100) : 0;
                    
                    // Calculate the actual rank in the overall list
                    final actualRank = segment == 'Top20' ? index + 1 : index + top20PercentCount + 1;
                    
                    return _buildRatioClientListItem(
                      actualRank,
                      client,
                      _formatCurrency(clientValue),
                      clientValuePercentage,
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            spreadRadius: -5,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: -0.5,
              fontFamily: 'SF Pro Display',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF1C1C1E),
              fontWeight: FontWeight.w500,
              fontFamily: 'SF Pro Display',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRatioClientListItem(int rank, Client client, String value, double percentage) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 25,
                                    spreadRadius: -5,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
          // Rank Circle
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
              color: rank <= 3 ? const Color(0xFFD4AF37) : Colors.grey[300],
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Center(
                                      child: Text(
                '$rank',
                                        style: TextStyle(
                  color: rank <= 3 ? Colors.white : Colors.grey[700],
                                          fontWeight: FontWeight.bold,
                  fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                  
                                  const SizedBox(width: 8),
                                  
                                  // Client Info
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          client.name,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                    color: Color(0xFF1E3A8A),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                  client.panNumber?.isNotEmpty == true ? client.panNumber! : 'No PAN',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  
          // Value and Percentage
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                value,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                  color: Color(0xFF10B981),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                '${percentage.toStringAsFixed(1)}%',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
      ),
    );
  }

  String _formatCurrency(double value) {
    if (value >= 10000000) {
      return '₹${(value / 10000000).toStringAsFixed(1)}Cr';
    } else if (value >= 100000) {
      return '₹${(value / 100000).toStringAsFixed(1)}L';
    } else if (value >= 1000) {
      // Use Indian comma system (no K suffix)
      return IndianCurrencyUtils.formatCurrencyFull(value);
    } else {
      return '₹${value.toStringAsFixed(0)}';
    }
  }

  List<Client> _getSortedClients(List<Client> clients, String sortBy, bool isDescending) {
    List<Client> sortedClients = List.from(clients);
    
    switch (sortBy) {
      case 'aum':
        sortedClients.sort((a, b) {
          final aumA = a.aum ?? 0;
          final aumB = b.aum ?? 0;
          return isDescending ? aumB.compareTo(aumA) : aumA.compareTo(aumB);
        });
        break;
      case 'sip':
        sortedClients.sort((a, b) {
          final sipA = a.sipAmount ?? 0;
          final sipB = b.sipAmount ?? 0;
          return isDescending ? sipB.compareTo(sipA) : sipA.compareTo(sipB);
        });
        break;
      case 'clients':
        // Sort by name alphabetically (A to Z)
        sortedClients.sort((a, b) {
          final nameA = a.name.toLowerCase();
          final nameB = b.name.toLowerCase();
          return nameA.compareTo(nameB); // Always A to Z for name sorting
        });
        break;
    }
    
    return sortedClients;
  }


  void _changeProfilePicture() async {
    // Redirect to MFD Profile Setup for profile picture changes
    context.go('/mfd-profile-setup');
  }

  void _refreshDashboard() async {
    setState(() {
      _isRefreshing = true;
    });
    
    // Refresh clients data
    ref.refresh(clientsProvider);
    
    // Simulate refresh delay
    await Future.delayed(const Duration(milliseconds: 800));
    
    setState(() {
      _isRefreshing = false;
    });
    
    // Restart chart animation
    _chartAnimationController.reset();
    _chartAnimationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    // Listen for selected date changes and refresh task data
    ref.listen<DateTime>(selectedDateProvider, (previous, next) {
      if (previous != null && !CustomDateUtils.DateUtils.isSameLocalDay(previous, next)) {
        print('DEBUG: Selected date changed from ${previous.toIso8601String().split('T')[0]} to ${next.toIso8601String().split('T')[0]}');
        _refreshTaskData();
      }
    });
    
    final clientsAsync = ref.watch(clientsProvider);
    final currentRoute = GoRouterState.of(context).uri.path;

    return Scaffold(
      backgroundColor: softWhite,
      body: Row(
        children: [
          // Modern Sidebar
          ModernSidebar(
            currentRoute: currentRoute,
            isCollapsed: _isSidebarCollapsed,
            onToggleCollapse: () {
              setState(() {
                _isSidebarCollapsed = !_isSidebarCollapsed;
              });
            },
          ),
          
          // Main Content Area
          Expanded(
            child: UniversalOriginalWrapper.dashboard(
              scrollController: _scrollController,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFE8EAED), Color(0xFFD6DBE5)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Stack(
                  children: [
                    clientsAsync.when(
                      data: (clients) => Consumer(
                        builder: (context, ref, _) {
                          final tasksAsync = ref.watch(tasksBySelectedDateProvider);
                          final dailySchedule = ref.watch(dailyScheduleProvider);
                          return tasksAsync.when(
                            data: (tasks) => _buildMainContent(context, clients, tasks, dailySchedule),
                            loading: () => _buildMainContent(context, clients, [], dailySchedule),
                            error: (error, stack) => _buildMainContent(context, clients, [], dailySchedule),
                          );
                        },
                      ),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (error, stack) => Center(
                        child: Text('Error: $error'),
                      ),
                    ),
                    // Non-today date banner
                    _buildNonTodayBanner(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Consumer(
      builder: (context, ref, child) {
        final profileImage = ref.watch(profileImageProvider);
        if (profileImage != null) {
          return ClipOval(
            child: Image.network(
              profileImage,
              width: 40,
              height: 40,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 40,
                );
              },
            ),
          );
        }
        return const Icon(
          Icons.person,
          color: Colors.white,
          size: 40,
        );
      },
    );
  }

  void _showProfileOptions() {
    final userDisplayName = ref.read(userDisplayNameProvider);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.person, color: Color(0xFFFF6B35)),
            const SizedBox(width: 8),
            Text(userDisplayName ?? 'Profile'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!AppConfig.bypassAuth) ...[
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Profile Info'),
                subtitle: Text(userDisplayName ?? 'No name set'),
                onTap: () {
                  Navigator.pop(context);
                  context.go('/broker/profile');
                },
              ),
              const Divider(),
            ],
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _takePhoto();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImageFromGallery();
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Profile'),
              onTap: () {
                Navigator.pop(context);
                context.go('/broker/profile');
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('MFD Profile Setup'),
              subtitle: const Text('Complete your MFD profile'),
              onTap: () {
                Navigator.pop(context);
                context.go('/mfd-profile-setup');
              },
            ),
            if (!AppConfig.bypassAuth) ...[
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text('Sign Out', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _showSignOutConfirmation();
                },
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showSignOutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _handleSignOut();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSignOut() async {
    try {
      // Check if user is admin before signing out
      bool isAdmin = false;
      try {
        final adminState = await ref.read(adminAuthStateProvider.future);
        isAdmin = adminState != null;
        print('LOGOUT: User is admin: $isAdmin');
      } catch (e) {
        print('LOGOUT: Error checking admin status: $e');
        isAdmin = false;
      }
      
      final authService = ref.read(authServiceProvider);
      await authService.signOut();
      
      if (mounted) {
        // Redirect to appropriate login page based on user type
        if (isAdmin) {
          print('LOGOUT: Redirecting to admin login');
          context.go('/mfd-admin-login');
        } else {
          print('LOGOUT: Redirecting to MFD login');
          context.go('/login');
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Signed out successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error signing out: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _takePhoto() async {
    final image = await PhotoPickerService.pickImageFromCamera();
    if (image != null) {
      // Handle the selected image
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo taken successfully!')),
      );
    }
  }

  void _pickImageFromGallery() async {
    final image = await PhotoPickerService.pickImageFromGallery();
    if (image != null) {
      // Handle the selected image
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image selected from gallery!')),
      );
    }
  }


  Widget _buildMainContent(BuildContext context, List<Client> clients, List<Task> databaseTasks, DailySchedule? dailySchedule) {
    // Debug: Log client count
    print('DASHBOARD DEBUG: Received ${clients.length} clients');
    if (clients.isEmpty) {
      print('DASHBOARD DEBUG: Clients list is EMPTY!');
      print('DASHBOARD DEBUG: Invalidating clientsProvider to refresh...');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.invalidate(clientsProvider);
        ref.refresh(clientsProvider);
      });
    }
    
    final totalClients = clients.length;
    final totalAum = _computeTotalAum(clients);
    final totalSip = _computeTotalSip(clients);
    final aumGrowth = _computeAumGrowth(clients);
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Incomplete Profiles Banner
          const IncompleteProfilesBanner(),
          const SizedBox(height: 16),
          // Infinity Navigation Header
          const InfinityNavigationHeader(),
          
          // Modern Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: dashboardPurple.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.dashboard,
                        color: dashboardPurple,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.dashboard,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: deepBlue,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Consumer(
                          builder: (context, ref, _) {
                            final currentUser = ref.watch(currentUserProvider);
                            if (currentUser == null) return const SizedBox.shrink();
                            
                            final assignedAdminAsync = ref.watch(assignedAdminProvider(currentUser.id));
                            return assignedAdminAsync.when(
                              data: (admin) {
                                if (admin == null) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: subtleGrey.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: subtleGrey.withOpacity(0.3), width: 1),
                                    ),
                                    child: const Text(
                                      'Managed by admin: None',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: subtleGrey,
                                      ),
                                    ),
                                  );
                                }
                                
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: successGreen.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: successGreen.withOpacity(0.3), width: 1),
                                  ),
                                  child: Text(
                                    'Managed by admin: ${admin.name}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: successGreen,
                                    ),
                                  ),
                                );
                              },
                              loading: () => const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              error: (error, _) {
                                print('ASSIGNED_ADMIN_PROVIDER: Error $error');
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: subtleGrey.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: subtleGrey.withOpacity(0.3), width: 1),
                                  ),
                                  child: const Text(
                                    'Managed by admin: None',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: subtleGrey,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: _refreshDashboard,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: _isRefreshing ? subtleGrey.withOpacity(0.1) : primaryGold.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _isRefreshing ? subtleGrey.withOpacity(0.3) : primaryGold.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: _isRefreshing
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(primaryGold),
                            ),
                          )
                        : Icon(
                            Icons.refresh,
                            color: primaryGold,
                            size: 24,
                          ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Compact Square Boxes Row
          Row(
              children: [
              // Today's Mission Box
              Expanded(
                child: _buildCompactMissionBox(),
              ),
              
              const SizedBox(width: 8),
              
              // Achievements Box
              Expanded(
                child: _buildCompactAchievementsBox(),
              ),
              
              const SizedBox(width: 8),
              
              // 80-20 Ratio Box
                        Expanded(
                child: _buildCompactRatioBox(clients),
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // Top Row: 3 Key Metrics Cards + Combined AUM & SIP Card
          Row(
            children: [
              // 1. Combined AUM & SIP Card
              Expanded(
                flex: 1,
                child: AumSipCard(
                  totalAum: totalAum,
                  totalSip: totalSip,
                  aumChangePct: aumGrowth,
                  sipChangePct: null, // TODO: Calculate SIP change from API
                  onAumClick: () => _showSortedClientsModal(clients, 'aum', 'AUM'),
                  onSipClick: () => _showSortedClientsModal(clients, 'sip', 'SIP'),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // 2. No. of Clients Card
              Expanded(
                child: GestureDetector(
                  onTap: () => _showSortedClientsModal(clients, 'clients', 'Name'),
                  child: Container(
                    height: 200,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                      border: Border.all(
                        color: primaryGold.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: primaryGold.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.people,
                            color: primaryGold,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '$totalClients',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: deepBlue,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No. of clients',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: subtleGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // 3. Goal Reminders Card
              Expanded(
                child: Consumer(
                  builder: (context, ref, child) {
                    final remindersAsync = ref.watch(allGoalRemindersProvider);
                    
                    return GestureDetector(
                      onTap: () => _showGoalDeadlinesDialog(context, clients),
                      child: Container(
                        height: 200,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                          border: Border.all(
                            color: warningOrange.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: warningOrange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Stack(
                                children: [
                                  Icon(
                                    Icons.flag,
                                    color: warningOrange,
                                    size: 28,
                                  ),
                                  remindersAsync.when(
                                    data: (reminders) {
                                      if (reminders.isEmpty) return const SizedBox.shrink();
                                      return Positioned(
                                        right: -2,
                                        top: -2,
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: errorRed,
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          constraints: const BoxConstraints(
                                            minWidth: 20,
                                            minHeight: 20,
                                          ),
                                          child: Text(
                                            '${reminders.length}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      );
                                    },
                                    loading: () => const SizedBox.shrink(),
                                    error: (_, __) => const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Goal Reminders',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: deepBlue,
                              ),
                            ),
                            const SizedBox(height: 8),
                            remindersAsync.when(
                              data: (reminders) => Text(
                                reminders.isEmpty 
                                  ? 'No reminders' 
                                  : '${reminders.length} reminder${reminders.length > 1 ? 's' : ''}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: reminders.isEmpty ? subtleGrey : warningOrange,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              loading: () => Text(
                                'Loading...',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: subtleGrey,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              error: (_, __) => Text(
                                'Click to view',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: subtleGrey,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              const SizedBox(width: 12),
              
              // 4. Recycle Bin Card
              Expanded(
                child: Consumer(
                  builder: (context, ref, _) {
                    // Watch the recycle bin refresh provider to update count
                    ref.watch(recycleBinRefreshProvider);
                    
                    return GestureDetector(
                      onTap: () => _showRecycleBinDialog(context),
                      child: Container(
                        height: 200,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                          border: Border.all(
                            color: dashboardPurple.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: dashboardPurple.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.delete_outline,
                                color: dashboardPurple,
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Recycle Bin',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: deepBlue,
                              ),
                            ),
                            const SizedBox(height: 8),
                            FutureBuilder<int>(
                              future: RecycleBinService().getRecycleBinCount(),
                              builder: (context, snapshot) {
                                final count = snapshot.data ?? 0;
                                return Text(
                                  '$count items',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: count > 0 ? dashboardPurple : subtleGrey,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // Second Row: Diary Section and Centralization Status Card
          Row(
            children: [
              // Diary Section - Square-shaped and simpler
              Container(
                width: 200,
                height: 200,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  onEnter: (_) => setState(() => _isDiaryHovered = true),
                  onExit: (_) => setState(() => _isDiaryHovered = false),
                  child: GestureDetector(
                    onTap: () => _showVideoTransitionAndNavigate(),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      transform: Matrix4.identity()..scale(_isDiaryHovered ? 1.02 : 1.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 15,
                            offset: const Offset(0, 6),
                            spreadRadius: 2,
                          ),
                        ],
                        border: Border.all(
                          color: Colors.brown[300]!,
                          width: 2,
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.brown[50]!,
                              Colors.brown[100]!,
                              Colors.brown[50]!,
                            ],
                          ),
                        ),
                        child: Stack(
                          children: [
                            // Spiral binding effect
                            Positioned(
                              left: 0,
                              top: 0,
                              bottom: 0,
                              child: Container(
                                width: 12,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.grey[400]!,
                                      Colors.grey[600]!,
                                      Colors.grey[400]!,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.2),
                                      blurRadius: 4,
                                      offset: const Offset(1, 0),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            
                            // Spiral binding rings
                            Positioned(left: 6, top: 20, child: _buildBindingRing()),
                            Positioned(left: 6, top: 60, child: _buildBindingRing()),
                            Positioned(left: 6, top: 100, child: _buildBindingRing()),
                            Positioned(left: 6, top: 140, child: _buildBindingRing()),
                            
                            // Diary label
                            Positioned(
                              top: 20,
                              left: 30,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.brown[200],
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.brown[300]!,
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.1),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  'DIARY',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.brown[800],
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                            ),
                            
                            // Diary Content - Video or Image
                            Positioned.fill(
                              child: (_isDiaryVideoPlaying || _isNavigating) && _diaryVideoController != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: FittedBox(
                                        fit: BoxFit.cover,
                                        child: SizedBox(
                                          width: _diaryVideoController!.value.size.width,
                                          height: _diaryVideoController!.value.size.height,
                                          child: VideoPlayer(_diaryVideoController!),
                                        ),
                                      ),
                                    )
                                  : Image.asset(
                                      'assets/images/Diary.png',
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          width: 80,
                                          height: 80,
                                          decoration: BoxDecoration(
                                            color: Colors.grey[200],
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Icon(
                                            Icons.image_not_supported,
                                            color: Colors.grey[400],
                                            size: 40,
                                          ),
                                        );
                                      },
                                    ),
                            ),
                            
                                                           
                            
                            // Hover effect overlay
                            Positioned.fill(
                              child: AnimatedOpacity(
                                opacity: _isDiaryHovered ? 1.0 : 0.0,
                                duration: const Duration(milliseconds: 200),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Centralization Status Card
              const Expanded(
                child: CentralizationStatusCard(),
              ),
              
              const SizedBox(width: 12),
              
              // Market News Widget
              const MarketNewsWidget(),
            ],
          ),
          
          const SizedBox(height: 32),
          
        ],
      ),
    );
  }


  Widget _buildClientListItem(Client client, String sortBy) {
    String value = '';
    String label = '';
    Color valueColor = Colors.blue[600]!;
    
    switch (sortBy) {
      case 'aum':
        final aum = client.aum ?? 0;
        value = '₹${(aum / 100000).toStringAsFixed(1)}L';
        label = 'AUM';
        valueColor = Colors.green[600]!;
        break;
      case 'sip':
        final sip = client.sipAmount ?? 0;
        value = IndianCurrencyUtils.formatCurrencyFull(sip);
        label = 'SIP';
        valueColor = Colors.orange[600]!;
        break;
      case 'clients':
        value = '${client.age} years';
        label = 'Age';
        valueColor = Colors.purple[600]!;
        break;
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: valueColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: valueColor.withOpacity(0.2),
              child: Text(
                client.name.isNotEmpty ? client.name[0].toUpperCase() : '?',
                style: TextStyle(
                  color: valueColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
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
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.email_outlined,
                      size: 14,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        client.email ?? 'No email',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (client.phone != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.phone_outlined,
                        size: 14,
                        color: Colors.grey[500],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        client.phone!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: valueColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: valueColor.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: valueColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: valueColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  // Data calculation methods
  double _computeTotalAum(List<Client> clients) {
    double total = 0;
    for (final client in clients) {
      if (client.aum != null && client.aum! > 0) {
        total += client.aum!;
      } else if (client.netWorthHistory.isNotEmpty) {
        total += client.netWorthHistory.last.value;
      }
    }
    return total;
  }

  double _computeTotalSip(List<Client> clients) {
    double total = 0;
    for (final client in clients) {
      if (client.sipAmount != null && client.sipAmount! > 0) {
        total += client.sipAmount!;
      }
    }
    return total;
  }

  double _computeAumGrowth(List<Client> clients) {
    if (clients.isEmpty) return 0;
    
    double currentTotal = 0;
    double previousTotal = 0;
    
    for (final client in clients) {
      if (client.netWorthHistory.length >= 2) {
        currentTotal += client.netWorthHistory.last.value;
        previousTotal += client.netWorthHistory[client.netWorthHistory.length - 2].value;
      } else if (client.aum != null && client.aum! > 0) {
        currentTotal += client.aum!;
        previousTotal += client.aum! * 0.95;
      }
    }
    
    if (previousTotal == 0) return 0;
    return ((currentTotal - previousTotal) / previousTotal) * 100;
  }

  int _computeTasksDueWithDailySchedule(List<Client> clients, List<Task> databaseTasks, DailySchedule? dailySchedule) {
    // Use the same logic as the green banner - prioritize DailySchedule tasks
    if (dailySchedule != null && dailySchedule.tasks.isNotEmpty) {
      // Count only incomplete tasks (exclude completed tasks)
      final incompleteTasks = dailySchedule.tasks.where((task) => !task.isCompleted).toList();
      print('DEBUG: Main Dashboard - DailySchedule has ${dailySchedule.tasks.length} total tasks, ${incompleteTasks.length} incomplete tasks');
      return incompleteTasks.length;
    }
    
    // Fallback to original logic if no DailySchedule
    int totalTasks = 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // Count tasks from clients
    for (final client in clients) {
      for (final task in client.tasks) {
        // EXCLUDE completed tasks - only count pending and overdue tasks
        if (task.status == TaskStatus.pending || task.status == TaskStatus.overdue) {
          // Check if task is actually due (overdue or due today)
          try {
            final dueDate = DateTime.parse(task.dueDate);
            final taskDueDate = DateTime(dueDate.year, dueDate.month, dueDate.day);
            
            // Count if overdue or due today
            if (taskDueDate.isBefore(today) || taskDueDate.isAtSameMomentAs(today)) {
              totalTasks++;
            }
          } catch (e) {
            // If date parsing fails, count as overdue if status is overdue
            if (task.status == TaskStatus.overdue) {
              totalTasks++;
            }
          }
        }
      }
    }
    
    // Count tasks from database (daily tasks)
    for (final task in databaseTasks) {
      // EXCLUDE completed tasks - only count pending and overdue tasks
      if (task.status == TaskStatus.pending || task.status == TaskStatus.overdue) {
        // Check if task is actually due (overdue or due today)
        try {
          final dueDate = DateTime.parse(task.dueDate);
          final taskDueDate = DateTime(dueDate.year, dueDate.month, dueDate.day);
          
          // Count if overdue or due today
          if (taskDueDate.isBefore(today) || taskDueDate.isAtSameMomentAs(today)) {
            totalTasks++;
          }
        } catch (e) {
          // If date parsing fails, count as overdue if status is overdue
          if (task.status == TaskStatus.overdue) {
            totalTasks++;
          }
        }
      }
    }
    
    return totalTasks;
  }

  String _getTasksDueTextWithOverdue(DailySchedule? dailySchedule) {
    if (dailySchedule == null) return '0';
    
    // Filter out completed tasks
    final incompleteTasks = dailySchedule.tasks.where((task) => !task.isCompleted).toList();
    final today = DateTime.now();
    
    // Check for overdue tasks (only among incomplete tasks)
    final overdueTasks = incompleteTasks.where((task) {
      if (task.dueDate == null) return false;
      return task.dueDate!.isBefore(DateTime(today.year, today.month, today.day));
    }).toList();
    
    if (overdueTasks.isNotEmpty) {
      return '${incompleteTasks.length} (${overdueTasks.length} overdue)';
    } else {
      return '${incompleteTasks.length}';
    }
  }

   
   Widget _buildBindingRing() {
     return Container(
       width: 8,
       height: 8,
       decoration: BoxDecoration(
         color: Colors.grey[600],
         shape: BoxShape.circle,
         boxShadow: [
           BoxShadow(
             color: Colors.black.withValues(alpha: 0.3),
             blurRadius: 2,
             offset: const Offset(1, 1),
           ),
         ],
       ),
     );
   }

  void _showTasksDueDialog(BuildContext context, List<Client> clients, List<Task> databaseTasks, DailySchedule? dailySchedule) {
    // Use DailySchedule data (same as green banner and Tasks Today card)
    if (dailySchedule == null || dailySchedule.tasks.isEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.task_alt, color: Colors.orange[600]),
              const SizedBox(width: 8),
              const Text('Tasks Due (0)'),
            ],
          ),
          content: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_outline, size: 64, color: Colors.green),
                SizedBox(height: 16),
                Text('No tasks due today!', style: TextStyle(fontSize: 18)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
      return;
    }

    final today = DateTime.now();
    final tasks = dailySchedule.tasks;
    
    // Convert DailySchedule tasks to display format (exclude completed tasks)
    List<Map<String, dynamic>> dueTasks = tasks.where((task) => !task.isCompleted).map((dailyTask) {
      // For overdue testing, let's set yesterday's date for task "ggg"
      DateTime? taskDueDate;
      if (dailyTask.title.toLowerCase() == 'ggg') {
        // Set ggg to yesterday's date for testing
        taskDueDate = DateTime.now().subtract(const Duration(days: 1));
      } else if (dailyTask.dueDate != null) {
        taskDueDate = dailyTask.dueDate;
      } else {
        taskDueDate = DateTime.now();
      }
      
      final isOverdue = taskDueDate?.isBefore(DateTime(today.year, today.month, today.day)) ?? false;
      
      return {
        'task': dailyTask,
        'client': null,
        'isOverdue': isOverdue,
        'dueDate': taskDueDate,
        'isCompleted': dailyTask.isCompleted,
      };
    }).toList();
    
    // Sort tasks: overdue first, then by due date
    dueTasks.sort((a, b) {
      if (a['isOverdue'] && !b['isOverdue']) return -1;
      if (!a['isOverdue'] && b['isOverdue']) return 1;
      if (a['dueDate'] == null && b['dueDate'] != null) return 1;
      if (a['dueDate'] != null && b['dueDate'] == null) return -1;
      if (a['dueDate'] == null && b['dueDate'] == null) return 0;
      return a['dueDate'].compareTo(b['dueDate']);
    });

     showDialog(
       context: context,
       builder: (context) => AlertDialog(
         title: Row(
           children: [
             Icon(Icons.task_alt, color: Colors.orange[600]),
             const SizedBox(width: 8),
             Text('Tasks Due (${dueTasks.length})'),
           ],
         ),
         content: SizedBox(
           width: double.maxFinite,
           height: 400,
           child: dueTasks.isEmpty
               ? Center(
                   child: Column(
                     mainAxisAlignment: MainAxisAlignment.center,
                     children: [
                       Icon(Icons.check_circle_outline, size: 64, color: Colors.green[300]),
                       const SizedBox(height: 16),
                       Text(
                         'No tasks due!',
                         style: TextStyle(
                           fontSize: 18,
                           fontWeight: FontWeight.w500,
                           color: Colors.grey[600],
                         ),
                       ),
                       const SizedBox(height: 8),
                       Text(
                         'All caught up',
                         style: TextStyle(
                           fontSize: 14,
                           color: Colors.grey[500],
                         ),
                       ),
                     ],
                   ),
                 )
               : ListView.builder(
                   itemCount: dueTasks.length,
                   itemBuilder: (context, index) {
                     final item = dueTasks[index];
                     final dailyTask = item['task'] as DailyTask;
                     final client = item['client'] as Client?; // Allow null for daily tasks
                     final isOverdue = item['isOverdue'] as bool;
                     final dueDate = item['dueDate'] as DateTime?;
                     final isCompleted = item['isCompleted'] as bool;
                     
                     return Container(
                       margin: const EdgeInsets.only(bottom: 8),
                       padding: const EdgeInsets.all(12),
                       decoration: BoxDecoration(
                         color: isCompleted 
                           ? Colors.green[50] 
                           : isOverdue 
                             ? Colors.red[50] 
                             : Colors.orange[50],
                         borderRadius: BorderRadius.circular(8),
                         border: Border.all(
                           color: isCompleted
                             ? Colors.green[200]!
                             : isOverdue 
                               ? Colors.red[200]! 
                               : Colors.orange[200]!,
                         ),
                       ),
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Row(
                             children: [
                               Expanded(
                                 child: Text(
                                   dailyTask.title,
                                   style: const TextStyle(
                                     fontWeight: FontWeight.w600,
                                     fontSize: 14,
                                   ),
                                 ),
                               ),
                               Container(
                                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                 decoration: BoxDecoration(
                                   color: isCompleted
                                     ? Colors.green[100]
                                     : isOverdue 
                                       ? Colors.red[100] 
                                       : Colors.orange[100],
                                   borderRadius: BorderRadius.circular(12),
                                 ),
                                 child: Text(
                                   isCompleted 
                                     ? 'Completed' 
                                     : isOverdue 
                                       ? 'Overdue' 
                                       : 'Due Today',
                                   style: TextStyle(
                                     fontSize: 12,
                                     fontWeight: FontWeight.w500,
                                     color: isCompleted
                                       ? Colors.green[700]
                                       : isOverdue 
                                         ? Colors.red[700] 
                                         : Colors.orange[700],
                                   ),
                                 ),
                               ),
                             ],
                           ),
                           const SizedBox(height: 4),
                           Text(
                             client != null ? 'Client: ${client.name}' : 'Daily Task',
                             style: TextStyle(
                               fontSize: 12,
                               color: Colors.grey[600],
                             ),
                           ),
                           if (dueDate != null) ...[
                             const SizedBox(height: 2),
                             Text(
                               isOverdue 
                                 ? 'OVERDUE: ${_formatDate(dueDate)}' 
                                 : 'Due: ${_formatDate(dueDate)}',
                               style: TextStyle(
                                 fontSize: 12,
                                 color: isOverdue 
                                   ? Colors.red[700] 
                                   : Colors.grey[600],
                                 fontWeight: isOverdue 
                                   ? FontWeight.bold 
                                   : FontWeight.normal,
                               ),
                             ),
                           ],
                           if (dailyTask.notes != null && dailyTask.notes!.isNotEmpty) ...[
                             const SizedBox(height: 4),
                             Text(
                               dailyTask.notes!,
                               style: TextStyle(
                                 fontSize: 12,
                                 color: Colors.grey[700],
                                 fontStyle: FontStyle.italic,
                               ),
                             ),
                           ],
                         ],
                       ),
                     );
                   },
                 ),
         ),
         actions: [
           TextButton(
             onPressed: () => Navigator.pop(context),
             child: const Text('Close'),
           ),
         ],
       ),
     );
   }

   String _formatDate(DateTime date) {
     final now = DateTime.now();
     final today = DateTime(now.year, now.month, now.day);
     final yesterday = today.subtract(const Duration(days: 1));
     final tomorrow = today.add(const Duration(days: 1));
     
     if (date.isAtSameMomentAs(today)) {
       return 'Today';
     } else if (date.isAtSameMomentAs(yesterday)) {
       return 'Yesterday';
     } else if (date.isAtSameMomentAs(tomorrow)) {
       return 'Tomorrow';
     } else {
       return '${date.day}/${date.month}/${date.year}';
     }
   }

  void _showGoalDeadlinesDialog(BuildContext context, List<Client> clients) async {
    // Get the closest upcoming reminder for each goal (service handles the logic)
    final goalReminderService = GoalReminderService();
    final remindersList = await goalReminderService.getUpcomingReminders();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 30,
                offset: const Offset(0, 15),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.flag,
                        color: Colors.orange[600],
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Goal Reminders',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${remindersList.length} reminders found',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.close, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Content
              Expanded(
                child: remindersList.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 64,
                              color: Colors.green[300],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No upcoming goal reminders!',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'All goals are on track',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: remindersList.length,
                        itemBuilder: (context, index) {
                          final reminder = remindersList[index];
                          final now = DateTime.now();
                          final today = DateTime(now.year, now.month, now.day);
                          final reminderDate = DateTime(reminder.remindAt.year, reminder.remindAt.month, reminder.remindAt.day);
                          final daysUntil = reminderDate.difference(today).inDays;
                          final isOverdue = daysUntil < 0;
                          
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                              border: Border.all(
                                color: isOverdue ? Colors.red[200]! : Colors.orange[200]!,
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
                                        color: isOverdue ? Colors.red.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.flag,
                                        color: isOverdue ? Colors.red[600] : Colors.orange[600],
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Goal Reminder',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: isOverdue ? Colors.red[800] : Colors.orange[800],
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: isOverdue ? Colors.red[100] : Colors.orange[100],
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        isOverdue 
                                            ? 'Overdue by ${-daysUntil} days'
                                            : daysUntil == 0
                                                ? 'Due Today'
                                                : '$daysUntil days left',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: isOverdue ? Colors.red[700] : Colors.orange[700],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.person,
                                      size: 16,
                                      color: Colors.grey[500],
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Client: ${reminder.clientName ?? 'Unknown'}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[700],
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today,
                                      size: 16,
                                      color: Colors.grey[500],
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Reminder Date: ${_formatDate(reminderDate)}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.category,
                                      size: 16,
                                      color: Colors.grey[500],
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Category: ${reminder.reminderCategory}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              
              // Action buttons
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () async {
                        try {
                          await goalReminderService.createRemindersForExistingGoals();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Reminders created for existing goals!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          Navigator.pop(context);
                          _showGoalDeadlinesDialog(context, clients);
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error creating reminders: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Create Reminders'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () async {
                        try {
                          await goalReminderService.deleteTestGoals();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Test goals deleted!'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                          Navigator.pop(context);
                          _showGoalDeadlinesDialog(context, clients);
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error deleting test goals: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.delete, size: 18),
                      label: const Text('Delete Test'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

   void _showRecycleBinDialog(BuildContext context) {
     showDialog(
       context: context,
       builder: (context) => Consumer(
         builder: (context, ref, _) {
           // Watch the recycle bin refresh provider
           ref.watch(recycleBinRefreshProvider);
           
           return FutureBuilder<List<RecycleBinItem>>(
             future: RecycleBinService().getRecycleBinItems(),
             builder: (context, snapshot) {
               if (!snapshot.hasData) {
                 return const AlertDialog(
                   title: Text('Recycle Bin'),
                   content: Center(
                     child: CircularProgressIndicator(),
                   ),
                 );
               }
               
               final items = snapshot.data!;
               
               return AlertDialog(
         title: Row(
           children: [
             Container(
               width: 32,
               height: 32,
               decoration: BoxDecoration(
                 borderRadius: BorderRadius.circular(8),
                 boxShadow: [
                   BoxShadow(
                     color: Colors.blue.withValues(alpha: 0.2),
                     blurRadius: 4,
                     offset: const Offset(0, 1),
                   ),
                 ],
               ),
               child: ClipRRect(
                 borderRadius: BorderRadius.circular(8),
                 child: Image.asset(
                   'assets/images/Recycle_bin.png',
                   fit: BoxFit.cover,
                 ),
               ),
             ),
             const SizedBox(width: 12),
             Text('Recycle Bin (${items.length})'),
           ],
         ),
         content: SizedBox(
           width: double.maxFinite,
           height: 400,
           child: items.isEmpty
               ? Center(
                   child: Column(
                     mainAxisAlignment: MainAxisAlignment.center,
                     children: [
                       Container(
                         width: 80,
                         height: 80,
                         decoration: BoxDecoration(
                           borderRadius: BorderRadius.circular(20),
                           boxShadow: [
                             BoxShadow(
                               color: Colors.blue.withValues(alpha: 0.1),
                               blurRadius: 12,
                               offset: const Offset(0, 4),
                             ),
                           ],
                         ),
                         child: ClipRRect(
                           borderRadius: BorderRadius.circular(20),
                           child: Image.asset(
                             'assets/images/Recycle_bin.png',
                             fit: BoxFit.cover,
                             color: Colors.grey[300],
                             colorBlendMode: BlendMode.modulate,
                           ),
                         ),
                       ),
                       const SizedBox(height: 16),
                       Text(
                         'Recycle Bin is Empty',
                         style: TextStyle(
                           fontSize: 18,
                           fontWeight: FontWeight.w500,
                           color: Colors.grey[600],
                         ),
                       ),
                       const SizedBox(height: 8),
                       Text(
                         'Deleted items will appear here',
                         style: TextStyle(
                           fontSize: 14,
                           color: Colors.grey[500],
                         ),
                       ),
                     ],
                   ),
                 )
               : Column(
                   children: [
                     // Refresh reminder message
                     Container(
                       width: double.infinity,
                       padding: const EdgeInsets.all(12),
                       margin: const EdgeInsets.only(bottom: 8),
                       decoration: BoxDecoration(
                         color: Colors.grey[100],
                         borderRadius: BorderRadius.circular(8),
                         border: Border.all(color: Colors.grey[300]!),
                       ),
                       child: Row(
                         children: [
                           Icon(
                             Icons.info_outline,
                             size: 16,
                             color: Colors.grey[600],
                           ),
                           const SizedBox(width: 8),
                           Expanded(
                             child: Text(
                               'Please click refresh after restoring an item',
                               style: TextStyle(
                                 fontSize: 12,
                                 color: Colors.grey[600],
                                 fontStyle: FontStyle.italic,
                               ),
                             ),
                           ),
                         ],
                       ),
                     ),
                     // Items list
                     Expanded(
                       child: ListView.builder(
                         itemCount: items.length,
                   itemBuilder: (context, index) {
                     final item = items[index];
                     final daysUntilAutoDelete = item.autoDeleteAt.difference(DateTime.now()).inDays;
                     
                     return Container(
                       margin: const EdgeInsets.only(bottom: 8),
                       padding: const EdgeInsets.all(12),
                       decoration: BoxDecoration(
                         color: Colors.orange[50],
                         borderRadius: BorderRadius.circular(8),
                         border: Border.all(color: Colors.orange[200]!),
                       ),
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Row(
                             children: [
                              Expanded(
                                child: Text(
                                  item.itemName.isEmpty 
                                    ? (item.itemData['title'] as String? ?? 'Unnamed Item')
                                    : item.itemName,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                     color: Colors.orange[800],
                                   ),
                                 ),
                               ),
                               Container(
                                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                 decoration: BoxDecoration(
                                   color: Colors.orange[100],
                                   borderRadius: BorderRadius.circular(12),
                                 ),
                                 child: Text(
                                   item.itemType.toUpperCase(),
                                   style: TextStyle(
                                     fontSize: 12,
                                     fontWeight: FontWeight.w500,
                                     color: Colors.orange[700],
                                   ),
                                 ),
                               ),
                             ],
                           ),
                           const SizedBox(height: 4),
                           Text(
                             'Deleted: ${_formatDate(item.deletedAt)}',
                             style: TextStyle(
                               fontSize: 12,
                               color: Colors.grey[600],
                             ),
                           ),
                           const SizedBox(height: 2),
                           Text(
                             'Auto-delete in $daysUntilAutoDelete days',
                             style: TextStyle(
                               fontSize: 12,
                               color: daysUntilAutoDelete <= 7 ? Colors.red[600] : Colors.grey[600],
                               fontWeight: daysUntilAutoDelete <= 7 ? FontWeight.w500 : FontWeight.normal,
                             ),
                           ),
                           const SizedBox(height: 8),
                           Row(
                             children: [
                               ElevatedButton.icon(
                                 onPressed: () async {
                                   try {
                                    final recycleBinService = RecycleBinService();
                                    await recycleBinService.restoreItem(item.itemId);
                                    // Force refresh relevant providers based on item type
                                    if (mounted) {
                                      final container = ProviderScope.containerOf(context, listen: false);
                                      // Invalidate based on item type
                                      switch (item.itemType) {
                                        case 'task':
                                          container.invalidate(tasksBySelectedDateProvider);
                                          container.invalidate(dailyScheduleProvider);
                                          break;
                                        case 'note':
                                          container.invalidate(diaryNotesProvider);
                                          break;
                                        case 'touchpoint':
                                          container.invalidate(touchpointsBySelectedDateProvider);
                                          break;
                                        case 'nca':
                                          container.invalidate(ncaEntriesProvider);
                                          container.invalidate(ncaBySelectedDateProvider);
                                          break;
                                        case 'ebu':
                                          container.invalidate(ebuEntriesProvider);
                                          container.invalidate(ebuBySelectedDateProvider);
                                          break;
                                        case 'client':
                                        case 'goal':
                                          container.invalidate(clientsProvider);
                                          break;
                                      }
                                      
                                      // Trigger recycle bin refresh (auto-refresh the dialog)
                                      container.read(recycleBinRefreshProvider.notifier).state++;
                                    }
                                    print('Dashboard: Item ${item.itemId} restored successfully');
                                    
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${item.itemName} restored successfully!'),
                                        backgroundColor: Colors.green,
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  } catch (e) {
                                     ScaffoldMessenger.of(context).showSnackBar(
                                       SnackBar(content: Text('Error restoring item: $e')),
                                     );
                                   }
                                 },
                                 icon: const Icon(Icons.restore, size: 16),
                                 label: const Text('Restore'),
                                 style: ElevatedButton.styleFrom(
                                   backgroundColor: Colors.green[600],
                                   foregroundColor: Colors.white,
                                   shape: RoundedRectangleBorder(
                                     borderRadius: BorderRadius.circular(8),
                                   ),
                                 ),
                               ),
                               const SizedBox(width: 8),
                               ElevatedButton.icon(
                                 onPressed: () async {
                                   final confirmed = await showDialog<bool>(
                                     context: context,
                                     builder: (context) => AlertDialog(
                                       title: const Text('Permanently Delete'),
                                       content: Text('Are you sure you want to permanently delete "${item.itemName}"? This action cannot be undone.'),
                                       actions: [
                                         TextButton(
                                           onPressed: () => Navigator.pop(context, false),
                                           child: const Text('Cancel'),
                                         ),
                                         TextButton(
                                           onPressed: () => Navigator.pop(context, true),
                                           child: const Text('Delete'),
                                         ),
                                       ],
                                     ),
                                   );
                                   
                                  if (confirmed == true) {
                                    try {
                                      final recycleBinService = RecycleBinService();
                                      await recycleBinService.permanentlyDeleteItem(item.itemId);
                                      
                                      // Trigger recycle bin refresh (auto-refresh the dialog)
                                      if (mounted) {
                                        final container = ProviderScope.containerOf(context, listen: false);
                                        container.read(recycleBinRefreshProvider.notifier).state++;
                                      }
                                      
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Item permanently deleted!'),
                                          backgroundColor: Colors.orange,
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                    } catch (e) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Error deleting item: $e'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  }
                                 },
                                 icon: const Icon(Icons.delete_forever, size: 16),
                                 label: const Text('Delete Forever'),
                                 style: ElevatedButton.styleFrom(
                                   backgroundColor: Colors.red[600],
                                   foregroundColor: Colors.white,
                                   shape: RoundedRectangleBorder(
                                     borderRadius: BorderRadius.circular(8),
                                   ),
                                 ),
                               ),
                             ],
                           ),
                         ],
                       ),
                     );
                   },
                 ),
                     ),
                   ],
                 ),
         ),
         actions: [
           TextButton(
             onPressed: () async {
               final confirmed = await showDialog<bool>(
                 context: context,
                 builder: (context) => AlertDialog(
                   title: const Text('Empty Recycle Bin'),
                   content: const Text('Are you sure you want to permanently delete all items in the recycle bin? This action cannot be undone.'),
                   actions: [
                     TextButton(
                       onPressed: () => Navigator.pop(context, false),
                       child: const Text('Cancel'),
                     ),
                     TextButton(
                       onPressed: () => Navigator.pop(context, true),
                       child: const Text('Empty Bin'),
                     ),
                   ],
                 ),
               );
               
              if (confirmed == true) {
                try {
                  final recycleBinService = RecycleBinService();
                  await recycleBinService.emptyRecycleBin();
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Recycle bin emptied!'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 2),
                    ),
                  );
                  
                  // Small delay to ensure database operations complete
                  await Future.delayed(const Duration(milliseconds: 200));
                  
                  // Trigger recycle bin refresh (auto-refresh the dialog)
                  if (mounted) {
                    final container = ProviderScope.containerOf(context, listen: false);
                    container.read(recycleBinRefreshProvider.notifier).state++;
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error emptying recycle bin: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
             },
             child: const Text('Empty Bin'),
           ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      );
            },
          );
        },
      ),
    );
  }

  Widget _buildStaticMissionBanner() {
    return GestureDetector(
      onTap: () => context.go('/achievements/missions'),
      child: Container(
        height: 120,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF667eea),
              Color(0xFF764ba2),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF667eea).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.flag_circle_rounded,
                size: 40,
                color: Colors.white,
              ),
            ),
            
            const SizedBox(width: 20),
            
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Today's Mission",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Call 3 clients with SIP top-up opportunities worth ₹18,000",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'High Priority',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        '100 XP',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Arrow
            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white70,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with trophy icon
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: primaryGold.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.emoji_events,
                  color: primaryGold,
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Achievements',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: deepBlue,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // XP and Level info
          Text(
            'XP: 2450 • Level: Silver',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Achievement badges
          Row(
            children: [
              _buildAchievementBadge(true), // Earned
              const SizedBox(width: 6),
              _buildAchievementBadge(true), // Earned
              const SizedBox(width: 6),
              _buildAchievementBadge(false), // Locked
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Progress section
          Row(
            children: [
              // Circular progress
              SizedBox(
                width: 40,
                height: 40,
                child: Stack(
                  children: [
                    // Background circle
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey[100],
                      ),
                    ),
                    // Progress circle
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.transparent,
                        border: Border.all(
                          color: primaryGold,
                          width: 3,
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          '96%',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: deepBlue,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Progress text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'to Gold',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Keep going!',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Arrow icon
              Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: Colors.grey[400],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementBadge(bool isEarned) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isEarned ? successGreen.withOpacity(0.1) : Colors.grey[100],
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isEarned ? successGreen.withOpacity(0.3) : Colors.grey[300]!,
          width: 1,
        ),
      ),
      child: Icon(
        isEarned ? Icons.emoji_events : Icons.lock,
        size: 12,
        color: isEarned ? successGreen : Colors.grey[400],
      ),
    );
  }

  Widget _buildCompactMissionBox() {
    return GestureDetector(
      onTap: () => context.go('/achievements/missions'),
      child: Container(
        height: 160,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF667eea),
              Color(0xFF764ba2),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF667eea).withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with icon
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.flag_circle_rounded,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    "Today's Mission",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white70,
                  size: 16,
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Mission content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Call 3 clients with SIP top-up opportunities",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const Spacer(),
                  
                  // Bottom row with priority and XP
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'High',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        '100 XP',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactAchievementsBox() {
    return GestureDetector(
      onTap: () => context.go('/achievements'),
      child: Container(
        height: 160,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(
            color: primaryGold.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with trophy icon
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryGold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.emoji_events,
                    color: primaryGold,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Achievements',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: deepBlue,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: subtleGrey,
                  size: 16,
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'XP: 2450 • Level: Silver',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Achievement badges
                  Row(
                    children: [
                      _buildCompactAchievementBadge(true),
                      const SizedBox(width: 6),
                      _buildCompactAchievementBadge(true),
                      const SizedBox(width: 6),
                      _buildCompactAchievementBadge(false),
                    ],
                  ),
                  
                  const Spacer(),
                  
                  // Progress section
                  Row(
                    children: [
                      // Circular progress
                      SizedBox(
                        width: 30,
                        height: 30,
                        child: Stack(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.grey[100],
                              ),
                            ),
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.transparent,
                                border: Border.all(
                                  color: primaryGold,
                                  width: 2,
                                ),
                              ),
                              child: const Center(
                                child: Text(
                                  '96%',
                                  style: TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    color: deepBlue,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(width: 8),
                      
                      // Progress text
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'to Gold',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                            ),
                            Text(
                              'Keep going!',
                              style: TextStyle(
                                fontSize: 9,
                                color: Colors.grey[500],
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
      ),
    );
  }

  Widget _buildCompactAchievementBadge(bool isEarned) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: isEarned ? successGreen.withOpacity(0.1) : Colors.grey[100],
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isEarned ? successGreen.withOpacity(0.3) : Colors.grey[300]!,
          width: 1,
        ),
      ),
      child: Icon(
        isEarned ? Icons.emoji_events : Icons.lock,
        size: 10,
        color: isEarned ? successGreen : Colors.grey[400],
      ),
    );
  }

  Widget _buildCompactRatioBox(List<Client> clients) {
    return Container(
      height: 150,
      padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(
            color: dashboardPurple.withOpacity(0.2),
            width: 1,
          ),
        ),
      child: StatefulBuilder(
        builder: (context, setState) {
          // Initialize state variable inside StatefulBuilder to persist across rebuilds
          String selectedAnalysis = 'AUM';
          
          return Builder(
            builder: (context) {
              // Create a new StatefulBuilder to manage the selectedAnalysis state
              return StatefulBuilder(
                builder: (context, innerSetState) {
                  return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
                      // Header with icon and analysis toggle
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: dashboardPurple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.pie_chart,
                    color: dashboardPurple,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    '80-20 Ratio',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: deepBlue,
                    ),
                  ),
                ),
                          // Analysis Type Toggle
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  print('🔍 AUM button tapped');
                                  innerSetState(() {
                                    selectedAnalysis = 'AUM';
                                  });
                                  print('🔍 AUM value set: $selectedAnalysis');
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: selectedAnalysis == 'AUM' ? dashboardPurple : Colors.grey[200],
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'AUM',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: selectedAnalysis == 'AUM' ? Colors.white : Colors.grey[700],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () {
                                  print('🔍 SIP button tapped');
                                  innerSetState(() {
                                    selectedAnalysis = 'SIP';
                                  });
                                  print('🔍 SIP value set: $selectedAnalysis');
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: selectedAnalysis == 'SIP' ? dashboardPurple : Colors.grey[200],
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'SIP',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: selectedAnalysis == 'SIP' ? Colors.white : Colors.grey[700],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                ),
              ],
            ),
            
                      const SizedBox(height: 6),
            
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                              '80% ${selectedAnalysis} from top 20% clients',
                    style: TextStyle(
                                fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                                height: 1.1,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                            const SizedBox(height: 6),
                  
                  // Visual indicator
                  Container(
                              height: 3,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(2),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 8,
                          child: Container(
                            decoration: BoxDecoration(
                              color: dashboardPurple,
                                        borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                                        borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                            const SizedBox(height: 2),
                  
                  Row(
                    children: [
                      Text(
                        '80%',
                        style: TextStyle(
                                    fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: dashboardPurple,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '20%',
                        style: TextStyle(
                                    fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
                        ),
                      ),
                      
                      // Click to analyze button
                      GestureDetector(
                        onTap: () => _showTop20ClientsModal(clients, initialAnalysisType: selectedAnalysis),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            color: dashboardPurple.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: dashboardPurple.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.analytics_outlined,
                                color: dashboardPurple,
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Analyze ${selectedAnalysis}',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: dashboardPurple,
              ),
            ),
          ],
        ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}




// Enhanced AUM Growth Chart with animations
class EnhancedAumGrowthPainter extends CustomPainter {
  final List<Client> clients;
  final double totalAum;
  final double animation;

  EnhancedAumGrowthPainter({
    required this.clients,
    required this.totalAum,
    required this.animation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = Colors.blue.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;

    final path = Path();
    final fillPath = Path();

    final points = <Offset>[];
    final numPoints = 12;
    
    for (int i = 0; i <= numPoints; i++) {
      final x = (i / numPoints) * size.width;
      
      // Fix NaN issue when totalAum is 0 or very small
      if (totalAum <= 0) {
        // When no AUM data, show a flat line at 80% height
        points.add(Offset(x, size.height * 0.8));
        continue;
      }
      
      double baseValue = totalAum * 0.7;
      double growthFactor = 1.0 + (i / numPoints) * 0.4;
      double randomVariation = 0.1 * (i % 3 - 1);
      
      double yValue = baseValue * growthFactor * (1 + randomVariation);
      double maxValue = totalAum * 1.2;
      
      // Ensure we don't divide by zero or get NaN
      if (maxValue <= 0) {
        points.add(Offset(x, size.height * 0.8));
        continue;
      }
      
      double normalizedY = size.height - (yValue / maxValue) * size.height * 0.8;
      
      // Ensure the Y value is valid (not NaN or infinite)
      if (normalizedY.isNaN || normalizedY.isInfinite) {
        normalizedY = size.height * 0.8;
      }
      
      points.add(Offset(x, normalizedY));
    }

    // Animate the path drawing
    final animatedPoints = points.take((points.length * animation).round()).toList();
    
    if (animatedPoints.isNotEmpty) {
      path.moveTo(animatedPoints.first.dx, animatedPoints.first.dy);
      fillPath.moveTo(animatedPoints.first.dx, size.height);
      fillPath.lineTo(animatedPoints.first.dx, animatedPoints.first.dy);

      for (int i = 1; i < animatedPoints.length; i++) {
        path.lineTo(animatedPoints[i].dx, animatedPoints[i].dy);
        fillPath.lineTo(animatedPoints[i].dx, animatedPoints[i].dy);
      }

      if (animatedPoints.length > 1) {
        fillPath.lineTo(animatedPoints.last.dx, size.height);
        fillPath.close();
      }

      canvas.drawPath(fillPath, fillPaint);
      canvas.drawPath(path, paint);
    }

    // Draw data points
    for (int i = 0; i < animatedPoints.length; i++) {
      final point = animatedPoints[i];
      
      // Validate point coordinates to prevent NaN errors
      if (point.dx.isNaN || point.dy.isNaN || 
          point.dx.isInfinite || point.dy.isInfinite) {
        continue; // Skip invalid points
      }
      
      final pointPaint = Paint()
        ..color = Colors.blue
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(point, 3, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

