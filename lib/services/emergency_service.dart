import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Trigger SOS: insert emergency event + call emergency number
  Future<void> triggerSOS() async {
    // 1. Insert emergency event into Supabase (triggers Realtime)
    await _client.from('emergency_events').insert({
      'senior_id': _client.auth.currentUser!.id,
      'event_type': 'ambulance',
    });

    // 2. Dial local emergency number
    final uri = Uri.parse('tel:112');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  /// Listen for emergency events in realtime (for supervisor)
  void listenForEmergencies(void Function(Map<String, dynamic>) onEvent) {
    _client
        .from('emergency_events')
        .stream(primaryKey: ['id'])
        .listen((List<Map<String, dynamic>> data) {
      if (data.isNotEmpty) {
        onEvent(data.last);
      }
    });
  }
}
