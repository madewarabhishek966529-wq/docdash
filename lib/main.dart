import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'src/app/docdash_app.dart';
import 'src/state/appointment_provider.dart';
import 'src/state/auth_provider.dart';
import 'src/state/doctor_provider.dart';
import 'src/state/notification_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load Supabase / Google credentials from `.env` (see .env.example).
  // Using dotenv instead of hardcoded strings keeps secrets out of source
  // control and lets the same code point at different projects per-flavor.
  await dotenv.load(fileName: '.env');

  final supabaseUrl = dotenv.env['SUPABASE_URL'];
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];

  if (supabaseUrl == null ||
      supabaseUrl.isEmpty ||
      supabaseAnonKey == null ||
      supabaseAnonKey.isEmpty) {
    throw StateError(
      'Missing SUPABASE_URL / SUPABASE_ANON_KEY. Copy .env.example to .env '
      'and fill in your Supabase project credentials before running the app.',
    );
  }

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  // Surface uncaught framework errors as a log instead of a silent crash /
  // red screen with no context in release mode.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    if (kReleaseMode) {
      debugPrint('Uncaught FlutterError: ${details.exceptionAsString()}');
    }
  };

  runApp(const DocDashRoot());
}

class DocDashRoot extends StatelessWidget {
  const DocDashRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DoctorProvider()),
        ChangeNotifierProvider(create: (_) => AppointmentProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: const DocDashApp(),
    );
  }
}
