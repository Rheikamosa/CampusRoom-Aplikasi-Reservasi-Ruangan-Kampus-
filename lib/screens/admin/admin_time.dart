import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AdminTimeScreen extends StatefulWidget {
  const AdminTimeScreen({super.key});

  @override
  State<AdminTimeScreen> createState() => _AdminTimeScreenState();
}

class _AdminTimeScreenState extends State<AdminTimeScreen> {
  final Color _primaryColor = const Color(0xFF34699A);

  // Data mock untuk daftar slot waktu (Format: HH:MM - HH:MM)
  final List<String> _times = [
    '08:00 - 09:40',
    '10:00 - 11:40',
    '13:00 - 14:40',
    '15:00 - 16:40',
  ];

  // Fungsi untuk menampilkan dialog konfirmasi penghapusan
  Future<void> _showDeleteConfirmationDialog(String timeSlot) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Confirmation to Delete'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Are you sure to delete time $timeSlot?'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel', style: TextStyle(color: Colors.grey[700])),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: Text(
                'Delete',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                setState(() {
                  _times.remove(timeSlot);
                });
                Navigator.of(dialogContext).pop();
                // TODO: Tambahkan logika penghapusan ke database
              },
            ),
          ],
        );
      },
    );
  }

  // Fungsi untuk navigasi ke halaman edit/add dan menangani hasilnya (sama seperti AdminRoom)
  Future<void> _navigateAndHandleResult({String? initialTimeSlot}) async {
    final result = await Navigator.pushNamed(
      context,
      '/admin-time-edit',
      arguments: initialTimeSlot,
    );

    if (result != null && result is String) {
      final newTimeSlot = result;

      setState(() {
        if (newTimeSlot == 'DELETED') {
          // Logika penghapusan di _showDeleteConfirmationDialog sudah menangani state
          return;
        } else if (initialTimeSlot == null) {
          // Mode ADD: Tambahkan slot waktu baru
          if (!_times.contains(newTimeSlot)) {
            _times.add(newTimeSlot);
            _times.sort(); // Sortir agar daftar terurut
          }
        } else {
          // Mode EDIT: Ganti slot waktu lama dengan yang baru
          final index = _times.indexOf(initialTimeSlot);
          if (index != -1) {
            _times[index] = newTimeSlot;
            _times.sort(); // Sortir setelah perubahan
          }
        }
      });
    }
  }

  // Widget untuk setiap item slot waktu
  Widget _buildTimeItem(String timeSlot) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              timeSlot,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const FaIcon(
                  FontAwesomeIcons.solidPenToSquare,
                  size: 18,
                  color: Colors.black,
                ),
                onPressed: () {
                  // Navigasi ke halaman edit slot waktu (mode Edit)
                  _navigateAndHandleResult(initialTimeSlot: timeSlot);
                },
              ),
              IconButton(
                icon: const FaIcon(
                  FontAwesomeIcons.solidTrashCan,
                  size: 18,
                  color: Colors.black,
                ),
                onPressed: () {
                  _showDeleteConfirmationDialog(timeSlot);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Widget Bottom Navigation Bar (Sama untuk semua halaman Admin)
  Widget _buildBottomNavBar(BuildContext context, int selectedIndex) {
    final List<String> adminRoutes = const [
      '/admin-home', // 0
      '/admin-room', // 1
      '/admin-time', // 2
    ];

    return BottomNavigationBar(
      items: const <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: FaIcon(FontAwesomeIcons.house, size: 20),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: FaIcon(FontAwesomeIcons.doorOpen, size: 20),
          label: 'Room',
        ),
        BottomNavigationBarItem(
          icon: FaIcon(FontAwesomeIcons.clock, size: 20),
          label: 'Time',
        ),
      ],
      currentIndex: selectedIndex, // Time adalah index 2
      selectedItemColor: _primaryColor,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        if (index != selectedIndex) {
          Navigator.pushReplacementNamed(context, adminRoutes[index]);
        }
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _times.sort(); // Pastikan data mock terurut saat inisialisasi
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
          "Time Slot",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _primaryColor,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const FaIcon(
              FontAwesomeIcons.plus,
              size: 20,
              color: Colors.black87,
            ),
            onPressed: () {
              // Navigasi ke AdminEditTimeScreen (mode Tambah)
              _navigateAndHandleResult();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child:
            _times.isEmpty
                ? Center(
                  child: Text(
                    "No time slots added yet.",
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                )
                : ListView.builder(
                  itemCount: _times.length,
                  itemBuilder: (context, index) {
                    return _buildTimeItem(_times[index]);
                  },
                ),
      ),
      bottomNavigationBar: _buildBottomNavBar(context, 2),
    );
  }
}
