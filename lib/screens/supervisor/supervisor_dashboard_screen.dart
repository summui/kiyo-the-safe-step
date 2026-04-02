import 'package:flutter/material.dart';
import 'package:kiyo_safe_step/services/auth_service.dart';
import 'package:kiyo_safe_step/theme/kiyo_theme.dart';
import 'package:kiyo_safe_step/screens/auth/login_screen.dart';

class SupervisorDashboardScreen extends StatefulWidget {
  const SupervisorDashboardScreen({super.key});

  @override
  State<SupervisorDashboardScreen> createState() => _SupervisorDashboardScreenState();
}

class _SupervisorDashboardScreenState extends State<SupervisorDashboardScreen> {
  final _authService = AuthService();

  Future<void> _logout() async {
    await _authService.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  Future<void> _showLinkDialog() async {
    final emailController = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF002B57),
        title: const Text('Link a Senior', style: TextStyle(fontSize: 32, color: KiyoTheme.safetyYellow)),
        content: TextField(
          controller: emailController,
          style: const TextStyle(fontSize: 24, color: Colors.white),
          decoration: const InputDecoration(labelText: 'Senior\'s Full Name (for demo)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          ElevatedButton(
            onPressed: () async {
              try {
                await _authService.linkSeniorByEmail(emailController.text.trim());
                if (mounted) Navigator.pop(context);
              } catch (e) {
                // Show error
              }
            },
            child: const Text('LINK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Guardian Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: KiyoTheme.errorRed, size: 32),
            onPressed: _logout,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Linked Seniors', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 32)),
            const SizedBox(height: 24),
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _authService.getLinkedSeniorsStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: KiyoTheme.safetyYellow));
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: KiyoTheme.errorRed, fontSize: 20)));
                  }
                  
                  final seniors = snapshot.data ?? [];
                  
                  if (seniors.isEmpty) {
                    return const Center(
                      child: Text('No seniors linked yet.\nUse the name to connect.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 22, color: Colors.grey),
                      ),
                    );
                  }
                  
                  return ListView.builder(
                    itemCount: seniors.length,
                    itemBuilder: (context, index) {
                      final senior = seniors[index]['profiles'];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: KiyoTheme.safetyYellow,
                            child: Icon(Icons.person, color: KiyoTheme.darkBlue),
                          ),
                          title: Text(senior['full_name'] ?? 'Senior User',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          subtitle: const Text('Active monitoring ON',
                            style: TextStyle(color: KiyoTheme.successGreen, fontSize: 18),
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios, color: KiyoTheme.softWhite),
                          onTap: () {
                            // Navigate to Detail View
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 80,
              child: ElevatedButton.icon(
                onPressed: _showLinkDialog,
                icon: const Icon(Icons.add, size: 32),
                label: const Text('LINK NEW SENIOR', style: TextStyle(fontSize: 24)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
