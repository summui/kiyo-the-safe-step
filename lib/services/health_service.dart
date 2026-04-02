import 'package:supabase_flutter/supabase_flutter.dart';

class HealthService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get today's health logs for the current user
  Future<List<Map<String, dynamic>>> getTodayLogs() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day).toIso8601String();
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59).toIso8601String();

    final data = await _client
        .from('health_logs')
        .select()
        .eq('user_id', _client.auth.currentUser!.id)
        .gte('created_at', startOfDay)
        .lte('created_at', endOfDay)
        .order('created_at');
    return List<Map<String, dynamic>>.from(data);
  }

  /// Mark a log as completed (the giant "Taken" button)
  Future<void> markCompleted(String logId) async {
    await _client
        .from('health_logs')
        .update({'is_completed': true})
        .eq('id', logId);
  }

  /// Add a new health log (supervisor schedules meds/exercises)
  Future<void> addLog({
    required String userId,
    required String type,
    required String title,
  }) async {
    await _client.from('health_logs').insert({
      'user_id': userId,
      'type': type,
      'title': title,
    });
  }

  /// Get logs for a specific user (supervisor view, privacy-aware)
  Future<List<Map<String, dynamic>>> getLogsForUser(String userId) async {
    final data = await _client
        .from('health_logs')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(50);
    return List<Map<String, dynamic>>.from(data);
  }
}
