import 'package:cityfix_design_system/cityfix_design_system.dart';

/// Firebase-ready repository contract for admin alert center notifications.
abstract interface class AdminNotificationRepository {
  List<AppNotification> get currentNotifications;

  Stream<List<AppNotification>> watchNotifications();

  Future<void> pushNotification(AppNotification notification);

  Future<void> markAsRead(String notificationId);

  Future<void> markAllAsRead();

  void dispose();
}
