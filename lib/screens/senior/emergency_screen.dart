import 'dart:async';
import 'package:flutter/material.dart';
import 'package:kiyo_safe_step/theme/kiyo_theme.dart';
import 'package:kiyo_safe_step/services/emergency_service.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> with SingleTickerProviderStateMixin {
  final _emergencyService = EmergencyService();
  bool _counting = false;
  int _countdown = 3;
  Timer? _timer;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  void _startSOS() {
    setState(() { _counting = true; _countdown = 3; });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown <= 1) {
        timer.cancel();
        _emergencyService.triggerSOS();
        if (mounted) {
          setState(() => _counting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('🚨 Emergency alert sent!', style: TextStyle(fontSize: 24)),
              backgroundColor: KiyoTheme.errorRed,
            ),
          );
        }
      } else {
        setState(() => _countdown--);
      }
    });
  }

  void _cancelSOS() {
    _timer?.cancel();
    setState(() { _counting = false; _countdown = 3; });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency')),
      backgroundColor: KiyoTheme.darkBlue,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_counting) ...[
                // Countdown view
                Container(
                  padding: const EdgeInsets.all(48),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: KiyoTheme.errorRed, width: 8),
                  ),
                  child: Text(
                    '$_countdown',
                    style: const TextStyle(
                      fontSize: 120, 
                      fontWeight: FontWeight.bold, 
                      color: KiyoTheme.errorRed
                    ),
                  ),
                ),
                const SizedBox(height: 48),
                const Text(
                  'Calling help in...',
                  style: TextStyle(fontSize: 32, color: KiyoTheme.softWhite, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 48),
                SizedBox(
                  width: double.infinity,
                  height: 80,
                  child: ElevatedButton(
                    onPressed: _cancelSOS,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white10,
                      side: const BorderSide(color: Colors.white24),
                    ),
                    child: const Text('CANCEL', style: TextStyle(fontSize: 28, color: Colors.white)),
                  ),
                ),
              ] else ...[
                // SOS button view
                const Text(
                  'PRESS FOR SOS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32, 
                    fontWeight: FontWeight.bold,
                    color: KiyoTheme.softWhite,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 64),
                
                ScaleTransition(
                  scale: Tween(begin: 1.0, end: 1.15).animate(
                    CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
                  ),
                  child: GestureDetector(
                    onTap: _startSOS,
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: KiyoTheme.errorRed,
                        boxShadow: [
                          BoxShadow(
                            color: KiyoTheme.errorRed.withValues(alpha: 0.4),
                            blurRadius: 40,
                            spreadRadius: 20,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'SOS',
                          style: TextStyle(
                            fontSize: 72, 
                            fontWeight: FontWeight.bold, 
                            color: Colors.white
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 64),
                const Text(
                  'A 3-second countdown will start\nbefore help is called.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, color: Colors.white60),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
