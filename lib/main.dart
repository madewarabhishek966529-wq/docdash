import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'src/app/docdash_app.dart';
import 'src/state/appointment_provider.dart';
import 'src/state/auth_provider.dart';
import 'src/state/doctor_provider.dart';
import 'src/state/notification_provider.dart';
import 'src/state/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load `.env` optional config
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {}

  // Initialize Firebase Core safely
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint('Firebase initialization notice: $e');
  }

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
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DoctorProvider()),
        ChangeNotifierProvider(create: (_) => AppointmentProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: const DocDashApp(),
    );
  }
}
