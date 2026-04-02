import 'package:flutter/material.dart';
import 'package:kiyo_safe_step/theme/kiyo_theme.dart';
import 'package:kiyo_safe_step/services/privacy_service.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  final _privacyService = PrivacyService();
  bool _shareMeds = true;
  bool _shareExercise = true;
  bool _shareChatSummary = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await _privacyService.getSettings();
    if (settings != null && mounted) {
      setState(() {
        _shareMeds = settings['share_meds'] ?? true;
        _shareExercise = settings['share_exercise'] ?? true;
        _shareChatSummary = settings['share_chat_summary'] ?? false;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _toggle(String field, bool value) async {
    await _privacyService.updateSetting(field, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Privacy')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: KiyoTheme.safetyYellow))
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'You control what your guardian can see.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 32),
                  _buildToggle(
                    icon: Icons.medication,
                    label: 'Share Medications',
                    value: _shareMeds,
                    onChanged: (v) {
                      setState(() => _shareMeds = v);
                      _toggle('share_meds', v);
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildToggle(
                    icon: Icons.directions_walk,
                    label: 'Share Exercise',
                    value: _shareExercise,
                    onChanged: (v) {
                      setState(() => _shareExercise = v);
                      _toggle('share_exercise', v);
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildToggle(
                    icon: Icons.chat_bubble,
                    label: 'Share Chat Summaries',
                    value: _shareChatSummary,
                    onChanged: (v) {
                      setState(() => _shareChatSummary = v);
                      _toggle('share_chat_summary', v);
                    },
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildToggle({
    required IconData icon,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Icon(icon, size: 36, color: KiyoTheme.safetyYellow),
            const SizedBox(width: 16),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 24, color: Colors.white))),
            Transform.scale(
              scale: 1.5,
              child: Switch(value: value, onChanged: onChanged),
            ),
          ],
        ),
      ),
    );
  }
}
