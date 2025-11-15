import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class UserRegisterScreen extends StatefulWidget {
  const UserRegisterScreen({super.key});

  @override
  State<UserRegisterScreen> createState() => _UserRegisterScreenState();
}

class _UserRegisterScreenState extends State<UserRegisterScreen> {
  // State untuk mengontrol visibility password (Hanya untuk field "Password" yang baru)
  bool _obscurePassword = true;

  // Warna utama
  final Color _primaryColor = const Color(0xFF34699A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        // AppBar transparan tanpa elevasi
        backgroundColor: Colors.transparent,
        elevation: 0,
        // Tombol kembali (Back Button)
        iconTheme: IconThemeData(color: _primaryColor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Logo Font Awesome
            FaIcon(
              FontAwesomeIcons.university,
              color: _primaryColor,
              size: 100,
            ),
            const SizedBox(height: 10),

            // Nama Aplikasi
            Text(
              "CampusRoom",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: _primaryColor,
              ),
            ),
            const SizedBox(height: 40),

            // Judul Register
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Register to login",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 25),

            // --- Input Fields ---

            // 1. Input Username
            _buildTextField(labelText: "Username"),
            const SizedBox(height: 20),

            // 2. Input NIM (menggantikan Phone number)
            _buildTextField(
              labelText: "NIM",
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),

            // 3. Input Study Program (menggantikan Email)
            _buildTextField(
              labelText: "Study Program",
              keyboardType: TextInputType.text, // Tetap text
            ),
            const SizedBox(height: 20),

            // 4. Input Email (menggantikan Password)
            _buildTextField(
              labelText: "Email",
              keyboardType: TextInputType.emailAddress,
              obscureText: false, // Email tidak disembunyikan
            ),
            const SizedBox(height: 20),

            // 5. Input Password (menggantikan Confirm password)
            TextField(
              obscureText: _obscurePassword,
              decoration: _buildInputDecoration(
                labelText: "Password",
                suffixIcon: _buildPasswordToggle(
                  isObscure: _obscurePassword,
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 35),

            // --- Tombol Register ---
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  // TODO: Tambahkan fungsi validasi dan registrasi di sini
                  // Navigasi: Kembali ke LoginScreen setelah (asumsi) registrasi berhasil
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  "Register",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 25),

            // --- Teks Login Now ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Already have an account? ",
                  style: TextStyle(color: Colors.black87, fontSize: 18),
                ),
                GestureDetector(
                  onTap: () {
                    // Kembali ke halaman Login
                    Navigator.pop(context);
                  },
                  child: Text(
                    "Login Now",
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

  // Helper function untuk membuat TextField yang lebih ringkas
  Widget _buildTextField({
    required String labelText,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false, // Tambahkan parameter untuk obscureText
  }) {
    return TextField(
      keyboardType: keyboardType,
      obscureText: obscureText,
      decoration: _buildInputDecoration(labelText: labelText),
    );
  }

  // Helper function untuk membuat dekorasi input
  InputDecoration _buildInputDecoration({
    required String labelText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      suffixIcon: suffixIcon,
    );
  }

  // Helper function untuk membuat tombol toggle password
  IconButton _buildPasswordToggle({
    required bool isObscure,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      icon: FaIcon(
        isObscure ? FontAwesomeIcons.eyeSlash : FontAwesomeIcons.eye,
        size: 18,
        color: Colors.black87,
      ),
      onPressed: onPressed,
    );
  }
}
