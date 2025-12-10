import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'setup_admin_screen.dart';
import 'admin_dashboard.dart';
import 'guru_dashboard.dart';
import 'kepala_sekolah_dashboard.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    // Setup animasi
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    
    _controller.forward();
    _checkAuthAndNavigate();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _checkAuthAndNavigate() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    try {
      // Check if there's any admin user
      final hasAdmin = await _authService.hasAdminUser();
      
      if (!hasAdmin) {
        // No admin exists, show setup screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const SetupAdminScreen()),
        );
        return;
      }

      // Check if user is logged in
      final currentUser = FirebaseAuth.instance.currentUser;
      
      if (currentUser == null) {
        // Not logged in, show login screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
        return;
      }

      // User is logged in, get user data and navigate to dashboard
      final userData = await _authService.getCurrentUserData();
      
      if (userData == null) {
        // User data not found, logout and show login
        await _authService.signOut();
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
        return;
      }

      // Navigate to appropriate dashboard based on role
      Widget dashboard;
      switch (userData.role) {
        case 'admin':
          dashboard = AdminDashboard(user: userData);
          break;
        case 'guru':
          dashboard = GuruDashboard(user: userData);
          break;
        case 'kepala_sekolah':
          dashboard = KepalaSekolahDashboard(user: userData);
          break;
        default:
          // Invalid role, logout
          await _authService.signOut();
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
          return;
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => dashboard),
      );
    } catch (e) {
      print('Error in splash screen: $e');
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade700,
              Colors.blue.shade500,
              Colors.purple.shade400,
            ],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 30,
                          offset: const Offset(0, 15),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.inventory_2,
                      size: 100,
                      color: Colors.blue.shade700,
                    ),
                  )
                      .animate(onPlay: (controller) => controller.repeat())
                      .shimmer(duration: 2000.ms, color: Colors.white.withOpacity(0.3)),
                  
                  const SizedBox(height: 40),
                  
                  Text(
                    'Sistem Inventaris',
                    style: GoogleFonts.poppins(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          blurRadius: 10,
                          color: Colors.black.withOpacity(0.3),
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.3, end: 0),
                  
                  const SizedBox(height: 8),
                  
                  Text(
                    'Sekolah',
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.w300,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ).animate().fadeIn(duration: 600.ms, delay: 200.ms).slideY(begin: -0.3, end: 0),
                  
                  const SizedBox(height: 60),
                  
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 3,
                    ),
                  ).animate(onPlay: (controller) => controller.repeat())
                   .rotate(duration: 2000.ms),
                  
                  const SizedBox(height: 20),
                  
                  Text(
                    'Memuat...',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ).animate(onPlay: (controller) => controller.repeat())
                   .fadeIn(duration: 800.ms)
                   .then()
                   .fadeOut(duration: 800.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
