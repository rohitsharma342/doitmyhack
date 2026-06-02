import 'package:flutter/material.dart';
import '../data/static_data.dart';
import '../models/contact.dart';

class ContactProvider with ChangeNotifier {
  List<Contact> get contacts => StaticData.contacts;

  List<Contact> getFilteredContacts({
    String searchQuery = '',
    String statusFilter = 'All',
    String priorityFilter = 'All',
  }) {
    return contacts.where((contact) {
      final matchesSearch = searchQuery.isEmpty ||
          contact.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          contact.email.toLowerCase().contains(searchQuery.toLowerCase()) ||
          contact.company.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesStatus =
          statusFilter == 'All' || contact.status == statusFilter;

      final matchesPriority =
          priorityFilter == 'All' || contact.priority == priorityFilter;

      return matchesSearch && matchesStatus && matchesPriority;
    }).toList();
  }

  Future<void> addContact(Contact contact) async {
    await Future.delayed(const Duration(milliseconds: 500));
    StaticData.contacts.add(contact);
    notifyListeners();
  }

  Future<void> updateContact(Contact contact) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = StaticData.contacts.indexWhere((c) => c.id == contact.id);
    if (index != -1) {
      StaticData.contacts[index] = contact;
      notifyListeners();
    }
  }

  Future<void> deleteContact(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    StaticData.contacts.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  Future<void> addInteraction(String contactId, Interaction interaction) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = StaticData.contacts.indexWhere((c) => c.id == contactId);
    if (index != -1) {
      StaticData.contacts[index].interactions.insert(0, interaction);
      notifyListeners();
    }
  }
}