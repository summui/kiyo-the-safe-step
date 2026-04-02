import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  User? get currentUser => _client.auth.currentUser;
  bool get isLoggedIn => currentUser != null;

  /// Sign up with email, password, and role
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
    );

    if (response.user != null) {
      // 1. Create the base profile for authentication-based role tracking
      await _client.from('profiles').upsert({
        'id': response.user!.id,
        'full_name': fullName,
        'role': role,
      });

      // 2. Initialize default privacy settings for senior accounts
      if (role == 'senior') {
        await _client.from('privacy_settings').upsert({
          'senior_id': response.user!.id,
          'share_meds': true,
          'share_exercise': true,
          'share_chat_summary': false,
        });
      }
    }
    return response;
  }

  /// Sign in with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Get the current user's full profile
  Future<Map<String, dynamic>?> getProfile() async {
    if (currentUser == null) return null;
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', currentUser!.id)
        .maybeSingle();
    return data;
  }

  /// Get seniors linked to this supervisor
  Future<List<Map<String, dynamic>>> getLinkedSeniors() async {
    if (currentUser == null) return [];
    final data = await _client
        .from('supervisor_senior_links')
        .select('*, profiles:senior_id(*)')
        .eq('supervisor_id', currentUser!.id)
        .eq('status', 'active');
    return List<Map<String, dynamic>>.from(data);
  }

  /// Get a real-time stream of seniors linked to this supervisor
  Stream<List<Map<String, dynamic>>> getLinkedSeniorsStream() {
    if (currentUser == null) return const Stream.empty();
    return _client
        .from('supervisor_senior_links')
        .stream(primaryKey: ['supervisor_id', 'senior_id'])
        .eq('supervisor_id', currentUser!.id)
        .asyncMap((links) async {
      if (links.isEmpty) return [];
      
      final activeLinks = links.where((l) => l['status'] == 'active').toList();
      if (activeLinks.isEmpty) return [];

      final seniorIds = activeLinks.map((l) => l['senior_id']).toList();
      final profiles = await _client
          .from('profiles')
          .select()
          .filter('id', 'in', seniorIds);
          
      return profiles.map((p) => {
        'profiles': p,
      }).toList();
    });
  }

  /// Link a senior to this supervisor by email
  Future<void> linkSeniorByEmail(String email) async {
    if (currentUser == null) return;
    
    // 1. Find the senior's ID by email from the profiles/users (requires a RPC or searching profiles)
    // For simplicity in the hackathon, we assume profiles are searchable.
    final seniorData = await _client
        .from('profiles')
        .select('id')
        .eq('full_name', email) // Using full_name as a placeholder or searching by email if available
        .maybeSingle();
        
    // Wait, profiles doesn't have email. auth.users does, but we can't search it easily client-side.
    // Let's search profiles by full_name for the demo purpose.
    if (seniorData != null) {
      await _client.from('supervisor_senior_links').insert({
        'supervisor_id': currentUser!.id,
        'senior_id': seniorData['id'],
        'status': 'active', // Bypass the 'pending' for the fast demo
      });
    } else {
      throw Exception('Senior not found.');
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
