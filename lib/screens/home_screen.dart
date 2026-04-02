import 'package:flutter/material.dart';
import 'package:kiyo_safe_step/services/auth_service.dart';

import 'package:kiyo_safe_step/theme/kiyo_theme.dart';
import 'package:kiyo_safe_step/widgets/oversized_button.dart';
import 'package:kiyo_safe_step/screens/senior/health_screen.dart';
import 'package:kiyo_safe_step/screens/senior/privacy_screen.dart';
import 'package:kiyo_safe_step/screens/senior/emergency_screen.dart';
import 'package:kiyo_safe_step/screens/senior/kiyo_chat_screen.dart';
import 'package:kiyo_safe_step/widgets/daily_pulse_card.dart';
import 'package:kiyo_safe_step/screens/auth/login_screen.dart';
import 'package:kiyo_safe_step/screens/supervisor/supervisor_dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _authService = AuthService();
  String _displayName = 'Senior';
  String _role = 'senior';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final profile = await _authService.getProfile();
      if (profile != null && mounted) {
        setState(() {
          _displayName = profile['full_name']?.split(' ')[0] ?? 'User';
          _role = profile['role'] ?? 'senior';
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    await _authService.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator(color: KiyoTheme.safetyYellow)));

    if (_role == 'supervisor') {
      return const SupervisorDashboardScreen();
    }
    
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header section with Profile & Logout
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Hi, $_displayName', 
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 36)),
                        Text('Your Safe Step',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: KiyoTheme.softWhite.withValues(alpha: 0.7),
                            fontSize: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.logout, color: KiyoTheme.errorRed, size: 36),
                        onPressed: _logout,
                      ),
                      const SizedBox(width: 8),
                      const CircleAvatar(
                        radius: 32,
                        backgroundColor: Colors.white10,
                        child: Icon(Icons.person, color: KiyoTheme.softWhite, size: 40),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 32),
              
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Daily Pulse (AI Summary) Card
                      const DailyPulseCard(),
                      const SizedBox(height: 32),
                      
                      // Action Grid
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 20,
                        crossAxisSpacing: 20,
                        children: [
                          OversizedButton(
                            icon: Icons.mic,
                            label: 'Talk to\nKiyo',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const KiyoChatScreen()),
                            ),
                          ),
                          OversizedButton(
                            icon: Icons.favorite,
                            label: 'My\nHealth',
                            onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const HealthScreen())),
                          ),
                          OversizedButton(
                            icon: Icons.shield,
                            label: 'My\nPrivacy',
                            onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const PrivacyScreen())),
                          ),
                          OversizedButton(
                            icon: Icons.emergency,
                            label: 'Emergency',
                            color: KiyoTheme.errorRed,
                            onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const EmergencyScreen())),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
