import 'dart:async';

import 'package:cityfix_design_system/cityfix_design_system.dart';

/// Firebase-ready repository contract for citizen alerts and status updates.
abstract interface class NotificationRepository {
  List<AppNotification> get currentNotifications;

  Stream<List<AppNotification>> watchNotifications();

  Future<AppNotification> addNotification(AppNotification notification);

  Future<void> markAsRead(String notificationId);

  Future<void> markAllAsRead();

  Future<void> clearNotifications();
}

/// Empty-by-default in-memory notification inbox (zero fabricated alerts).
class InMemoryNotificationRepository implements NotificationRepository {
  InMemoryNotificationRepository();

  final List<AppNotification> _items = <AppNotification>[];
  final StreamController<List<AppNotification>> _controller =
      StreamController<List<AppNotification>>.broadcast();

  @override
  List<AppNotification> get currentNotifications =>
      List<AppNotification>.unmodifiable(_items);

  @override
  Stream<List<AppNotification>> watchNotifications() => _controller.stream;

  void _emit() {
    if (!_controller.isClosed) {
      _controller.add(List<AppNotification>.unmodifiable(_items));
    }
  }

  @override
  Future<AppNotification> addNotification(AppNotification notification) async {
    _items.insert(0, notification);
    _emit();
    return notification;
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    final idx = _items.indexWhere((n) => n.id == notificationId);
    if (idx < 0 || _items[idx].isRead) return;
    _items[idx] = _items[idx].copyWith(isRead: true);
    _emit();
  }

  @override
  Future<void> markAllAsRead() async {
    var changed = false;
    for (var i = 0; i < _items.length; i++) {
      if (!_items[i].isRead) {
        _items[i] = _items[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) _emit();
  }

  @override
  Future<void> clearNotifications() async {
    _items.clear();
    _emit();
  }

  void dispose() {
    unawaited(_controller.close());
  }
}
