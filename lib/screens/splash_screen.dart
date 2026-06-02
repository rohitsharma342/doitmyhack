import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/theme.dart';
import '../config/routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToLogin();
  }

  Future<void> _navigateToLogin() async {
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: AppTheme.primaryColor,
                  width: 3,
                ),
              ),
              child: const Icon(
                Icons.rocket_launch,
                size: 60,
                color: AppTheme.primaryColor,
              ),
            )
                .animate()
                .scale(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.elasticOut,
                )
                .then()
                .shimmer(
                  duration: const Duration(milliseconds: 1000),
                  color: AppTheme.primaryColor.withOpacity(0.3),
                ),
            const SizedBox(height: 32),
            const Text(
              'DoItMyHack',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
                letterSpacing: 2,
              ),
            )
                .animate()
                .fadeIn(delay: const Duration(milliseconds: 300))
                .slideY(
                  begin: 0.3,
                  duration: const Duration(milliseconds: 500),
                ),
            const SizedBox(height: 8),
            const Text(
              'CRM for D2C Startups',
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.textSecondary,
                letterSpacing: 1,
              ),
            )
                .animate()
                .fadeIn(delay: const Duration(milliseconds: 500))
                .slideY(
                  begin: 0.3,
                  duration: const Duration(milliseconds: 500),
                ),
            const SizedBox(height: 60),
            SizedBox(
              width: 40,
              height: 40,
              child: const CircularProgressIndicator(
                strokeWidth: 3,
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
              )
                  .animate()
                  .fadeIn(delay: const Duration(milliseconds: 800)),
            ),
            const SizedBox(height: 100),
            const Text(
              'Made With BrainBox',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            )
                .animate()
                .fadeIn(delay: const Duration(milliseconds: 1000)),
          ],
        ),
      ),
    );
  }
}