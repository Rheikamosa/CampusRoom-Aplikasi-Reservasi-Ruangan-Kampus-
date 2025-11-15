import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final Color _primaryColor = const Color(0xFF34699A);
  int _selectedIndex = 0; // Index 0 untuk Home

  // Daftar rute Bottom Navigation Bar Admin (Hanya Home, Room, Time)
  final List<String> _adminRoutes = const [
    '/admin-home', // 0
    '/admin-room', // 1
    '/admin-time', // 2
  ];

  // Data untuk tombol manajemen kotak (Hanya Room dan Time)
  final List<Map<String, dynamic>> _menuItems = [
    {
      'title': 'Room',
      'icon': FontAwesomeIcons.doorOpen,
      'route': '/admin-room',
    },
    {'title': 'Time', 'icon': FontAwesomeIcons.clock, 'route': '/admin-time'},
  ];

  void _onItemTapped(int index) {
    if (index != _selectedIndex) {
      setState(() {
        _selectedIndex = index;
      });
      // Menggunakan pushReplacementNamed agar Bottom Nav berfungsi sebagai navigasi utama
      Navigator.pushReplacementNamed(context, _adminRoutes[index]);
    }
  }

  // Fungsi untuk menampilkan dialog konfirmasi logout
  Future<void> _showLogoutConfirmationDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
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
                // LOGIKA UTAMA: Logout dan kembali ke Role Selection
                // Menghapus semua rute admin dari stack navigasi
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/role', // Kembali ke halaman Role Selection
                  (Route<dynamic> route) =>
                      false, // Hapus semua rute sebelumnya
                );
              },
            ),
          ],
        );
      },
    );
  }

  // Widget untuk membuat tombol menu kotak
  Widget _buildGridButton(String title, IconData icon, String route) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(context, route);
        },
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFE5EEF5), // Light Blue/Grey
            borderRadius: BorderRadius.circular(15),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FaIcon(icon, size: 60, color: _primaryColor),
              const SizedBox(height: 15),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Home",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _primaryColor,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false, // Hapus tombol back default
        actions: [
          IconButton(
            icon: FaIcon(
              FontAwesomeIcons.rightFromBracket, // Icon Logout
              color: _primaryColor,
              size: 20,
            ),
            onPressed: () {
              // Tampilkan konfirmasi dialog sebelum logout
              _showLogoutConfirmationDialog(context);
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bagian Sapaan (Greeting)
            Text(
              "Hi Admin!",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: _primaryColor,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              "Good morning",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),

            // Bagian Judul Menu
            const Text(
              "What would you like to manage?",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),

            // Bagian Grid Menu (Room dan Time)
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(vertical: 10),
                itemCount: _menuItems.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 25.0,
                  mainAxisSpacing: 25.0,
                  childAspectRatio: 1.0, // Membuat kotak lebih proporsional
                ),
                itemBuilder: (context, index) {
                  final item = _menuItems[index];
                  return _buildGridButton(
                    item['title'],
                    item['icon'],
                    item['route'],
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // Bottom Navigation Bar (Hanya 3 Item: Home, Room, Time)
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: FaIcon(FontAwesomeIcons.house, size: 20),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: FaIcon(FontAwesomeIcons.doorOpen, size: 20), // Icon Room
            label: 'Room',
          ),
          BottomNavigationBarItem(
            icon: FaIcon(FontAwesomeIcons.clock, size: 20), // Icon Time
            label: 'Time',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: _primaryColor,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
      ),
    );
  }
}
