import 'package:flutter/material.dart';
import '../data/static_data.dart';
import '../models/notification.dart';

class DashboardProvider with ChangeNotifier {
  int _currentTabIndex = 0;
  String _searchQuery = '';
  String _statusFilter = 'All';
  String _priorityFilter = 'All';
  String _dateFilter = 'All';

  int get currentTabIndex => _currentTabIndex;
  String get searchQuery => _searchQuery;
  String get statusFilter => _statusFilter;
  String get priorityFilter => _priorityFilter;
  String get dateFilter => _dateFilter;

  List<AppNotification> get notifications => StaticData.notifications;
  int get unreadNotificationCount =>
      notifications.where((n) => !n.isRead).length;

  void setTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(String status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setPriorityFilter(String priority) {
    _priorityFilter = priority;
    notifyListeners();
  }

  void setDateFilter(String date) {
    _dateFilter = date;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _statusFilter = 'All';
    _priorityFilter = 'All';
    _dateFilter = 'All';
    notifyListeners();
  }

  void markNotificationAsRead(String id) {
    final index = StaticData.notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      StaticData.notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void markAllNotificationsAsRead() {
    for (var notification in StaticData.notifications) {
      notification.isRead = true;
    }
    notifyListeners();
  }
}