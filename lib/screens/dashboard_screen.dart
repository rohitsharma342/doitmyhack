import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/theme.dart';
import '../config/routes.dart';
import '../providers/dashboard_provider.dart';
import '../providers/contact_provider.dart';
import '../providers/task_provider.dart';
import '../providers/deal_provider.dart';
import '../data/static_data.dart';
import '../models/contact.dart';
import '../models/task.dart';
import '../models/deal.dart';
import '../widgets/contact_card.dart';
import '../widgets/task_card.dart';
import '../widgets/deal_card.dart';
import '../widgets/notification_card.dart';
import '../widgets/custom_dropdown.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        context.read<DashboardProvider>().setTabIndex(_tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showAddDialog() {
    final dashboardProvider = context.read<DashboardProvider>();
    switch (dashboardProvider.currentTabIndex) {
      case 0:
        Navigator.pushNamed(context, AppRoutes.contactDetail);
        break;
      case 1:
        Navigator.pushNamed(context, AppRoutes.taskDetail);
        break;
      case 2:
        Navigator.pushNamed(context, AppRoutes.dealDetail);
        break;
    }
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _FilterBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('DoItMyHack'),
        actions: [
          Consumer<DashboardProvider>(
            builder: (context, provider, child) {
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () {
                      _tabController.animateTo(3);
                    },
                  ),
                  if (provider.unreadNotificationCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppTheme.errorColor,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          provider.unreadNotificationCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.userProfile);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      context.read<DashboardProvider>().setSearchQuery(value);
                    },
                    style: const TextStyle(color: AppTheme.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppTheme.textSecondary,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.clear,
                                color: AppTheme.textSecondary,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                context
                                    .read<DashboardProvider>()
                                    .setSearchQuery('');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.cardColor),
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.filter_list,
                      color: AppTheme.textSecondary,
                    ),
                    onPressed: _showFilterBottomSheet,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn().slideY(begin: -0.2),
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(icon: Icon(Icons.people), text: 'Contacts'),
              Tab(icon: Icon(Icons.task_alt), text: 'Tasks'),
              Tab(icon: Icon(Icons.handshake), text: 'Deals'),
              Tab(icon: Icon(Icons.notifications), text: 'Alerts'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _ContactsTab(),
                _TasksTab(),
                _DealsTab(),
                _NotificationsTab(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: Consumer<DashboardProvider>(
        builder: (context, provider, child) {
          if (provider.currentTabIndex == 3) return const SizedBox.shrink();
          return FloatingActionButton(
            onPressed: _showAddDialog,
            child: const Icon(Icons.add),
          )
              .animate()
              .scale(duration: const Duration(milliseconds: 300));
        },
      ),
    );
  }
}

class _ContactsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer2<DashboardProvider, ContactProvider>(
      builder: (context, dashboardProvider, contactProvider, child) {
        final contacts = contactProvider.getFilteredContacts(
          searchQuery: dashboardProvider.searchQuery,
          statusFilter: dashboardProvider.statusFilter,
          priorityFilter: dashboardProvider.priorityFilter,
        );

        if (contacts.isEmpty) {
          return _EmptyState(
            icon: Icons.people_outline,
            message: 'No contacts found',
            subMessage: 'Add a new contact to get started',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 80),
          itemCount: contacts.length,
          itemBuilder: (context, index) {
            return ContactCard(
              contact: contacts[index],
              onTap: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.contactDetail,
                  arguments: contacts[index],
                );
              },
            )
                .animate()
                .fadeIn(delay: Duration(milliseconds: index * 50))
                .slideX(begin: 0.1);
          },
        );
      },
    );
  }
}

class _TasksTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer2<DashboardProvider, TaskProvider>(
      builder: (context, dashboardProvider, taskProvider, child) {
        final tasks = taskProvider.getFilteredTasks(
          searchQuery: dashboardProvider.searchQuery,
          statusFilter: dashboardProvider.statusFilter,
          priorityFilter: dashboardProvider.priorityFilter,
        );

        if (tasks.isEmpty) {
          return _EmptyState(
            icon: Icons.task_alt,
            message: 'No tasks found',
            subMessage: 'Create a new task to stay organized',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 80),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            return TaskCard(
              task: tasks[index],
              onTap: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.taskDetail,
                  arguments: tasks[index],
                );
              },
            )
                .animate()
                .fadeIn(delay: Duration(milliseconds: index * 50))
                .slideX(begin: 0.1);
          },
        );
      },
    );
  }
}

class _DealsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer2<DashboardProvider, DealProvider>(
      builder: (context, dashboardProvider, dealProvider, child) {
        final deals = dealProvider.getFilteredDeals(
          searchQuery: dashboardProvider.searchQuery,
          statusFilter: dashboardProvider.statusFilter,
          priorityFilter: dashboardProvider.priorityFilter,
        );

        if (deals.isEmpty) {
          return _EmptyState(
            icon: Icons.handshake_outlined,
            message: 'No deals found',
            subMessage: 'Start tracking your sales pipeline',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 80),
          itemCount: deals.length,
          itemBuilder: (context, index) {
            return DealCard(
              deal: deals[index],
              onTap: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.dealDetail,
                  arguments: deals[index],
                );
              },
            )
                .animate()
                .fadeIn(delay: Duration(milliseconds: index * 50))
                .slideX(begin: 0.1);
          },
        );
      },
    );
  }
}

class _NotificationsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, provider, child) {
        final notifications = provider.notifications;

        if (notifications.isEmpty) {
          return _EmptyState(
            icon: Icons.notifications_none,
            message: 'No notifications',
            subMessage: 'You are all caught up!',
          );
        }

        return Column(
          children: [
            if (provider.unreadNotificationCount > 0)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: provider.markAllNotificationsAsRead,
                      child: const Text('Mark all as read'),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 80),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  return NotificationCard(
                    notification: notifications[index],
                    onTap: () {
                      provider
                          .markNotificationAsRead(notifications[index].id);
                    },
                  )
                      .animate()
                      .fadeIn(delay: Duration(milliseconds: index * 50))
                      .slideX(begin: 0.1);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String subMessage;

  const _EmptyState({
    required this.icon,
    required this.message,
    required this.subMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80,
            color: AppTheme.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subMessage,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9));
  }
}

class _FilterBottomSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Filters',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      provider.clearFilters();
                      Navigator.pop(context);
                    },
                    child: const Text('Clear All'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              CustomDropdown(
                label: 'Status',
                value: provider.statusFilter,
                items: ['All', ...StaticData.contactStatuses],
                onChanged: (value) {
                  if (value != null) provider.setStatusFilter(value);
                },
              ),
              const SizedBox(height: 16),
              CustomDropdown(
                label: 'Priority',
                value: provider.priorityFilter,
                items: ['All', ...StaticData.priorities],
                onChanged: (value) {
                  if (value != null) provider.setPriorityFilter(value);
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Apply Filters'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}