import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class UserLoginScreen extends StatefulWidget {
  const UserLoginScreen({super.key});

  @override
  State<UserLoginScreen> createState() => _UserLoginScreenState();
}

class _UserLoginScreenState extends State<UserLoginScreen> {
  bool _obscurePassword = true;
  // Warna utama (Biru)
  final Color _primaryColor = const Color(0xFF34699A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // 🚀 PERBAIKAN: Tambahkan AppBar untuk Tombol Kembali
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        // Properti ini secara otomatis akan menampilkan Tombol Kembali
        // karena UserLoginScreen di-push dari RoleSelectionScreen.
        automaticallyImplyLeading: true,

        // 🌟 Terapkan IconTheme untuk mewarnai tombol kembali
        iconTheme: IconThemeData(color: _primaryColor),
      ),
      // PERBAIKAN PADDING: Sesuaikan padding body karena sudah ada AppBar
      body: SingleChildScrollView(
        // Kurangi padding vertikal di bagian atas karena sudah ada AppBar
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Logo Font Awesome
            const FaIcon(
              FontAwesomeIcons.university,
              color: Color(0xFF34699A),
              size: 100,
            ),
            const SizedBox(height: 10),

            // Nama Aplikasi
            const Text(
              "CampusRoom",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF34699A),
              ),
            ),
            const SizedBox(height: 40),

            // Judul Login
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Login to Your Account",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 25),

            // Input Email
            TextField(
              decoration: InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Input Password
            TextField(
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                suffixIcon: IconButton(
                  icon: FaIcon(
                    _obscurePassword
                        ? FontAwesomeIcons.eyeSlash
                        : FontAwesomeIcons.eye,
                    size: 18,
                    color: Colors.black87,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 35),

            // Tombol Login
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  // Navigasi ke rute /home
                  Navigator.pushReplacementNamed(context, '/home');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  "Login",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 25),

            // Teks Register Now
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Don't have an account? ",
                  style: TextStyle(color: Colors.black87, fontSize: 18),
                ),
                GestureDetector(
                  onTap: () {
                    // Navigasi ke rute '/user-register'
                    Navigator.pushNamed(context, '/user-register');
                  },
                  child: Text(
                    "Register Now",
                    style: TextStyle(
                      color: _primaryColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
