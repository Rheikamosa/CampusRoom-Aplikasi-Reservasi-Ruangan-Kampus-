import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // Tambahkan intl di pubspec.yaml untuk format jam

class AdminTimeScreen extends StatefulWidget {
  const AdminTimeScreen({super.key});

  @override
  State<AdminTimeScreen> createState() => _AdminTimeScreenState();
}

class _AdminTimeScreenState extends State<AdminTimeScreen> {
  final Color _primaryColor = const Color(0xFF34699A);

  // Referensi koleksi Firestore
  final CollectionReference _timesRef = FirebaseFirestore.instance.collection(
    'times',
  );

  // Fungsi untuk memformat Timestamp ke String HH:mm
  String _formatTimestamp(Timestamp timestamp) {
    return DateFormat('HH:mm').format(timestamp.toDate());
  }

  // Fungsi untuk menghapus data dari Firestore
  Future<void> _deleteTimeFromFirestore(String docId) async {
    try {
      await _timesRef.doc(docId).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Time slot successfully deleted.'),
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
    String displayTime,
  ) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Confirmation to Delete'),
          content: Text('Are you sure to delete time $displayTime?'),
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
                _deleteTimeFromFirestore(docId);
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildTimeItem(String docId, Timestamp startTs, Timestamp endTs) {
    final String startStr = _formatTimestamp(startTs);
    final String endStr = _formatTimestamp(endTs);
    final String displayTime = "$startStr - $endStr";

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
              displayTime,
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
                  // Kirim data ke halaman edit
                  Navigator.pushNamed(
                    context,
                    '/admin-time-edit',
                    arguments: {
                      'id': docId,
                      'start_str': startStr,
                      'end_str': endStr,
                    },
                  );
                },
              ),
              IconButton(
                icon: const FaIcon(
                  FontAwesomeIcons.solidTrashCan,
                  size: 18,
                  color: Colors.black,
                ),
                onPressed:
                    () => _showDeleteConfirmationDialog(docId, displayTime),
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
          // FIX: Navigasi ke admin-home
          onPressed:
              () => Navigator.pushReplacementNamed(context, '/admin-home'),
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
            onPressed: () => Navigator.pushNamed(context, '/admin-time-edit'),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Mengurutkan berdasarkan waktu mulai agar rapi di list
        stream: _timesRef.orderBy('waktu_mulai').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                "No time slots added yet.",
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(24.0),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];
              return _buildTimeItem(
                doc.id,
                doc['waktu_mulai'] as Timestamp,
                doc['waktu_selesai'] as Timestamp,
              );
            },
          );
        },
      ),
      bottomNavigationBar: _buildBottomNavBar(context, 2),
    );
  }

  Widget _buildBottomNavBar(BuildContext context, int selectedIndex) {
    final List<String> adminRoutes = const [
      '/admin-home',
      '/admin-room',
      '/admin-time',
    ];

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
      currentIndex: selectedIndex,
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
}
