import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserRoomScheduleScreen extends StatefulWidget {
  const UserRoomScheduleScreen({super.key});

  @override
  State<UserRoomScheduleScreen> createState() => _UserRoomScheduleScreenState();
}

class _UserRoomScheduleScreenState extends State<UserRoomScheduleScreen> {
  final Color _primaryColor = const Color(0xFF34699A);
  int _selectedIndex = 1;

  DateTime? _selectedDate;
  String? _selectedRoomId; // Kita gunakan ID untuk query yang lebih akurat
  String? _selectedRoomName;

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    final routes = ['/home', '/schedule', '/booking', '/history', '/support'];
    Navigator.pushReplacementNamed(context, routes[index]);
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime(2030),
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
      setState(() => _selectedDate = picked);
    }
  }

  Widget _buildScheduleResults() {
    if (_selectedDate == null || _selectedRoomId == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Text(
            "Select a date and room to view the schedule.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    String formattedSearchDate = DateFormat(
      'yyyy-MM-dd',
    ).format(_selectedDate!);

    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance
              .collection('bookings')
              .where('id_room', isEqualTo: _selectedRoomId)
              .where('tgl_booking', isEqualTo: formattedSearchDate)
              .where('status', isEqualTo: 'active')
              .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              children: [
                const SizedBox(height: 40),
                FaIcon(
                  FontAwesomeIcons.calendarCheck,
                  size: 64,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 16),
                const Text(
                  "There are no bookings. \nThis room is available!",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var data =
                snapshot.data!.docs[index].data() as Map<String, dynamic>;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              elevation: 0,
              color: Colors.white,
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: FaIcon(
                    FontAwesomeIcons.clock,
                    color: _primaryColor,
                    size: 18,
                  ),
                ),
                title: Text(
                  data['display_time'] ?? "Waktu tidak set",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  "Booked by: ${data['username'] ?? '-'}\nCourse: ${data['course'] ?? '-'}",
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    "Booked",
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    String dateText =
        _selectedDate == null
            ? "Select Date"
            : DateFormat('dd MMM yyyy').format(_selectedDate!);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Room Schedule",
          style: TextStyle(fontWeight: FontWeight.bold, color: _primaryColor),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Make sure the room is available before booking!",
              style: TextStyle(
                fontSize: 16,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 25),

            // Bagian Filter
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  _buildInputRow(
                    label: "Date",
                    inputWidget: _buildTapInput(
                      displayValue: dateText,
                      onTap: _selectDate,
                    ),
                  ),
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
                          hint: "Select Room",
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
                            });
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            Row(
              children: [
                FaIcon(
                  FontAwesomeIcons.listCheck,
                  size: 18,
                  color: _primaryColor,
                ),
                const SizedBox(width: 10),
                const Text(
                  "Schedule Results:",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 15),

            _buildScheduleResults(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // --- Helpers (Styling Sama Dengan Booking Screen) ---

  Widget _buildInputRow({required String label, required Widget inputWidget}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              "$label : ",
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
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
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedValue,
          hint: Text(
            hint,
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          isExpanded: true,
          icon: const FaIcon(FontAwesomeIcons.chevronDown, size: 14),
          items:
              items.map((item) {
                return DropdownMenuItem<String>(
                  value: item['id'],
                  child: Text(
                    item['name'],
                    style: const TextStyle(fontSize: 14),
                  ),
                );
              }).toList(),
          onChanged: onChanged,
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
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              displayValue,
              style: TextStyle(
                fontSize: 14,
                color:
                    displayValue.contains("Search")
                        ? Colors.grey
                        : Colors.black87,
              ),
            ),
            const FaIcon(
              FontAwesomeIcons.calendarDays,
              size: 14,
              color: Colors.grey,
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
