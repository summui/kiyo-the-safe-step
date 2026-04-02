import 'package:flutter/material.dart';
import 'package:kiyo_safe_step/theme/kiyo_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kiyo_safe_step/services/auth_service.dart';
import 'package:kiyo_safe_step/screens/home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _authService = AuthService();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _role = 'senior';
  bool _loading = false;
  String? _error;

  Future<void> _signUp() async {
    setState(() { _loading = true; _error = null; });
    try {
      await _authService.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        fullName: _nameController.text.trim(),
        role: _role,
      );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    } catch (e) {
      if (e is AuthException) {
        setState(() { _error = e.message; });
      } else if (e is PostgrestException) {
        setState(() { _error = e.message; });
      } else {
        setState(() { _error = 'Registration failed: ${e.toString()}'; });
      }
    } finally {
      if (mounted) setState(() { _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              TextField(
                controller: _nameController,
                style: const TextStyle(fontSize: 24, color: Colors.white),
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(fontSize: 24, color: Colors.white),
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _passwordController,
                obscureText: true,
                style: const TextStyle(fontSize: 24, color: Colors.white),
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              const SizedBox(height: 24),
              // Role selector - oversized buttons
              Text('I am a...', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _role = 'senior'),
                      child: Container(
                        height: 80,
                        decoration: BoxDecoration(
                          color: _role == 'senior'
                              ? KiyoTheme.safetyYellow.withValues(alpha: 0.2)
                              : Colors.transparent,
                          border: Border.all(
                            color: _role == 'senior' ? KiyoTheme.safetyYellow : Colors.grey,
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text('👴 Senior',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: _role == 'senior' ? KiyoTheme.safetyYellow : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _role = 'supervisor'),
                      child: Container(
                        height: 80,
                        decoration: BoxDecoration(
                          color: _role == 'supervisor'
                              ? KiyoTheme.safetyYellow.withValues(alpha: 0.2)
                              : Colors.transparent,
                          border: Border.all(
                            color: _role == 'supervisor' ? KiyoTheme.safetyYellow : Colors.grey,
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text('🛡️ Guardian',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: _role == 'supervisor' ? KiyoTheme.safetyYellow : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: TextStyle(fontSize: 24, color: KiyoTheme.errorRed)),
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 72,
                child: ElevatedButton(
                  onPressed: _loading ? null : _signUp,
                  child: _loading
                      ? const CircularProgressIndicator(color: KiyoTheme.darkBlue)
                      : const Text('Create Account', style: TextStyle(fontSize: 26)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
