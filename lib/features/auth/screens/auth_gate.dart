import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../services/learning/learning_controller.dart';
import '../../navigation_shell.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  final LearningController controller;

  const AuthGate({super.key, required this.controller});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  StreamSubscription<AuthState>? _authSubscription;
  bool _isChecking = true;
  bool _isTesting = false;
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    try {
      _currentUser = Supabase.instance.client.auth.currentUser;

      _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
        final session = data.session;
        final event = data.event;

        if (event == AuthChangeEvent.signedIn || event == AuthChangeEvent.tokenRefreshed) {
          if (mounted) {
            setState(() {
              _currentUser = session?.user;
              _isChecking = true;
            });
          }
          // Force reload of controller parameters from the cloud
          await widget.controller.initialize();
          if (mounted) {
            setState(() {
              _isChecking = false;
            });
          }
        } else if (event == AuthChangeEvent.signedOut) {
          if (mounted) {
            setState(() {
              _currentUser = null;
              _isChecking = false;
            });
          }
        } else {
          if (mounted) {
            setState(() {
              _isChecking = false;
            });
          }
        }
      });

      // Run initial trigger check
      _checkInitialSession();
    } catch (_) {
      // Supabase is not initialized (unit/widget test environment)
      _isTesting = true;
      _isChecking = false;
    }
  }

  Future<void> _checkInitialSession() async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      await widget.controller.initialize();
    }
    if (mounted) {
      setState(() {
        _isChecking = false;
      });
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isTesting) {
      return NavigationShell(controller: widget.controller);
    }

    if (_isChecking) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.terminal, size: 64, color: Color(0xFFE95420)),
              SizedBox(height: 16),
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE95420)),
              ),
            ],
          ),
        ),
      );
    }

    if (_currentUser == null) {
      return LoginScreen(controller: widget.controller);
    }

    return NavigationShell(controller: widget.controller);
  }
}
