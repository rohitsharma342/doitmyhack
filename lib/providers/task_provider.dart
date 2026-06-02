import 'package:flutter/material.dart';
import '../data/static_data.dart';
import '../models/task.dart';

class TaskProvider with ChangeNotifier {
  List<Task> get tasks => StaticData.tasks;

  List<Task> getFilteredTasks({
    String searchQuery = '',
    String statusFilter = 'All',
    String priorityFilter = 'All',
  }) {
    return tasks.where((task) {
      final matchesSearch = searchQuery.isEmpty ||
          task.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          task.description.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesStatus =
          statusFilter == 'All' || task.status == statusFilter;

      final matchesPriority =
          priorityFilter == 'All' || task.priority == priorityFilter;

      return matchesSearch && matchesStatus && matchesPriority;
    }).toList();
  }

  Future<void> addTask(Task task) async {
    await Future.delayed(const Duration(milliseconds: 500));
    StaticData.tasks.add(task);
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = StaticData.tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      StaticData.tasks[index] = task;
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    StaticData.tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}