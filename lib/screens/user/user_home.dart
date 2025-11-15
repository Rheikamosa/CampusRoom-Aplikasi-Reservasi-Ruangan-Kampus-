import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  // Warna utama (Biru) yang sama dengan aplikasi
  final Color _primaryColor = const Color(0xFF34699A);

  // State untuk BottomNavigationBar (Home adalah index 0)
  int _selectedIndex = 0;

  // Nama pengguna yang akan ditampilkan (contoh statis)
  final String _userName = "Rheika";

  // Path ke gambar ilustrasi (Asumsi ini adalah aset lokal)
  final String _illustrationPath = 'assets/images/classroom.png';

  // Daftar rute yang konsisten untuk Bottom Navigation Bar
  final List<String> _userRoutes = const [
    '/home', // 0
    '/schedule', // 1
    '/booking', // 2
    '/history', // 3
    '/support', // 4
  ];

  // Data untuk tombol kotak (Grid Buttons)
  // Rute sudah disesuaikan agar konsisten
  final List<Map<String, dynamic>> _menuItems = [
    {
      'title': 'Room Schedule',
      'icon': FontAwesomeIcons.calendarDay,
      'route': '/schedule', // Rute konsisten
    },
    {
      'title': 'Book a Room',
      'icon': FontAwesomeIcons.clipboardList,
      'route': '/booking', // Rute konsisten
    },
    {
      'title': 'Booking History',
      'icon': FontAwesomeIcons.clockRotateLeft,
      'route': '/history', // Rute konsisten
    },
    {
      'title': 'Support',
      'icon': FontAwesomeIcons.headset,
      'route': '/support', // Rute konsisten
    },
  ];

  void _onItemTapped(int index) {
    // Hanya lakukan navigasi jika tidak di halaman yang sama (Home)
    if (index != _selectedIndex) {
      // Update state untuk visual BottomNavigationBar
      setState(() {
        _selectedIndex = index;
      });
      // Gunakan pushReplacementNamed untuk navigasi antar Bottom Nav
      Navigator.pushReplacementNamed(context, _userRoutes[index]);
    }
  }

  // Widget untuk membuat tombol menu kotak
  Widget _buildGridButton(String title, IconData icon, String route) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          // Navigasi ke rute yang sesuai
          Navigator.pushNamed(context, route);
        },
        child: Container(
          decoration: BoxDecoration(
            color: const Color(
              0xFFE5EEF5,
            ), // Warna background card (Light Blue/Grey)
            borderRadius: BorderRadius.circular(15),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FaIcon(icon, size: 40, color: _primaryColor),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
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
    // Menghitung lebar yang tersedia untuk gambar
    double imageWidth = MediaQuery.of(context).size.width * 0.25;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Home",
          style: TextStyle(fontWeight: FontWeight.bold, color: _primaryColor),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const FaIcon(
            FontAwesomeIcons.solidUser,
            color: Colors.black87,
            size: 20,
          ), // Icon Profil
          onPressed: () {
            // Navigasi ke halaman profil
            Navigator.pushNamed(context, '/profile');
          },
        ),
        actions: [
          IconButton(
            icon: const FaIcon(
              FontAwesomeIcons.solidBell,
              color: Colors.black87,
              size: 20,
            ), // Icon Notifikasi
            onPressed: () {
              Navigator.pushNamed(context, '/notif');
            },
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
        children: [
          // Bagian Sapaan (Greeting)
          Text(
            "Hi $_userName!",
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
          const SizedBox(height: 22),

          // Bagian Welcome Card (Informational Card)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.grey.shade300, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 5,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Welcome!",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _primaryColor, // Warna utama
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "Let's Reserve Your Campus Room",
                        style: TextStyle(fontSize: 14, color: _primaryColor),
                      ),
                      Text(
                        "Make Your Class Comfortable",
                        style: TextStyle(fontSize: 14, color: _primaryColor),
                      ),
                    ],
                  ),
                ),
                // ILUSTRASI GAMBAR CLASSROOM.PNG DI SINI
                SizedBox(
                  width: imageWidth, // Ukuran lebar yang responsif
                  height: imageWidth * 0.9, // Proporsi tinggi disesuaikan
                  child: Image.asset(
                    _illustrationPath,
                    fit: BoxFit.contain, // Agar gambar pas tanpa terpotong
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),

          // Bagian Judul Menu
          const Text(
            "What do you need?",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),

          // Bagian Grid Menu (4 Tombol)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _menuItems.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 15.0,
              mainAxisSpacing: 15.0,
              childAspectRatio: 1.2,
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
          const SizedBox(height: 40),
        ],
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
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
            label: 'Booking',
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
