import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class UserNotifScreen extends StatelessWidget {
  const UserNotifScreen({super.key});

  final Color _primaryColor = const Color(0xFF34699A);

  // Data mock untuk Notifikasi
  final List<Map<String, String>> _notifications = const [
    {
      'title': 'Reminder!',
      'body': 'You have a class in the Lab. Computer at 09.30 - 11.10 WIB.',
      'time': '10 minutes ago',
    },
  ];

  // Widget untuk menampilkan setiap item notifikasi
  Widget _buildNotificationItem(
    BuildContext context,
    String title,
    String body,
    String time,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Colors.black, width: 1.0),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: 15,
        ),
        leading: FaIcon(
          FontAwesomeIcons.solidBell,
          color: _primaryColor,
          size: 24,
        ),
        title: Padding(
          padding: const EdgeInsets.only(bottom: 4.0),
          child: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              body,
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 5),
            Text(
              time,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        onTap: () {
          // TODO: Aksi saat notifikasi diklik
        },
      ),
    );
  }

  // Widget Bottom Navigation Bar (Sama seperti halaman lainnya)
  Widget _buildBottomNavBar(BuildContext context, int selectedIndex) {
    // Daftar rute yang konsisten untuk Bottom Navigation Bar
    final List<String> userRoutes = const [
      '/user-home', // 0
      '/user-schedule', // 1
      '/user-book-room', // 2
      '/user-book-history', // 3
      '/user-support', // 4
    ];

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
      currentIndex: selectedIndex,
      selectedItemColor: _primaryColor,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        // Navigasi menggunakan pushReplacementNamed agar tidak menumpuk
        if (index != selectedIndex) {
          Navigator.pushReplacementNamed(context, userRoutes[index]);
        }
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
          "Notification",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _primaryColor,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: const [SizedBox(width: 48)],
      ),

      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child:
            _notifications.isEmpty
                ? Center(
                  child: Text(
                    "No notifications yet.",
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                )
                : ListView.builder(
                  itemCount: _notifications.length,
                  itemBuilder: (context, index) {
                    final notif = _notifications[index];
                    return _buildNotificationItem(
                      context,
                      notif['title']!,
                      notif['body']!,
                      notif['time']!,
                    );
                  },
                ),
      ),

      // Bottom Navigation Bar - Asumsi pengguna saat ini tidak berada di rute utama BottomNav
      bottomNavigationBar: _buildBottomNavBar(context, 0),
    );
  }
}
