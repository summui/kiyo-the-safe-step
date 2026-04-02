import 'package:flutter/material.dart';
import 'package:kiyo_safe_step/theme/kiyo_theme.dart';
import 'package:kiyo_safe_step/services/health_service.dart';
import 'package:kiyo_safe_step/services/auth_service.dart';

class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  final _healthService = HealthService();
  List<Map<String, dynamic>> _logs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    setState(() => _loading = true);
    _logs = await _healthService.getTodayLogs();
    setState(() => _loading = false);
  }

  Future<void> _markDone(String id) async {
    await _healthService.markCompleted(id);
    _loadLogs();
  }

  Future<void> _showAddDialog() async {
    final titleController = TextEditingController();
    String type = 'medicine';

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF002B57),
          title: const Text('Add Task', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: KiyoTheme.safetyYellow)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  style: const TextStyle(fontSize: 24, color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Name (e.g. Vitamins)'),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    _typeButton(setDialogState, 'medicine', '💊 Meds', type),
                    const SizedBox(width: 12),
                    _typeButton(setDialogState, 'exercise', '🚶 Walk', type),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL', style: TextStyle(fontSize: 22, color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isNotEmpty) {
                  await _healthService.addLog(
                    userId: AuthService().currentUser!.id,
                    type: type,
                    title: titleController.text,
                  );
                  if (mounted) Navigator.pop(context);
                  _loadLogs();
                }
              },
              child: const Text('SAVE'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _typeButton(StateSetter setDialogState, String value, String label, String current) {
    final isSelected = value == current;
    return Expanded(
      child: GestureDetector(
        onTap: () => setDialogState(() => current = value),
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            color: isSelected ? KiyoTheme.safetyYellow.withValues(alpha: 0.2) : Colors.transparent,
            border: Border.all(color: isSelected ? KiyoTheme.safetyYellow : Colors.grey, width: 3),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(label, style: TextStyle(fontSize: 22, color: isSelected ? KiyoTheme.safetyYellow : Colors.grey, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final completed = _logs.where((l) => l['is_completed'] == true).length;
    final total = _logs.length;

    return Scaffold(
      appBar: AppBar(title: const Text('My Health')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        backgroundColor: KiyoTheme.safetyYellow,
        icon: const Icon(Icons.add, color: KiyoTheme.darkBlue, size: 32),
        label: const Text('ADD TASK', style: TextStyle(fontSize: 22, color: KiyoTheme.darkBlue, fontWeight: FontWeight.bold)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: KiyoTheme.safetyYellow))
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Progress bar
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF002B57),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Today: $completed / $total done',
                          style: const TextStyle(fontSize: 28, color: KiyoTheme.safetyYellow, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: total > 0 ? completed / total : 0,
                            minHeight: 16,
                            backgroundColor: Colors.grey.withValues(alpha: 0.3),
                            color: KiyoTheme.successGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Log list
                  Expanded(
                    child: _logs.isEmpty
                        ? const Center(
                            child: Text('No tasks for today!', style: TextStyle(fontSize: 26, color: Colors.grey)),
                          )
                        : ListView.builder(
                            itemCount: _logs.length,
                            itemBuilder: (context, index) {
                              final log = _logs[index];
                              final isDone = log['is_completed'] == true;
                              final isMed = log['type'] == 'medicine';

                              return Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      Icon(
                                        isMed ? Icons.medication : Icons.directions_walk,
                                        size: 40,
                                        color: isDone ? KiyoTheme.successGreen : KiyoTheme.safetyYellow,
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Text(
                                          log['title'] ?? '',
                                          style: TextStyle(
                                            fontSize: 24,
                                            color: isDone ? Colors.grey : Colors.white,
                                            decoration: isDone ? TextDecoration.lineThrough : null,
                                          ),
                                        ),
                                      ),
                                      if (!isDone)
                                        SizedBox(
                                          height: 56,
                                          child: ElevatedButton(
                                            onPressed: () => _markDone(log['id']),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: KiyoTheme.successGreen,
                                            ),
                                            child: Text(
                                              isMed ? 'Taken ✓' : 'Done ✓',
                                              style: const TextStyle(fontSize: 22),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
