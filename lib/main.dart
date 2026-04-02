import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kiyo_safe_step/theme/kiyo_theme.dart';
import 'package:kiyo_safe_step/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from .env.local (bundled as a Flutter asset)
  await dotenv.load(fileName: '.env.local');

  final supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  assert(supabaseUrl.isNotEmpty, 'SUPABASE_URL is missing from .env.local');
  assert(supabaseAnonKey.isNotEmpty, 'SUPABASE_ANON_KEY is missing from .env.local');

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  runApp(const KiyoApp());
}

final supabase = Supabase.instance.client;

class KiyoApp extends StatelessWidget {
  const KiyoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kiyo: The Safe Step',
      debugShowCheckedModeBanner: false,
      theme: KiyoTheme.theme,
      builder: (context, child) {
        return Container(
          color: KiyoTheme.darkBlue, // Ensure the page fill the entire background
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500), // Standard mobile width
              child: child!,
            ),
          ),
        );
      },
      home: const SplashScreen(),
    );
  }
}
