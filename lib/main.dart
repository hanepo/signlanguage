import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/home_screen.dart';
import 'screens/lectures_screen.dart';
import 'screens/camera_translate.dart';
import 'screens/settings_screen.dart';
import 'screens/login_screen.dart';
import 'services/firebase_service.dart';

// Global flag to track Firebase initialization status
bool isFirebaseInitialized = false;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with Asia Southeast region database
  try {
    // Check if Firebase is already initialized (by FlutterFire auto-init)
    try {
      Firebase.app();
      // Already initialized
      debugPrint('✅ Firebase already initialized by FlutterFire');
      isFirebaseInitialized = true;
    } catch (_) {
      // Not initialized yet, initialize now
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: 'AIzaSyAAXjNGOBtZ1YmOWAvCBk1q_QD7R11QZWU',
          appId: '1:640393951027:android:8d3eca99a1c6ce963b7046',
          messagingSenderId: '640393951027',
          projectId: 'signlink-840fb',
          storageBucket: 'signlink-840fb.firebasestorage.app',
          databaseURL:
              'https://signlink-840fb-default-rtdb.asia-southeast1.firebasedatabase.app',
        ),
      );
      debugPrint('✅ Firebase initialized successfully');
      isFirebaseInitialized = true;
    }

    debugPrint(
        '📡 Database URL: https://signlink-840fb-default-rtdb.asia-southeast1.firebasedatabase.app');

    // Initialize database with default data (only runs once)
    await FirebaseService().initializeDefaultData();
  } catch (e) {
    debugPrint('❌ Firebase initialization failed: $e');
    isFirebaseInitialized = false;
  }

  runApp(const SignLinkApp());
}

class SignLinkApp extends StatelessWidget {
  const SignLinkApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SignLink',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF0B2B6A),
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0B2B6A),
          primary: const Color(0xFF0B2B6A),
          secondary: const Color(0xFF7366FF),
          error: const Color(0xFFFF3B30),
        ),
        textTheme: GoogleFonts.poppinsTextTheme(),
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          elevation: 0,
          backgroundColor: const Color(0xFFF8F9FA),
          iconTheme: const IconThemeData(color: Color(0xFF0B2B6A)),
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF0B2B6A),
          ),
        ),
      ),
      home: const AuthWrapper(),
      routes: {
        '/home': (context) => const MainNavigationScreen(),
        '/login': (context) => const LoginScreen(),
      },
    );
  }
}

/// Authentication Wrapper - Shows login or main app based on auth state
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // If Firebase is not initialized, go directly to login screen (with skip option)
    if (!isFirebaseInitialized) {
      return const LoginScreen();
    }

    // Firebase is initialized - use StreamBuilder for auth state
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Show loading while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF0B2B6A),
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          );
        }

        // Show login if not authenticated
        if (!snapshot.hasData) {
          return const LoginScreen();
        }

        // Show main app if authenticated
        return const MainNavigationScreen();
      },
    );
  }
}

/// Main Navigation Screen with IndexedStack
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({Key? key}) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const LecturesScreen(),
    const CameraTranslateScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  icon: Icons.home_rounded,
                  label: 'Home',
                  index: 0,
                ),
                _buildNavItem(
                  icon: Icons.school_rounded,
                  label: 'Lectures',
                  index: 1,
                ),
                _buildNavItem(
                  icon: Icons.camera_alt_rounded,
                  label: 'Translate',
                  index: 2,
                  isSpecial: true,
                ),
                _buildNavItem(
                  icon: Icons.settings_rounded,
                  label: 'Settings',
                  index: 3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    bool isSpecial = false,
  }) {
    final isSelected = _currentIndex == index;
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;

    return Semantics(
      label: '$label tab${isSelected ? ", selected" : ""}',
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? (isSpecial
                    ? const Color(0xFFFF8A2B)
                    : const Color(0xFF0B2B6A))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected
                    ? Colors.white
                    : (isSpecial
                        ? const Color(0xFFFF8A2B)
                        : const Color(0xFF7D7D86)),
                size: 26,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11 * textScaleFactor,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? Colors.white
                      : (isSpecial
                          ? const Color(0xFFFF8A2B)
                          : const Color(0xFF7D7D86)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
