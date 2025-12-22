import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../data/models.dart';
import '../../services/birthday_automation_service.dart';
// Removed unused import
import 'birthday_messaging_screen.dart';

class BirthdayNotificationsWidget extends ConsumerStatefulWidget {
  final List<Client> clients;
  final VoidCallback? onRefresh;

  const BirthdayNotificationsWidget({
    super.key,
    required this.clients,
    this.onRefresh,
  });

  @override
  ConsumerState<BirthdayNotificationsWidget> createState() => _BirthdayNotificationsWidgetState();
}

class _BirthdayNotificationsWidgetState extends ConsumerState<BirthdayNotificationsWidget> {
  late List<BirthdayNotification> _notifications;
  late BirthdayStats _stats;

  @override
  void initState() {
    super.initState();
    _updateData();
    
    // Start birthday automation service
    BirthdayAutomationService.startDailyChecker(
      clients: widget.clients,
      onBirthdaysDetected: (birthdays) {
        setState(() {
          _updateData();
        });
      },
      onUpcomingBirthdaysDetected: (birthdays) {
        setState(() {
          _updateData();
        });
      },
    );
  }

  @override
  void didUpdateWidget(BirthdayNotificationsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clients != widget.clients) {
      BirthdayAutomationService.updateClients(widget.clients);
      _updateData();
    }
  }

  @override
  void dispose() {
    BirthdayAutomationService.stopDailyChecker();
    super.dispose();
  }

  void _updateData() {
    _notifications = BirthdayAutomationService.getNotifications();
    _stats = BirthdayAutomationService.getBirthdayStats();
  }

  @override
  Widget build(BuildContext context) {
    if (_notifications.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 16),
        _buildNotificationsList(),
      ],
    );
  }

  Widget _buildEmptyState() {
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
            Icons.cake_outlined,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No upcoming birthdays',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Birthday notifications will appear here when clients have upcoming birthdays',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.pink[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.cake,
            color: Colors.pink[700],
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Birthday Notifications',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              Text(
                '${_stats.today} today • ${_stats.thisWeek} this week',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () {
            BirthdayAutomationService.checkBirthdaysNow();
            setState(() {
              _updateData();
            });
          },
          icon: Icon(Icons.refresh, color: Colors.blue[600]),
          tooltip: 'Refresh',
        ),
      ],
    );
  }

  Widget _buildNotificationsList() {
    // Sort notifications: today first, then by days until birthday
    final sortedNotifications = List<BirthdayNotification>.from(_notifications)
      ..sort((a, b) {
        if (a.isToday && !b.isToday) return -1;
        if (!a.isToday && b.isToday) return 1;
        return a.daysUntilBirthday.compareTo(b.daysUntilBirthday);
      });

    return Column(
      children: sortedNotifications.take(5).map((notification) {
        return _buildNotificationCard(notification);
      }).toList(),
    );
  }

  Widget _buildNotificationCard(BirthdayNotification notification) {
    final isToday = notification.isToday;
    final isUnread = !notification.isRead;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isToday ? Colors.pink[50] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isToday ? Colors.pink[200]! : Colors.grey[200]!,
          width: isToday ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _openBirthdayMessaging(notification),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Birthday icon
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: notification.statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    isToday ? Icons.cake : Icons.cake_outlined,
                    color: notification.statusColor,
                    size: 20,
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Notification content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.clientName,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[800],
                              ),
                            ),
                          ),
                          if (isUnread)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: Colors.blue[600],
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      
                      const SizedBox(height: 4),
                      
                      Text(
                        notification.statusText,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: notification.statusColor,
                        ),
                      ),
                      
                      const SizedBox(height: 4),
                      
                      Text(
                        DateFormat('MMMM d').format(notification.birthdayDate),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Action buttons
                if (isToday && !notification.isSent) ...[
                  ElevatedButton.icon(
                    onPressed: () => _openBirthdayMessaging(notification),
                    icon: const Icon(Icons.send, size: 16),
                    label: const Text('Send'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink[600],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ] else if (notification.isSent) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 16,
                          color: Colors.green[700],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Sent',
                          style: TextStyle(
                            color: Colors.green[700],
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  IconButton(
                    onPressed: () => _openBirthdayMessaging(notification),
                    icon: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.grey[400],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openBirthdayMessaging(BirthdayNotification notification) {
    // Find the client
    final client = widget.clients.firstWhere(
      (c) => c.id == notification.clientId,
      orElse: () => Client(
        id: notification.clientId,
        name: notification.clientName,
        age: 0,
        riskProfile: '',
        netWorthHistory: [],
        events: [],
        tasks: [],
        dateOfBirth: notification.birthdayDate,
      ),
    );

    // Mark notification as read
    BirthdayAutomationService.markAsRead(notification.id);

    // Navigate to birthday messaging screen
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BirthdayMessagingScreen(
          client: client,
          isToday: notification.isToday,
        ),
      ),
    ).then((_) {
      // Refresh data when returning from messaging screen
      setState(() {
        _updateData();
      });
    });
  }
}

// Quick birthday actions widget for dashboard
class QuickBirthdayActions extends ConsumerWidget {
  final List<Client> clients;

  const QuickBirthdayActions({
    super.key,
    required this.clients,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayBirthdays = BirthdayAutomationService.getTodayBirthdays();
    final upcomingBirthdays = BirthdayAutomationService.getUpcomingBirthdays(7);
    
    if (todayBirthdays.isEmpty && upcomingBirthdays.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.pink[50]!, Colors.purple[50]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.pink[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.cake, color: Colors.pink[700]),
              const SizedBox(width: 8),
              Text(
                'Birthday Actions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.pink[800],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          if (todayBirthdays.isNotEmpty) ...[
            Text(
              '🎉 ${todayBirthdays.length} Birthday${todayBirthdays.length > 1 ? 's' : ''} Today!',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.pink[700],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: todayBirthdays.map((client) {
                return ActionChip(
                  avatar: CircleAvatar(
                    radius: 12,
                    backgroundColor: Colors.pink[100],
                    child: Text(
                      client.name[0].toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.pink[700],
                      ),
                    ),
                  ),
                  label: Text('Send to ${client.name.split(' ').first}'),
                  onPressed: () => _openBirthdayMessaging(context, client),
                  backgroundColor: Colors.white,
                  side: BorderSide(color: Colors.pink[200]!),
                );
              }).toList(),
            ),
          ],
          
          if (upcomingBirthdays.isNotEmpty && todayBirthdays.isEmpty) ...[
            Text(
              '📅 ${upcomingBirthdays.length} Upcoming Birthday${upcomingBirthdays.length > 1 ? 's' : ''}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.purple[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Plan ahead for ${upcomingBirthdays.map((c) => c.name.split(' ').first).join(', ')}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.purple[600],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _openBirthdayMessaging(BuildContext context, Client client) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BirthdayMessagingScreen(
          client: client,
          isToday: BirthdayAutomationService.isBirthdayToday(client),
        ),
      ),
    );
  }
}
