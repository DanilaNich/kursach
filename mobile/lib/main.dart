import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'services/api_service.dart';

void main() {
  const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  if (apiBaseUrl.isNotEmpty) {
    ApiService.configureBaseUrl(apiBaseUrl);
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Foreign Languages',
      debugShowCheckedModeBanner: false,
      home: const LoginScreen(),
    );
  }
}
