import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  final Color _primaryColor = const Color(0xFF34699A);

  // Data mock (Contoh data yang akan diganti dengan data Firebase di implementasi sebenarnya)
  final String _username = "Rheika Mosa L";
  final String _nim = "22EO10022";
  final String _studyProgram = "Informatika";
  final String _email = "rheika123@mail.go";

  // Widget untuk menampilkan field profil
  Widget _buildProfileField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label Field
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
        // Input Box (ReadOnly)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFE3F2FD), // Warna latar belakang biru muda
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.black, width: 1.0), // Border hitam
          ),
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        const SizedBox(height: 25),
      ],
    );
  }

  // Widget Bottom Navigation Bar (Sama seperti user_home)
  Widget _buildBottomNavBar(BuildContext context, int selectedIndex) {
    return BottomNavigationBar(
      items: const <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: FaIcon(FontAwesomeIcons.house, size: 20),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: FaIcon(FontAwesomeIcons.calendarDay, size: 20),
          label: 'Schedule',
        ),
        BottomNavigationBarItem(
          icon: FaIcon(FontAwesomeIcons.solidClipboard, size: 20),
          label: 'Book',
        ),
        BottomNavigationBarItem(
          icon: FaIcon(FontAwesomeIcons.history, size: 20),
          label: 'History',
        ),
        BottomNavigationBarItem(
          icon: FaIcon(FontAwesomeIcons.headset, size: 20),
          label: 'Support',
        ),
      ],
      currentIndex: selectedIndex,
      selectedItemColor: _primaryColor,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        // Mapping index ke rute User
        final List<String> userRoutes = [
          '/user-home', // 0
          '/user-schedule', // 1
          '/user-book-room', // 2
          '/user-book-history', // 3
          '/user-support', // 4
        ];

        // Gunakan pushReplacementNamed untuk navigasi antar Bottom Nav
        // Kecuali jika user menekan tombol yang sama (index 0 - Home)
        if (index != selectedIndex) {
          Navigator.pushReplacementNamed(context, userRoutes[index]);
        }
      },
    );
  }

  // Fungsi untuk menampilkan dialog konfirmasi logout
  Future<void> _showLogoutConfirmationDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // User harus menekan tombol
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Logout Confirmation'),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[Text('Are you sure you want to logout?')],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel', style: TextStyle(color: Colors.grey[700])),
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Tutup dialog
              },
            ),
            TextButton(
              child: Text(
                'Logout',
                style: TextStyle(
                  color: _primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Tutup dialog
                // Lakukan proses Logout sebenarnya
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/role', // Kembali ke halaman Role Selection
                  (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const FaIcon(
            FontAwesomeIcons.arrowLeft,
            size: 20,
            color: Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Profile",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _primaryColor,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: const [SizedBox(width: 48)],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileField("Username", _username),
            _buildProfileField("NIM", _nim),
            _buildProfileField("Study Program", _studyProgram),
            _buildProfileField("Email", _email),

            const SizedBox(height: 50),

            // Tombol Logout
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  // Tampilkan konfirmasi dialog sebelum logout
                  _showLogoutConfirmationDialog(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  "Logout",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: _buildBottomNavBar(context, 0), // Index 0 = Home
    );
  }
}
