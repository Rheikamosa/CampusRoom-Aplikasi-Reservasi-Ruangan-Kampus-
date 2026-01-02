import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  final Color _primaryColor = const Color(0xFF34699A);
  int _selectedIndex = 0;

  final String _illustrationPath = 'assets/images/classroom.png';

  final List<String> _userRoutes = const [
    '/home',
    '/schedule',
    '/booking',
    '/history',
    '/support',
  ];

  final List<Map<String, dynamic>> _menuItems = [
    {
      'title': 'Room Schedule',
      'icon': FontAwesomeIcons.calendarDay,
      'route': '/schedule',
    },
    {
      'title': 'Book a Room',
      'icon': FontAwesomeIcons.clipboardList,
      'route': '/booking',
    },
    {
      'title': 'Booking History',
      'icon': FontAwesomeIcons.clockRotateLeft,
      'route': '/history',
    },
    {'title': 'Support', 'icon': FontAwesomeIcons.headset, 'route': '/support'},
  ];

  void _onItemTapped(int index) {
    if (index != _selectedIndex) {
      setState(() {
        _selectedIndex = index;
      });
      Navigator.pushReplacementNamed(context, _userRoutes[index]);
    }
  }

  Widget _buildGridButton(String title, IconData icon, String route) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFE5EEF5),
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
    double imageWidth = MediaQuery.of(context).size.width * 0.25;

    // Mengambil user yang sedang aktif login
    final User? currentUser = FirebaseAuth.instance.currentUser;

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
          ),
          onPressed: () => Navigator.pushNamed(context, '/profile'),
        ),
        actions: [
          IconButton(
            icon: const FaIcon(
              FontAwesomeIcons.solidBell,
              color: Colors.black87,
              size: 20,
            ),
            onPressed: () => Navigator.pushNamed(context, '/notif'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
        children: [
          // Sapaan dinamis mengambil data dari Firestore
          FutureBuilder<DocumentSnapshot>(
            future:
                FirebaseFirestore.instance
                    .collection('users')
                    .doc(currentUser?.uid)
                    .get(),
            builder: (context, snapshot) {
              String nameToShow = "User"; // Default jika data belum tersedia

              if (snapshot.hasData && snapshot.data!.exists) {
                // Mengambil field 'username' sesuai data saat registrasi
                nameToShow = snapshot.data!.get('username') ?? "User";
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Hi $nameToShow!",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: _primaryColor,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],
              );
            },
          ),

          const SizedBox(height: 22),

          // Kartu Selamat Datang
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
                          color: _primaryColor,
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
                SizedBox(
                  width: imageWidth,
                  height: imageWidth * 0.9,
                  child: Image.asset(
                    _illustrationPath,
                    fit: BoxFit.contain,
                    // Penanganan jika gambar aset tidak ditemukan
                    errorBuilder:
                        (context, error, stackTrace) => Icon(
                          Icons.image,
                          size: imageWidth,
                          color: Colors.grey,
                        ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),

          const Text(
            "What do you need?",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 20),

          // Grid Menu Navigasi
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
