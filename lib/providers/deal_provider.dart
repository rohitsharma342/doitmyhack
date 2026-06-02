import 'package:flutter/material.dart';
import '../data/static_data.dart';
import '../models/deal.dart';

class DealProvider with ChangeNotifier {
  List<Deal> get deals => StaticData.deals;

  List<Deal> getFilteredDeals({
    String searchQuery = '',
    String statusFilter = 'All',
    String priorityFilter = 'All',
  }) {
    return deals.where((deal) {
      final matchesSearch = searchQuery.isEmpty ||
          deal.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          deal.contactName.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesStatus =
          statusFilter == 'All' || deal.pipelineStage == statusFilter;

      final matchesPriority =
          priorityFilter == 'All' || deal.priority == priorityFilter;

      return matchesSearch && matchesStatus && matchesPriority;
    }).toList();
  }

  Future<void> addDeal(Deal deal) async {
    await Future.delayed(const Duration(milliseconds: 500));
    StaticData.deals.add(deal);
    notifyListeners();
  }

  Future<void> updateDeal(Deal deal) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = StaticData.deals.indexWhere((d) => d.id == deal.id);
    if (index != -1) {
      StaticData.deals[index] = deal;
      notifyListeners();
    }
  }

  Future<void> deleteDeal(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    StaticData.deals.removeWhere((d) => d.id == id);
    notifyListeners();
  }
}