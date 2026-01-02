import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminEditRoomScreen extends StatefulWidget {
  const AdminEditRoomScreen({super.key});

  @override
  State<AdminEditRoomScreen> createState() => _AdminEditRoomScreenState();
}

class _AdminEditRoomScreenState extends State<AdminEditRoomScreen> {
  final Color _primaryColor = const Color(0xFF34699A);
  final TextEditingController _roomNameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // Referensi Firestore
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? _roomId; // Simpan ID dokumen jika mode Edit
  String _initialRoomName = '';
  String _pageTitle = 'Add Room';
  String _buttonText = 'Add Room';
  bool _isLoading = false; // Untuk indikator loading

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Argumen sekarang sebaiknya dikirim dalam bentuk Map agar membawa ID dan Nama
    final args = ModalRoute.of(context)?.settings.arguments;

    if (_initialRoomName.isEmpty && args != null) {
      if (args is Map<String, dynamic>) {
        _roomId = args['id']; // ID dari Firestore
        _initialRoomName = args['nama_room'] ?? '';
        _roomNameController.text = _initialRoomName;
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

  // 3. Logika Simpan/Update ke Firestore
  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final String roomName = _roomNameController.text.trim();

      try {
        if (_roomId != null) {
          // MODE EDIT: Update berdasarkan ID dokumen
          await _firestore.collection('rooms').doc(_roomId).update({
            'nama_room': roomName,
            // 'id_room': _roomId, // Field id_room biasanya sama dengan ID dokumen
          });
        } else {
          // MODE TAMBAH: Tambah dokumen baru
          // Firestore akan membuat ID otomatis
          DocumentReference docRef = await _firestore.collection('rooms').add({
            'nama_room': roomName,
            'id_room':
                '', // Akan diupdate setelah ID didapat atau dikelola otomatis
          });

          // Opsional: Masukkan ID dokumen ke dalam field id_room
          await docRef.update({'id_room': docRef.id});
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Room "$roomName" successfully saved.'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(
            context,
            true,
          ); // Kembali dengan nilai true untuk refresh list
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  // 4. Logika Hapus dari Firestore
  Future<void> _deleteRoom() async {
    if (_roomId == null) return;

    try {
      setState(() => _isLoading = true);
      await _firestore.collection('rooms').doc(_roomId).delete();

      if (mounted) {
        Navigator.pop(context); // Tutup Dialog
        Navigator.pop(context, 'DELETED'); // Kembali ke halaman list
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Delete failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
          _pageTitle,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _primaryColor,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          if (_roomId != null)
            IconButton(
              icon: const FaIcon(
                FontAwesomeIcons.solidTrashCan,
                size: 20,
                color: Colors.redAccent,
              ),
              onPressed: () => _showDeleteConfirmationDialog(),
            ),
        ],
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Which room would you like to ${_roomId != null ? 'edit' : 'add'}?",
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _roomNameController,
                        decoration: InputDecoration(
                          hintText: 'e.g. Lab. Multimedia',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        validator:
                            (value) =>
                                (value == null || value.trim().isEmpty)
                                    ? 'Room name cannot be empty'
                                    : null,
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _handleSubmit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            _buttonText,
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  // Dialog Konfirmasi (Disederhanakan)
  Future<void> _showDeleteConfirmationDialog() async {
    return showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Confirm Delete'),
            content: Text('Are you sure you want to delete $_initialRoomName?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: _deleteRoom,
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );
  }

  // Bottom Navigation Bar (Sama seperti sebelumnya)
  Widget _buildBottomNavBar(BuildContext context) {
    return BottomNavigationBar(
      items: const [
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
      currentIndex: 1,
      selectedItemColor: _primaryColor,
      onTap: (index) {
        if (index != 1) {
          Navigator.pushReplacementNamed(
            context,
            index == 0 ? '/admin-home' : '/admin-time',
          );
        }
      },
    );
  }
}
