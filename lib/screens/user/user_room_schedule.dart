// lib/screens/user/user_room_schedule.dart

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart'; // Diperlukan untuk DateFormat

// Ganti nama kelas menjadi UserRoomScheduleScreen
class UserRoomScheduleScreen extends StatefulWidget {
  const UserRoomScheduleScreen({super.key});

  @override
  // Ganti nama State menjadi _UserRoomScheduleScreenState
  State<UserRoomScheduleScreen> createState() => _UserRoomScheduleScreenState();
}

// Ganti nama State menjadi _UserRoomScheduleScreenState
class _UserRoomScheduleScreenState extends State<UserRoomScheduleScreen> {
  // Warna utama (Biru)
  final Color _primaryColor = const Color(0xFF34699A);

  // State untuk BottomNavigationBar, pastikan indeks 'Schedule' adalah 1
  int _selectedIndex = 1;

  // State untuk input
  DateTime? _selectedDate;
  String? _selectedRoom;

  // Data placeholder untuk dropdown (hanya Ruangan)
  final List<String> _rooms = [
    'Lab. IoT',
    'Lab. Computer',
    'Lab. Networking',
    'Lab. Language',
  ];

  // --- Fungsi Navigasi ---
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // Logika Navigasi:
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/home');
        break;
      case 1:
        // Sudah di halaman Schedule
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/booking');
        break;
      // TODO: Tambahkan case 3 (/history) dan case 4 (/support)
    }
  }

  // --- Fungsi Date Picker (Kalender) ---
  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: _primaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // Helper Widget untuk Baris Input (digunakan untuk Date, Room)
  Widget _buildInputRow({required String label, required Widget inputWidget}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 70, // Lebar tetap untuk label
            child: Text(
              "$label : ",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: inputWidget),
        ],
      ),
    );
  }

  // Helper Widget untuk Input Dropdown (Room)
  Widget _buildDropdownInput({
    required String hint,
    required List<String> items,
    required String? selectedValue,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedValue,
          hint: Text(hint, style: const TextStyle(color: Colors.grey)),
          isExpanded: true,
          icon: const FaIcon(FontAwesomeIcons.chevronDown, size: 16),
          iconEnabledColor: Colors.black87,
          items:
              items.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // Helper Widget untuk Input Tanggal
  Widget _buildTapInput({
    required String displayValue,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              displayValue,
              style: TextStyle(
                fontSize: 16,
                color:
                    (displayValue == "Find your date")
                        ? Colors.grey
                        : Colors.black87,
              ),
            ),
            const FaIcon(
              FontAwesomeIcons.chevronDown,
              size: 16,
              color: Colors.black87,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Format tanggal yang dipilih (misalnya: 27 Oct 2025)
    String dateText =
        _selectedDate == null
            ? "Find your date"
            : DateFormat('dd MMM yyyy').format(_selectedDate!);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Room Schedule", // Judul Schedule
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
              "Easily check which rooms are free before you book!",
              style: TextStyle(
                fontSize: 16,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 30),

            // --- FILTER INPUTS ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  // Input Tanggal
                  _buildInputRow(
                    label: "Date",
                    inputWidget: _buildTapInput(
                      displayValue: dateText,
                      onTap: _selectDate,
                    ),
                  ),

                  // Input Ruangan
                  _buildInputRow(
                    label: "Room",
                    inputWidget: _buildDropdownInput(
                      hint: "Find your room",
                      items: _rooms,
                      selectedValue: _selectedRoom,
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedRoom = newValue;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            const Center(
              child: Text(
                "The room schedule will show up here after you make a selection.",
              ),
            ),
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
