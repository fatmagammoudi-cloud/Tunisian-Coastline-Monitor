import 'package:flutter/material.dart';
import '../models/coastal_site.dart';

/// Provider for managing notifications and alerts
/// Handles notification display, filtering, and management
class NotificationProvider extends ChangeNotifier {
  /// List of all notifications
  List<Alert> _notifications = [];

  /// Unread notification count
  int _unreadCount = 0;

  /// Loading state
  bool _isLoading = false;

  /// Getters for provider state
  List<Alert> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;

  /// Returns only unread notifications
  List<Alert> get unreadNotifications {
    return _notifications
        .where((notification) => !notification.isRead)
        .toList();
  }

  /// Constructor - initializes with sample notifications
  NotificationProvider() {
    _initializeSampleNotifications();
  }

  /// Initializes sample notification data
  void _initializeSampleNotifications() {
    _notifications = [
      Alert(
        id: 'notif-1',
        title: 'High Risk Alert: Mahdia Coast',
        message: 'Critical erosion detected - immediate attention required',
        severity: RiskLevel.high,
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        isRead: false,
      ),
      Alert(
        id: 'notif-2',
        title: 'Warning: Storm Surge Expected',
        message: 'Storm surge expected in the next 24 hours at Mahdia Coast',
        severity: RiskLevel.high,
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
        isRead: false,
      ),
      Alert(
        id: 'notif-3',
        title: 'Medium Risk: Sousse Coast',
        message: 'Erosion rate has increased in the past 24 hours',
        severity: RiskLevel.medium,
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        isRead: true,
      ),
      Alert(
        id: 'notif-4',
        title: 'Medium Risk: Bizerte Coast',
        message: 'Erosion rate approaching threshold',
        severity: RiskLevel.medium,
        timestamp: DateTime.now().subtract(const Duration(hours: 6)),
        isRead: true,
      ),
      Alert(
        id: 'notif-5',
        title: 'Update: Hammamet Beach',
        message: 'Regular monitoring update - conditions stable',
        severity: RiskLevel.normal,
        timestamp: DateTime.now().subtract(const Duration(hours: 12)),
        isRead: true,
      ),
    ];

    _updateUnreadCount();
    notifyListeners();
  }

  /// Updates the unread notification count
  void _updateUnreadCount() {
    _unreadCount = _notifications.where((n) => !n.isRead).length;
  }

  /// Adds a new notification
  void addNotification(Alert notification) {
    _notifications.insert(0, notification);
    _updateUnreadCount();
    notifyListeners();
  }

  /// Marks a notification as read
  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      _updateUnreadCount();
      notifyListeners();
    }
  }

  /// Marks all notifications as read
  void markAllAsRead() {
    _notifications = _notifications
        .map((n) => n.copyWith(isRead: true))
        .toList();
    _updateUnreadCount();
    notifyListeners();
  }

  /// Deletes a notification
  void deleteNotification(String notificationId) {
    _notifications.removeWhere((n) => n.id == notificationId);
    _updateUnreadCount();
    notifyListeners();
  }

  /// Clears all notifications
  void clearAllNotifications() {
    _notifications.clear();
    _updateUnreadCount();
    notifyListeners();
  }

  /// Filters notifications by severity
  List<Alert> getNotificationsBySeverity(RiskLevel severity) {
    return _notifications.where((n) => n.severity == severity).toList();
  }

  /// Gets notifications from the last N hours
  List<Alert> getRecentNotifications(int hours) {
    final cutoff = DateTime.now().subtract(Duration(hours: hours));
    return _notifications.where((n) => n.timestamp.isAfter(cutoff)).toList();
  }

  /// Simulates receiving a new notification
  Future<void> simulateNewNotification() async {
    _isLoading = true;
    notifyListeners();

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    final newNotification = Alert(
      id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
      title: 'New Alert Detected',
      message: 'A new coastal threat has been detected',
      severity: RiskLevel.values[DateTime.now().millisecond % 3],
      timestamp: DateTime.now(),
      isRead: false,
    );

    addNotification(newNotification);
    _isLoading = false;
    notifyListeners();
  }
}
