import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AdminRoomScreen extends StatefulWidget {
  const AdminRoomScreen({super.key});

  @override
  State<AdminRoomScreen> createState() => _AdminRoomScreenState();
}

class _AdminRoomScreenState extends State<AdminRoomScreen> {
  final Color _primaryColor = const Color(0xFF34699A);

  // Data mock untuk daftar ruangan
  final List<String> _rooms = [
    'Lab. IoT',
    'Lab. Computer',
    'Lab. Networking',
    'Lab. Language',
  ];

  // Fungsi untuk menampilkan dialog konfirmasi penghapusan
  Future<void> _showDeleteConfirmationDialog(String roomName) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Confirmation to Delete'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[Text('Are you sure to delete $roomName?')],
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
                  _rooms.remove(roomName);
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

  // --- Fungsi yang diperbarui untuk menangani navigasi dan hasil ---

  // Fungsi untuk navigasi ke halaman edit/add dan menangani hasilnya
  Future<void> _navigateAndHandleResult({String? initialRoomName}) async {
    final result = await Navigator.pushNamed(
      context,
      '/admin-room-edit',
      arguments: initialRoomName,
    );

    if (result != null && result is String) {
      final newRoomName = result;

      setState(() {
        if (newRoomName == 'DELETED') {
          // Logika penghapusan sudah dilakukan di _showDeleteConfirmationDialog
          // (kita menggunakan setState di situ, jadi kita hanya perlu memeriksa
          // jika pengguna menekan tombol Hapus di halaman edit).
          // Namun karena kita sudah menggunakan logika hapus di dialog
          // di AdminEditRoomScreen, kita hanya perlu mengurus Add dan Edit di sini.
          return;
        } else if (initialRoomName == null) {
          // Mode ADD: Tambahkan ruangan baru
          if (!_rooms.contains(newRoomName)) {
            _rooms.add(newRoomName);
          }
        } else {
          // Mode EDIT: Ganti nama ruangan lama dengan yang baru
          final index = _rooms.indexOf(initialRoomName);
          if (index != -1) {
            _rooms[index] = newRoomName;
          }
        }
        // Catatan: Jika mode EDIT, dan nama ruangan tidak berubah,
        // maka tidak ada yang dilakukan pada _rooms.
        // Jika mode DELETE, AdminEditRoomScreen akan mengembalikan 'DELETED',
        // yang akan ditangani di logika if/else if.
      });
    }
  }

  // Widget untuk setiap item ruangan
  Widget _buildRoomItem(String roomName) {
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
              roomName,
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
                  // Navigasi ke halaman edit ruangan (mode Edit)
                  _navigateAndHandleResult(initialRoomName: roomName);
                },
              ),
              IconButton(
                icon: const FaIcon(
                  FontAwesomeIcons.solidTrashCan,
                  size: 18,
                  color: Colors.black,
                ),
                onPressed: () {
                  _showDeleteConfirmationDialog(roomName);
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
    // Daftar rute yang konsisten untuk Bottom Navigation Bar Admin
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
      currentIndex: selectedIndex, // Room adalah index 1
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
          "Room",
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
              // Navigasi ke AdminEditRoomScreen (mode Tambah)
              _navigateAndHandleResult();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child:
            _rooms.isEmpty
                ? Center(
                  child: Text(
                    "No rooms added yet.",
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                )
                : ListView.builder(
                  itemCount: _rooms.length,
                  itemBuilder: (context, index) {
                    return _buildRoomItem(_rooms[index]);
                  },
                ),
      ),
      bottomNavigationBar: _buildBottomNavBar(context, 1),
    );
  }
}
