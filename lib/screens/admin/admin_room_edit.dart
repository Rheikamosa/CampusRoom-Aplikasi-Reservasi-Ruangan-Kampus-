import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AdminEditRoomScreen extends StatefulWidget {
  const AdminEditRoomScreen({super.key});

  @override
  State<AdminEditRoomScreen> createState() => _AdminEditRoomScreenState();
}

class _AdminEditRoomScreenState extends State<AdminEditRoomScreen> {
  final Color _primaryColor = const Color(0xFF34699A);
  final TextEditingController _roomNameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String _initialRoomName = '';
  String _pageTitle = 'Add Room';
  String _buttonText = 'Add Room';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ambil argumen dari rute. Argumen ini adalah nama ruangan jika mode Edit.
    // Pastikan ini hanya dijalankan sekali setelah widget terpasang.
    if (_initialRoomName.isEmpty &&
        ModalRoute.of(context)?.settings.arguments != null) {
      final roomName = ModalRoute.of(context)?.settings.arguments as String?;

      if (roomName != null && roomName.isNotEmpty) {
        // Mode Edit
        _initialRoomName = roomName;
        _roomNameController.text = roomName;
        _pageTitle = 'Edit Room';
        _buttonText = 'Save Changes';
      }
    }
  }

  @override
  void dispose() {
    _roomNameController.dispose();
    super.dispose();
  }

  // Fungsi yang dipanggil saat tombol Add/Save ditekan
  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      final newRoomName = _roomNameController.text.trim();
      String action;

      if (_initialRoomName.isNotEmpty) {
        // Mode Edit
        action = 'updated';
        // TODO: Implementasikan logika untuk menyimpan perubahan di database
        print('Updating room: $_initialRoomName to $newRoomName');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Room "$newRoomName" successfully $action.'),
            backgroundColor: Colors.green,
          ),
        );

        // Kembalikan nama ruangan BARU
        Navigator.pop(context, newRoomName);
      } else {
        // Mode Tambah
        action = 'added';
        // TODO: Implementasikan logika untuk menambahkan ruangan baru ke database
        print('Adding new room: $newRoomName');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Room "$newRoomName" successfully $action.'),
            backgroundColor: Colors.green,
          ),
        );

        // Kembalikan nama ruangan BARU
        Navigator.pop(context, newRoomName);
      }
    }
  }

  // Widget Bottom Navigation Bar (Sama untuk semua halaman Admin: Home, Room, Time)
  Widget _buildBottomNavBar(BuildContext context) {
    // Navigasi tidak aktif di halaman edit, tapi tetap ditampilkan.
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
      currentIndex: 1, // Tetap menyorot 'Room' karena ini terkait Room
      selectedItemColor: _primaryColor,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        // Hanya pindah jika bukan index Room (1)
        if (index != 1) {
          Navigator.pushReplacementNamed(context, adminRoutes[index]);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Ketika menekan tombol kembali di AppBar atau tombol fisik/gestur,
      // kita mengembalikan null, menandakan tidak ada perubahan yang disimpan.
      onPopInvoked: (didPop) {
        if (didPop) return;
        Navigator.pop(context, null);
      },
      child: Scaffold(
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
            onPressed:
                () => Navigator.pop(context, null), // Kembali dengan hasil null
          ),
          title: Text(
            _pageTitle,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: _primaryColor,
              fontSize: 20,
            ),
          ),
          centerTitle: true,
          // Tombol Plus (+) hanya muncul di halaman AdminRoom, bukan di sini
          actions: [
            _initialRoomName
                    .isNotEmpty // Tampilkan tombol hapus jika mode Edit
                ? IconButton(
                  icon: const FaIcon(
                    FontAwesomeIcons.solidTrashCan,
                    size: 20,
                    color: Colors.black87,
                  ),
                  onPressed: () {
                    _showDeleteConfirmationDialog(_initialRoomName);
                  },
                )
                : const SizedBox.shrink(), // Kosong jika mode Add
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Which room would you like to ${_initialRoomName.isNotEmpty ? 'edit' : 'add'}?",
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _roomNameController,
                  decoration: InputDecoration(
                    hintText: 'e.g. Lab. Multimidia, Ruang Rapat A',
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 10.0,
                      horizontal: 15.0,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: const BorderSide(
                        color: Colors.black,
                        width: 1.0,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(color: _primaryColor, width: 2.0),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Room name cannot be empty';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 5,
                    ),
                    child: Text(
                      _buttonText,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _buildBottomNavBar(context),
      ),
    );
  }

  // Fungsi untuk menampilkan dialog konfirmasi penghapusan (hanya di mode Edit)
  Future<void> _showDeleteConfirmationDialog(String roomName) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Apakah Anda yakin ingin menghapus ruangan $roomName?'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: const Text(
                'Hapus',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                // TODO: Tambahkan logika penghapusan ke database
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Room "$roomName" successfully deleted.'),
                    backgroundColor: Colors.red,
                  ),
                );
                Navigator.of(dialogContext).pop(); // Tutup dialog
                Navigator.pop(
                  context,
                  'DELETED',
                ); // Mengembalikan string khusus untuk menandakan penghapusan
              },
            ),
          ],
        );
      },
    );
  }
}
