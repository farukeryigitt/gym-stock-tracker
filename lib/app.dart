// lib/app.dart

import 'package:flutter/material.dart';
import 'core/constants/app_constants.dart';
import 'navigation/app_routes.dart';
import 'theme/app_theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stock Tracker',
      theme: AppTheme.lightTheme,
      initialRoute: AppConstants.routeHome,
      onGenerateRoute: AppRoutes.generateRoute,
      debugShowCheckedModeBanner: false,
    );
  }
}
