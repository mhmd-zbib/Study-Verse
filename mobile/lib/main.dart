import 'package:flutter/material.dart';
import 'dart:async';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'services/api_service.dart';
import 'utils/error_logger.dart';

void main() {
  // Catch all Flutter framework errors
  FlutterError.onError = (FlutterErrorDetails details) {
    ErrorLogger.logError(
      details.exception,
      stackTrace: details.stack,
      context: 'Flutter',
    );
  };

  // Catch all async errors
  runZonedGuarded(
    () => runApp(const MainApp()),
    (error, stackTrace) {
      ErrorLogger.logError(error, stackTrace: stackTrace, context: 'Async');
    },
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Study Verse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const AuthCheck(),
    );
  }
}

class AuthCheck extends StatefulWidget {
  const AuthCheck({super.key});

  @override
  State<AuthCheck> createState() => _AuthCheckState();
}

class _AuthCheckState extends State<AuthCheck> {
  final _apiService = ApiService();
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await _apiService.loadAuthToken();
    
    setState(() {
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return _apiService.isAuthenticated 
        ? const HomeScreen() 
        : const LoginScreen();
  }
}
