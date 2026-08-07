import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../state/theme_provider.dart';
import 'router.dart';

class DocDashApp extends StatefulWidget {
  const DocDashApp({super.key});

  @override
  State<DocDashApp> createState() => _DocDashAppState();
}

class _DocDashAppState extends State<DocDashApp> {
  late final _router = createRouter(context);

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp.router(
      title: 'DocDash',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      routerConfig: _router,
    );
  }
}
