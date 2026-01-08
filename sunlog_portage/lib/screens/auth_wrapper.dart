import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sunlog_portage/screens/admin_dashboard.dart';
import '../services/auth_service.dart';
import 'auth/register_screen.dart';
import 'home_user_screen.dart';
import 'consultant/consultant_dashboard_screen.dart';
import 'home_rh_screen.dart';

class AuthWrapper extends StatefulWidget {
const AuthWrapper({super.key});

@override
State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
final AuthService _authService = AuthService();
bool _isLoading = true;
String? _userRole;

@override
void initState() {
super.initState();
_checkAuthState();
}

  Future<void> _checkAuthState() async {
    User? user = _authService.currentUser;
    
    if (user != null) {
      // User is signed in, get their role
      String role = await _authService.getUserRole();
      setState(() {
        _userRole = role;
        _isLoading = false;
      });
    } else {
      // User is not signed in
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasData && _userRole != null) {
          // User is logged in
          if (_userRole == 'admin') {
            return const AdminDashboard();
          } else if (_userRole == 'consultant') {
            return const ConsultantDashboardScreen();
          } else if (_userRole == 'rh') {
            return const HomeRHScreen();
          } else {
            return const HomeUserScreen();
          }
        } else {

          return const RegisterScreen();
        }
      },
    );
  }
}