import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/mock_data_service.dart';

class NotificationProvider extends ChangeNotifier {
  final MockDataService _service = MockDataService.instance;

  late List<NotificationModel> _notifications;
  bool _notificationsEnabled = true;
  bool _messageEnabled = false;
  bool _callEnabled = true;
  bool _videoCallEnabled = false;

  bool get notificationsEnabled => _notificationsEnabled;
  bool get messageEnabled => _messageEnabled;
  bool get callEnabled => _callEnabled;
  bool get videoCallEnabled => _videoCallEnabled;

  int get unreadCount =>
      _notifications.where((n) => !n.isRead).length;

  List<NotificationModel> get todayNotifications => _notifications
      .where((n) =>
          n.timestamp.isAfter(DateTime.now().subtract(const Duration(days: 1))) &&
          n.timestamp.isBefore(DateTime.now()))
      .toList();

  List<NotificationModel> get yesterdayNotifications => _notifications
      .where((n) =>
          n.timestamp.isAfter(DateTime.now().subtract(const Duration(days: 2))) &&
          n.timestamp.isBefore(DateTime.now().subtract(const Duration(days: 1))))
      .toList();

  NotificationProvider() {
    _notifications = _service.notifications;
  }

  List<NotificationModel> get notifications => _notifications;
  bool get hasUnread => unreadCount > 0;

  void markAllAsRead() {
    markAllRead();
  }

  void markAsRead(String id) {
    _notifications = _notifications
        .map((n) => n.id == id
            ? NotificationModel(
                id: n.id,
                title: n.title,
                body: n.body,
                timestamp: n.timestamp,
                isRead: true,
                type: n.type,
              )
            : n)
        .toList();
    notifyListeners();
  }

  void markAllRead() {
    _notifications = _notifications
        .map((n) => NotificationModel(
              id: n.id,
              title: n.title,
              body: n.body,
              timestamp: n.timestamp,
              isRead: true,
              type: n.type,
            ))
        .toList();
    notifyListeners();
  }

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  void toggleMessage(bool value) {
    _messageEnabled = value;
    notifyListeners();
  }

  void toggleCall(bool value) {
    _callEnabled = value;
    notifyListeners();
  }

  void toggleVideoCall(bool value) {
    _videoCallEnabled = value;
    notifyListeners();
  }
}
