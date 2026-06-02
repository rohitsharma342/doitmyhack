import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/signup_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/contact_detail_screen.dart';
import '../screens/task_detail_screen.dart';
import '../screens/deal_detail_screen.dart';
import '../screens/user_profile_screen.dart';
import '../screens/change_password_screen.dart';
import '../models/contact.dart';
import '../models/task.dart';
import '../models/deal.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String dashboard = '/dashboard';
  static const String contactDetail = '/contact-detail';
  static const String taskDetail = '/task-detail';
  static const String dealDetail = '/deal-detail';
  static const String userProfile = '/user-profile';
  static const String changePassword = '/change-password';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case signup:
        return MaterialPageRoute(builder: (_) => const SignupScreen());
      case dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      case contactDetail:
        final contact = settings.arguments as Contact?;
        return MaterialPageRoute(
          builder: (_) => ContactDetailScreen(contact: contact),
        );
      case taskDetail:
        final task = settings.arguments as Task?;
        return MaterialPageRoute(
          builder: (_) => TaskDetailScreen(task: task),
        );
      case dealDetail:
        final deal = settings.arguments as Deal?;
        return MaterialPageRoute(
          builder: (_) => DealDetailScreen(deal: deal),
        );
      case userProfile:
        return MaterialPageRoute(builder: (_) => const UserProfileScreen());
      case changePassword:
        return MaterialPageRoute(builder: (_) => const ChangePasswordScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}