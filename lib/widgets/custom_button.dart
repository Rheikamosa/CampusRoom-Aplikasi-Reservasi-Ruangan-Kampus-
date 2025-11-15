// lib/screens/auth/role.dart

import 'package:flutter/material.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  // Warna utama (Biru)
  final Color _primaryColor = const Color(0xFF34699A);

  // Helper untuk membuat tombol peran (User/Admin)
  Widget _buildRoleButton(BuildContext context, String role, String routeName) {
    return Container(
      width: double.infinity,
      height: 55,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ElevatedButton(
        onPressed: () {
          // Navigasi ke halaman Login yang sesuai
          Navigator.pushReplacementNamed(context, routeName);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 5,
        ),
        child: Text(
          role,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo Aplikasi (Sesuai desain)
              Icon(
                Icons.account_balance, // Ikon gedung (mirip dengan desain)
                size: 100,
                color: _primaryColor,
              ),
              const SizedBox(height: 10),
              Text(
                'CampusRoom',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _primaryColor,
                ),
              ),
              const SizedBox(height: 80),

              // Teks "Login as :"
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Login as :',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Tombol Login sebagai User
              _buildRoleButton(context, "User", '/user-login'),

              // Tombol Login sebagai Admin
              _buildRoleButton(context, "Admin", '/admin-login'),
            ],
          ),
        ),
      ),
    );
  }
}
