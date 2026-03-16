import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    // Start the minimum splash delay, then react to auth state
    Future.delayed(const Duration(seconds: 2), _tryNavigate);
    // Fallback: if auth never resolves in 5s, go to login
    Future.delayed(const Duration(seconds: 5), _forceNavigate);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Re-check every time AuthProvider notifies
    final auth = context.watch<AuthProvider>();
    if (auth.status != AuthStatus.unknown) {
      // Auth has resolved — navigate after minimum splash time
      Future.delayed(const Duration(milliseconds: 500), _tryNavigate);
    }
  }

  void _tryNavigate() {
    if (!mounted || _navigated) return;
    final auth = context.read<AuthProvider>();
    if (auth.status == AuthStatus.unknown) return; // still waiting
    _doNavigate(auth);
  }

  void _forceNavigate() {
    if (!mounted || _navigated) return;
    final auth = context.read<AuthProvider>();
    _doNavigate(auth);
  }

  void _doNavigate(AuthProvider auth) {
    if (!mounted || _navigated) return;
    _navigated = true;
    if (auth.status == AuthStatus.authenticated) {
      final role = auth.role;
      if (role == 'admin') {
        Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
      } else if (role == 'driver') {
        Navigator.pushReplacementNamed(context, AppRoutes.deliveryDashboard);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.shopping_bag_rounded,
                size: 60,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Bazaar2Door',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your daily needs at your doorstep',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white70,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 60),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
