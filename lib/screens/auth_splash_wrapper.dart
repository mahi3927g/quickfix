import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import 'role_selection.dart';
import 'provider_home.dart';
import 'customer_home.dart';

class AuthSplashWrapper extends StatefulWidget {
  const AuthSplashWrapper({super.key});

  @override
  State<AuthSplashWrapper> createState() => _AuthSplashWrapperState();
}

class _AuthSplashWrapperState extends State<AuthSplashWrapper> {
  final AuthService _authService = AuthService();
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    // listen for auth changes
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        _goTo(const RoleSelectionScreen());
      } else {
        _resolveRoleAndNavigate(user.uid);
      }
    });
  }

  Future<void> _resolveRoleAndNavigate(String uid) async {
    try {
      final role = await _authService.getRole(uid);

      if (!_navigated && mounted) {
        _navigated = true;

        if (role == "provider") {
          _goTo(ProviderHome());
        } else if (role == "customer") {
          _goTo(CustomerHome());
        } else {
          _goTo(const RoleSelectionScreen());
        }
      }
    } catch (e) {
      _goTo(const RoleSelectionScreen());
    }
  }

  void _goTo(Widget page) {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) {
          return FadeTransition(opacity: anim, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Simple animated splash icon
            AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              height: 90,
              width: 90,
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.home_repair_service,
                  size: 48, color: Colors.blue.shade700),
            ),
            const SizedBox(height: 25),
            const Text(
              "Loading...",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            )
          ],
        ),
      ),
    );
  }
}