import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/navigation/app_router.dart';
import 'core/theme/app_theme.dart';

class PointOfUApp extends StatelessWidget {
  const PointOfUApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Point Of U', // tes
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      themeMode: ThemeMode.light,
      routerConfig: AppRouter.router,
    );
  }
}
