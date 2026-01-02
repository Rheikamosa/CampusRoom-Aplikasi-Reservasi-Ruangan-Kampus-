import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminRoomScreen extends StatefulWidget {
  const AdminRoomScreen({super.key});

  @override
  State<AdminRoomScreen> createState() => _AdminRoomScreenState();
}

class _AdminRoomScreenState extends State<AdminRoomScreen> {
  final Color _primaryColor = const Color(0xFF34699A);
  final CollectionReference _roomsRef = FirebaseFirestore.instance.collection(
    'rooms',
  );

  Future<void> _deleteRoomFromFirestore(String docId, String roomName) async {
    try {
      await _roomsRef.doc(docId).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Room "$roomName" successfully deleted.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      debugPrint("Error deleting: $e");
    }
  }

  Future<void> _showDeleteConfirmationDialog(
    String docId,
    String roomName,
  ) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Confirmation to Delete'),
          content: Text('Are you sure you want to delete $roomName?'),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel', style: TextStyle(color: Colors.grey[700])),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            TextButton(
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                _deleteRoomFromFirestore(docId, roomName);
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // --- WIDGET ITEM RUANGAN DENGAN WARNA ICON ASLI ---
  Widget _buildRoomItem(String docId, String roomName) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.black,
          width: 1.0,
        ), // Border Hitam sesuai awal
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
                  color: Colors.black, // Kembalikan ke Hitam
                ),
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/admin-room-edit',
                    arguments: {'id': docId, 'nama_room': roomName},
                  );
                },
              ),
              IconButton(
                icon: const FaIcon(
                  FontAwesomeIcons.solidTrashCan,
                  size: 18,
                  color: Colors.black, // Kembalikan ke Hitam
                ),
                onPressed: () => _showDeleteConfirmationDialog(docId, roomName),
              ),
            ],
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
        leading: IconButton(
          icon: const FaIcon(
            FontAwesomeIcons.arrowLeft,
            size: 20,
            color: Colors.black87,
          ),
          onPressed:
              () => Navigator.pushReplacementNamed(context, '/admin-home'),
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
            onPressed: () => Navigator.pushNamed(context, '/admin-room-edit'),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _roomsRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                "No rooms added yet.",
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(24.0),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];
              return _buildRoomItem(doc.id, doc['nama_room'] ?? '');
            },
          );
        },
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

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
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        if (index == 0) Navigator.pushReplacementNamed(context, '/admin-home');
        if (index == 2) Navigator.pushReplacementNamed(context, '/admin-time');
      },
    );
  }
}
