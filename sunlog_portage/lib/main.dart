import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/auth_wrapper.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/home_user_screen.dart';
import 'screens/admin_dashboard.dart';
import 'screens/admin_users_screen.dart';
import 'screens/consultant/consultant_dashboard_screen.dart';
import 'screens/consultant_documents_screen.dart';
import 'screens/consultant/consultant_received_documents_screen.dart';
import 'screens/consultant/consultant_general_documents_screen.dart';
import 'screens/home_rh_screen.dart';
import 'screens/rh_general_documents_screen.dart';
import 'screens/admin_logs_screen.dart';
import 'screens/admin_document_types_screen.dart';




Future<void> main() async{
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    if (e.toString().contains('duplicate-app') || e.toString().contains('already exists')) {
    } else {
      rethrow;
    }
  }
  runApp(const MyApp());
}



class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sunlog Portage',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: MaterialColor(
          0xFF057E43, // Notre nouvelle couleur verte
          <int, Color>{
            50: Color.fromARGB(255, 5, 126, 67).withOpacity(0.1),
            100: Color.fromARGB(255, 5, 126, 67).withOpacity(0.2),
            200: Color.fromARGB(255, 5, 126, 67).withOpacity(0.3),
            300: Color.fromARGB(255, 5, 126, 67).withOpacity(0.4),
            400: Color.fromARGB(255, 5, 126, 67).withOpacity(0.5),
            500: Color.fromARGB(255, 5, 126, 67),
            600: Color.fromARGB(255, 5, 126, 67).withOpacity(0.7),
            700: Color.fromARGB(255, 5, 126, 67).withOpacity(0.8),
            800: Color.fromARGB(255, 5, 126, 67).withOpacity(0.9),
            900: Color.fromARGB(255, 5, 126, 67),
          },
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const LoginScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/forgot_password': (context) => const ForgotPasswordScreen(),
        '/home_user': (context) => const HomeUserScreen(),
        '/consultant_dashboard': (context) => const ConsultantDashboardScreen(),
        '/consultant_documents': (context) => const ConsultantDocumentsScreen(),
        '/home_admin': (context) => const AdminDashboard(),
        '/admin_users': (context) => const AdminUsersScreen(),
        '/consultant_received_documents': (context) => const ConsultantReceivedDocumentsScreen(),
        '/consultant_general_documents': (context) => const ConsultantGeneralDocumentsScreen(),
        '/auth_wrapper': (context) => const AuthWrapper(),
        '/home_rh': (context) => const HomeRHScreen(),
        '/rh_general_documents': (context) => const RHGeneralDocumentsScreen(),
        '/admin_logs': (context) => const AdminLogsScreen(),
        '/admin_document_types': (context) => const AdminDocumentTypesScreen(),
      
      },
    );
  }
}
