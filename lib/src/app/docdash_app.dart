import 'package:flutter/material.dart';
import '../core/app_theme.dart';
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
    return MaterialApp.router(
      title: "Doctor's Point",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: _router,
    );
  }
}
