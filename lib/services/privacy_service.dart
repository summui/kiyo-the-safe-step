import 'package:supabase_flutter/supabase_flutter.dart';

class PrivacyService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get privacy settings for the current senior
  Future<Map<String, dynamic>?> getSettings() async {
    try {
      final data = await _client
          .from('privacy_settings')
          .select()
          .eq('senior_id', _client.auth.currentUser!.id)
          .single();
      return data;
    } catch (_) {
      return null;
    }
  }

  /// Update a specific privacy toggle
  Future<void> updateSetting(String field, bool value) async {
    await _client
        .from('privacy_settings')
        .update({field: value})
        .eq('senior_id', _client.auth.currentUser!.id);
  }

  /// Check if a senior has shared a specific data type
  Future<bool> isShared(String seniorId, String field) async {
    try {
      final data = await _client
          .from('privacy_settings')
          .select(field)
          .eq('senior_id', seniorId)
          .single();
      return data[field] as bool? ?? false;
    } catch (_) {
      return false;
    }
  }
}
