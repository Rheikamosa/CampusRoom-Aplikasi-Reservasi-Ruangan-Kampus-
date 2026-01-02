import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserBookingScreen extends StatefulWidget {
  const UserBookingScreen({super.key});

  @override
  State<UserBookingScreen> createState() => _UserBookingScreenState();
}

class _UserBookingScreenState extends State<UserBookingScreen> {
  final Color _primaryColor = const Color(0xFF34699A);
  int _selectedIndex = 2;

  // State untuk input
  String? _selectedRoomId;
  String? _selectedRoomName;
  DateTime? _selectedDate;
  String? _selectedTimeId;
  String? _selectedTimeRange;
  String? _selectedCourse;

  bool _isAvailable = false;
  bool _isChecking = false;

  // --- Fungsi Navigasi ---
  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);

    final routes = ['/home', '/schedule', '/booking', '/history', '/support'];
    Navigator.pushNamedAndRemoveUntil(context, routes[index], (route) => false);
  }

  // --- Fungsi Date Picker ---
  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(primary: _primaryColor),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _isAvailable = false;
      });
    }
  }

  // --- LOGIKA UTAMA: CEK KETERSEDIAAN ---
  Future<void> _checkAvailability() async {
    if (_selectedRoomId == null ||
        _selectedDate == null ||
        _selectedTimeId == null ||
        (_selectedCourse?.trim().isEmpty ?? true)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all details including Course Name"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isChecking = true);

    try {
      String dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);

      final query =
          await FirebaseFirestore.instance
              .collection('bookings')
              .where('id_room', isEqualTo: _selectedRoomId)
              .where('id_time', isEqualTo: _selectedTimeId)
              .where('tgl_booking', isEqualTo: dateStr)
              .where('status', isEqualTo: 'active')
              .get();

      setState(() {
        _isChecking = false;
        if (query.docs.isEmpty) {
          _isAvailable = true;
        } else {
          _isAvailable = false;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Room is already booked for this slot!"),
              backgroundColor: Colors.red,
            ),
          );
        }
      });
    } catch (e) {
      setState(() => _isChecking = false);
      debugPrint(e.toString());
    }
  }

  // --- LOGIKA UTAMA: BOOK NOW ---
  Future<void> _bookNow() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      String dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);

      DocumentReference docRef =
          FirebaseFirestore.instance.collection('bookings').doc();

      await docRef.set({
        'id_booking': docRef.id,
        'id_user': user?.uid ?? 'unknown_id',
        'username': user?.displayName ?? 'User',
        'id_room': _selectedRoomId,
        'nama_room': _selectedRoomName,
        'id_time': _selectedTimeId,
        'display_time': _selectedTimeRange,
        'tgl_booking': dateStr,
        'course': _selectedCourse,
        'status': 'active',
        'created_at': FieldValue.serverTimestamp(),
      });

      if (mounted) Navigator.pushNamed(context, '/booking-success');
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    String dateText =
        _selectedDate == null
            ? "Select date"
            : DateFormat('dd/MM/yyyy').format(_selectedDate!);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Book a Room",
          style: TextStyle(fontWeight: FontWeight.bold, color: _primaryColor),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text(
              "Reserve your campus room easily!",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 30),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  // --- DROPDOWN RUANGAN ---
                  _buildInputRow(
                    label: "Room",
                    inputWidget: StreamBuilder<QuerySnapshot>(
                      stream:
                          FirebaseFirestore.instance
                              .collection('rooms')
                              .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData)
                          return const LinearProgressIndicator();
                        return _buildDropdownInput(
                          hint: "Select room",
                          items:
                              snapshot.data!.docs.map((doc) {
                                final data = doc.data() as Map<String, dynamic>;
                                return {
                                  'id': doc.id,
                                  'name': data['nama_room'] ?? 'Unnamed',
                                };
                              }).toList(),
                          selectedValue: _selectedRoomId,
                          onChanged: (val) {
                            setState(() {
                              _selectedRoomId = val;
                              _selectedRoomName =
                                  snapshot.data!.docs.firstWhere(
                                    (d) => d.id == val,
                                  )['nama_room'];
                              _isAvailable = false;
                            });
                          },
                        );
                      },
                    ),
                  ),

                  // --- INPUT TANGGAL ---
                  _buildInputRow(
                    label: "Date",
                    inputWidget: _buildTapInput(
                      displayValue: dateText,
                      onTap: _selectDate,
                    ),
                  ),

                  // --- DROPDOWN WAKTU ---
                  _buildInputRow(
                    label: "Time",
                    inputWidget: StreamBuilder<QuerySnapshot>(
                      stream:
                          FirebaseFirestore.instance
                              .collection('times')
                              .orderBy('waktu_mulai')
                              .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData)
                          return const LinearProgressIndicator();
                        return _buildDropdownInput(
                          hint: "Select time",
                          items:
                              snapshot.data!.docs.map((doc) {
                                final data = doc.data() as Map<String, dynamic>;
                                String start = DateFormat('HH:mm').format(
                                  (data['waktu_mulai'] as Timestamp).toDate(),
                                );
                                String end = DateFormat('HH:mm').format(
                                  (data['waktu_selesai'] as Timestamp).toDate(),
                                );
                                return {'id': doc.id, 'name': "$start - $end"};
                              }).toList(),
                          selectedValue: _selectedTimeId,
                          onChanged: (val) {
                            setState(() {
                              _selectedTimeId = val;
                              final doc = snapshot.data!.docs.firstWhere(
                                (d) => d.id == val,
                              );
                              final data = doc.data() as Map<String, dynamic>;
                              String s = DateFormat('HH:mm').format(
                                (data['waktu_mulai'] as Timestamp).toDate(),
                              );
                              String e = DateFormat('HH:mm').format(
                                (data['waktu_selesai'] as Timestamp).toDate(),
                              );
                              _selectedTimeRange = "$s - $e";
                              _isAvailable = false;
                            });
                          },
                        );
                      },
                    ),
                  ),

                  // --- INPUT COURSE ---
                  _buildInputRow(
                    label: "Course",
                    inputWidget: _buildTextInput(
                      hint: "e.g., Data Structure",
                      onChanged:
                          (val) => setState(() {
                            _selectedCourse = val;
                            _isAvailable = false;
                          }),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Tombol Check Availability
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isChecking ? null : _checkAvailability,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child:
                    _isChecking
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                          "Check Availability",
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
              ),
            ),

            if (_isAvailable) ...[
              const SizedBox(height: 20),
              _buildSuccessBlock(),
            ],
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // --- Widget Helpers (Styling Disamakan) ---

  Widget _buildSuccessBlock() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.green, width: 2),
      ),
      child: Column(
        children: [
          const FaIcon(
            FontAwesomeIcons.circleCheck,
            color: Colors.green,
            size: 50,
          ),
          const SizedBox(height: 15),
          const Text(
            "Rooms available, you can continue your booking!",
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _bookNow,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                "Booking Now",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputRow({required String label, required Widget inputWidget}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              "$label :",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: inputWidget),
        ],
      ),
    );
  }

  Widget _buildDropdownInput({
    required String hint,
    required List<Map<String, dynamic>> items,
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
          icon: const FaIcon(
            FontAwesomeIcons.chevronDown,
            size: 16,
            color: Colors.black87,
          ),
          items:
              items
                  .map(
                    (item) => DropdownMenuItem(
                      value: item['id'] as String,
                      child: Text(item['name']),
                    ),
                  )
                  .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildTextInput({
    required String hint,
    required ValueChanged<String> onChanged,
  }) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade400),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade400),
        ),
      ),
    );
  }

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
                    displayValue == "Select date"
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

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: _selectedIndex,
      selectedItemColor: _primaryColor,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      onTap: _onItemTapped,
      items: const [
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
    );
  }
}
