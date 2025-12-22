import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'models.dart';

class NotificationItem {
  final String id;
  final String type; // EBU_CREATED | EBU_UPDATED
  final String title;
  final String message;
  final String? ebuId;
  final bool isRead;
  final DateTime createdAt;

  const NotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    this.ebuId,
    required this.isRead,
    required this.createdAt,
  });

  NotificationItem copyWith({
    String? id,
    String? type,
    String? title,
    String? message,
    String? ebuId,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      ebuId: ebuId ?? this.ebuId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class NotificationsNotifier extends StateNotifier<List<NotificationItem>> {
  NotificationsNotifier() : super(const []);

  void addEbuCreated(EBU ebu, {required String clientName}) {
    final item = NotificationItem(
      id: 'noti_${DateTime.now().millisecondsSinceEpoch}',
      type: 'EBU_CREATED',
      title: 'EBU • $clientName',
      message: _buildMessage('created', ebu),
      ebuId: ebu.id,
      isRead: false,
      createdAt: DateTime.now(),
    );
    state = [item, ...state];
  }

  void addEbuUpdated(EBU ebu, {required String clientName}) {
    final item = NotificationItem(
      id: 'noti_${DateTime.now().millisecondsSinceEpoch}',
      type: 'EBU_UPDATED',
      title: 'EBU • $clientName',
      message: _buildMessage('updated', ebu),
      ebuId: ebu.id,
      isRead: false,
      createdAt: DateTime.now(),
    );
    state = [item, ...state];
  }

  void markRead(String id) {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(isRead: true) else n
    ];
  }

  void markAllRead() {
    state = [for (final n in state) n.copyWith(isRead: true)];
  }

  static String _buildMessage(String verb, EBU ebu) {
    final amount = ebu.amount;
    final amtText = amount == amount.roundToDouble()
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);
    return 'EBU $verb • ₹$amtText${ebu.product != null && ebu.product!.isNotEmpty ? ' • ${ebu.product}' : ''}${ebu.notes != null && ebu.notes!.isNotEmpty ? ' • ${ebu.notes}' : ''}';
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<NotificationItem>>((ref) {
  return NotificationsNotifier();
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final items = ref.watch(notificationsProvider);
  return items.where((n) => !n.isRead).length;
});












