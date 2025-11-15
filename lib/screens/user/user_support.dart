// lib/screens/user/user_support.dart

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class UserSupportScreen extends StatefulWidget {
  const UserSupportScreen({super.key});

  @override
  State<UserSupportScreen> createState() => _UserSupportScreenState();
}

class _UserSupportScreenState extends State<UserSupportScreen> {
  // Warna utama (Biru)
  final Color _primaryColor = const Color(0xFF34699A);

  // State untuk BottomNavigationBar (indeks 'Support' adalah 4)
  int _selectedIndex = 4;

  // Data Simulasi FAQ (Pertanyaan dan Jawaban)
  final List<Map<String, dynamic>> _faqs = [
    {
      'question': "How do I booking a room",
      'answer': """
        1. Go to "Book a Room" menu.
        2. Select the room you want to use.
        3. Choose the date and time.
        4. Check the room availability to make sure it’s not already booked.
        5. Tap Confirm to complete your booking.
      """,
    },
    {
      'question': "How can I see the class schedule?",
      'answer': """
        1. Go to the “Room Schedule” menu.
        2. Choose the room you want to view.
        3. Select the date to see the schedule for that day.
        4. View the class displayed on the screen.
      """,
    },
    {
      'question': "Why can't I booking a room?",
      'answer': """
        1. The room is already booked for the selected time.
        2. You haven’t filled in all the required information (date, time, purpose, etc.).
        3. Your internet connection is unstable.
        4. The system is under maintenance — please try again later.
      """,
    },
    {
      'question': "Who can approve bookings?",
      'answer': """
        Once you submit your request, it will be instantly processed without waiting for admin confirmation.
        This feature helps users book rooms more quickly and efficiently.
      """,
    },
    {
      'question': "What if I have other questions?",
      'answer': """
        Please contact the admin via email at admin@admin.ac.id or via WhatsApp at 0812345678910 for further assistance.
      """,
    },
  ];

  // --- Fungsi Navigasi ---
  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;

    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/home');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/schedule');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/booking');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/history');
        break;
      case 4:
        break; // Sudah di halaman Support
    }
  }

  // Widget untuk menampilkan satu item FAQ yang bisa di-expand
  Widget _buildFaqItem(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400, width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Text(
          question,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        trailing: const FaIcon(
          FontAwesomeIcons.chevronDown,
          size: 16,
          color: Colors.black87,
        ),
        iconColor: Colors.black87,
        collapsedIconColor: Colors.black87,

        children: <Widget>[
          // Container untuk Jawaban
          Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            width: double.infinity,
            child: Text(
              answer,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
              textAlign: TextAlign.justify,
            ),
          ),
        ],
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
          "Support",
          style: TextStyle(fontWeight: FontWeight.bold, color: _primaryColor),
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Find answers to common questions!",
              style: TextStyle(
                fontSize: 16,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 30),

            // Daftar FAQ (Menggunakan ExpansionTile)
            ..._faqs
                .map(
                  (faq) => _buildFaqItem(
                    faq['question'] as String,
                    faq['answer'] as String,
                  ),
                )
                .toList(),
          ],
        ),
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
            icon: FaIcon(FontAwesomeIcons.clipboardList, size: 20),
            label: 'Booking',
          ),
          BottomNavigationBarItem(
            icon: FaIcon(FontAwesomeIcons.clockRotateLeft, size: 20),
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
