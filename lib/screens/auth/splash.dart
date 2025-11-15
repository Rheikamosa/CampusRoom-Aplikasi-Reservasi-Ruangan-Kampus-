import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'role.dart'; // 👈 IMPORT RoleSelectionScreen yang BARU

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // Warna utama (Biru: 0xFF34699A)
  final Color _primaryColor = const Color(0xFF34699A);

  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  // Fungsi untuk navigasi setelah jeda waktu dengan transisi smooth
  void _navigateToNextScreen() async {
    // Jeda selama 3 detik
    await Future.delayed(const Duration(seconds: 3));

    // Navigasi ke Halaman Pemilihan Peran (RoleSelectionScreen)
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder:
            (context, animation, secondaryAnimation) =>
                const RoleSelectionScreen(), // Target halaman Role
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          // Menggunakan FadeTransition untuk efek memudar (fade-in)
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const FaIcon(
              FontAwesomeIcons.university,
              color: Colors.white,
              size: 100,
            ),
            const SizedBox(height: 20),
            const Text(
              "CampusRoom",
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Booking Room Made Easy",
              style: TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
