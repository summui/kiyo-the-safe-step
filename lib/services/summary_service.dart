import 'dart:convert';
import 'package:kiyo_safe_step/services/kiyo_ai_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SummaryService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get the latest AI summary for the current senior
  Future<Map<String, dynamic>?> getLatestSummary() async {
    try {
      final data = await _client
          .from('daily_summaries')
          .select()
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      return data;
    } catch (_) {
      return null;
    }
  }

  /// Trigger AI to generate a daily summary based on health logs and chat history
  Future<void> generateDailySummary() async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day).toIso8601String();

    try {
      // 0. Check if summary already exists for today
      final existing = await _client
          .from('daily_summaries')
          .select()
          .eq('senior_id', user.id)
          .gte('created_at', startOfDay)
          .maybeSingle();

      if (existing != null) return;

      // 1. Fetch data for the day
      final healthLogs = await _client
          .from('health_logs')
          .select()
          .eq('user_id', user.id)
          .gte('created_at', startOfDay);

      final chatLogs = await _client
          .from('chat_history')
          .select()
          .eq('user_id', user.id)
          .eq('role', 'user')
          .gte('created_at', startOfDay);

      // 2. Prepare prompt for Gemini
      final context = {
        'health_activity': healthLogs,
        'user_conversations': chatLogs.map((c) => c['message']).toList(),
      };

      final prompt = """
      You are Kiyo, a warm and caring AI companion for seniors. 
      Based on today's activities, provide a short, encouraging 2-sentence summary (Daily Pulse).
      Also provided a health score from 1-10 (10 being most active/compliant).
      
      Activities: ${jsonEncode(context)}
      
      Respond ONLY in JSON format:
      {"content": "your summary here", "health_score": 8}
      """;

      final aiResponse = await KiyoAiService.getGeminiResponse(prompt);
      final decodedResponse = jsonDecode(aiResponse);

      // 3. Save to database
      await _client.from('daily_summaries').insert({
        'senior_id': user.id,
        'content': decodedResponse['content'],
        'health_score': decodedResponse['health_score'],
      });
    } catch (e) {
      print('Error generating summary: $e');
    }
  }

  /// Get summaries for a specific senior (supervisor view, privacy-aware via RLS)
  Future<List<Map<String, dynamic>>> getSummariesForSenior(String seniorId) async {
    final data = await _client
        .from('daily_summaries')
        .select()
        .eq('senior_id', seniorId)
        .order('created_at', ascending: false)
        .limit(7);
    return List<Map<String, dynamic>>.from(data);
  }
}

