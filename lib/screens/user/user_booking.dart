import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

class UserBookingScreen extends StatefulWidget {
  const UserBookingScreen({super.key});

  @override
  State<UserBookingScreen> createState() => _UserBookingScreenState();
}

class _UserBookingScreenState extends State<UserBookingScreen> {
  // Warna utama (Biru)
  final Color _primaryColor = const Color(0xFF34699A);

  // State untuk BottomNavigationBar (indeks 'Booking' adalah 2)
  int _selectedIndex = 2;

  // State untuk input
  String? _selectedRoom;
  DateTime? _selectedDate;
  String? _selectedTimeRange; // Menampung range waktu
  // 🔄 Diubah: _selectedPurpose diganti menjadi _selectedCourse
  String? _selectedCourse; // --- [DITAMBAH] ---
  // String? _selectedPurpose; // --- [DIHAPUS] ---

  // 🌟 BARU: State untuk mengontrol visibilitas blok ketersediaan
  bool _isAvailable = false;

  // Data placeholder untuk dropdown Room
  final List<String> _rooms = [
    'Lab. IoT',
    'Lab. Computer',
    'Lab. Networking',
    'Lab. Language',
  ];

  // DATA UNTUK TIME RANGE
  final List<String> _times = [
    '07.00 - 09.30 WIB',
    '09.30 - 11.10 WIB',
    '11.10 - 12.50 WIB',
    '12.50 - 14.30 WIB',
  ];

  // --- Fungsi Navigasi (TETAP) ---
  void _onItemTapped(int index) {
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
        break; // Sudah di halaman Booking
      // TODO: Tambahkan case 3 (/history) dan case 4 (/support)
    }
  }

  // --- Fungsi Date Picker (TETAP) ---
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
        _isAvailable = false; // Reset ketersediaan saat tanggal berubah
      });
    }
  }

  // --- Fungsi untuk Cek Ketersediaan (DIPERBARUI untuk cek teks course) ---
  void _checkAvailability() {
    // Memastikan semua field terisi, termasuk _selectedCourse (teks)
    if (_selectedRoom == null ||
        _selectedDate == null ||
        _selectedTimeRange == null ||
        (_selectedCourse == null || _selectedCourse!.trim().isEmpty)) {
      // Cek jika teks Course kosong // --- [DITAMBAH] ---
      // (_selectedPurpose == null || _selectedPurpose!.trim().isEmpty)) { // Cek jika teks Purpose kosong // --- [DIHAPUS] ---
      // Tampilkan pesan error jika ada input yang kosong
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please fill all booking details and course name.",
          ), // --- [DITAMBAH] ---
          // content: Text("Please fill all booking details and purpose."), // --- [DIHAPUS] ---
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _isAvailable = false; // Pastikan status ketersediaan direset
      });
      return; // Hentikan fungsi jika ada input yang kosong
    }

    // Mensimulasikan pengecekan ketersediaan yang berhasil
    setState(() {
      _isAvailable = true; // Set menjadi true agar blok ketersediaan muncul
    });
  }

  // --- Fungsi untuk Proses Booking (BARU) ---
  void _bookNow() {
    Navigator.pushNamed(context, '/booking-success');
  }

  // Helper Widget untuk Baris Input (TETAP)
  Widget _buildInputRow({required String label, required Widget inputWidget}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 80, // Lebar tetap untuk label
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

  // Helper Widget untuk Input Dropdown (Room & Time) (TETAP)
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
          onChanged: (String? newValue) {
            setState(() {
              onChanged(newValue); // Panggil onChanged asli
              _isAvailable = false; // Reset ketersediaan saat input berubah
            });
          },
        ),
      ),
    );
  }

  // Helper Widget untuk Input Tanggal/Waktu (TETAP)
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
                    (displayValue == "Select date" ||
                            displayValue == "Select time")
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

  // Helper Widget untuk Input Teks (Course) (SEBELUMNYA Purpose)
  Widget _buildTextInput({
    required String hint,
    required ValueChanged<String> onChanged,
    String? initialValue,
  }) {
    return TextFormField(
      initialValue: initialValue,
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
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: _primaryColor, width: 2),
        ),
      ),
      onChanged: (newValue) {
        onChanged(newValue);
        setState(() {
          _isAvailable = false; // Reset ketersediaan saat input berubah
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // String untuk menampilkan Tanggal yang dipilih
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
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Deskripsi
            const Text(
              "Reserve your campus room easily and make your activities run smoothly!",
              style: TextStyle(
                fontSize: 16,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 30),

            // --- BOOKING INPUTS ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  // Input Room (Dropdown)
                  _buildInputRow(
                    label: "Room",
                    inputWidget: _buildDropdownInput(
                      hint: "Select room",
                      items: _rooms,
                      selectedValue: _selectedRoom,
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedRoom = newValue;
                        });
                      },
                    ),
                  ),

                  // Input Date (Date Picker)
                  _buildInputRow(
                    label: "Date",
                    inputWidget: _buildTapInput(
                      displayValue: dateText,
                      onTap: _selectDate,
                    ),
                  ),

                  // Input Time (Dropdown)
                  _buildInputRow(
                    label: "Time",
                    inputWidget: _buildDropdownInput(
                      hint: "Select time",
                      items: _times,
                      selectedValue: _selectedTimeRange,
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedTimeRange = newValue;
                        });
                      },
                    ),
                  ),

                  // 🔄 Diubah: Input Course (Text Input)
                  _buildInputRow(
                    label: "Course", // --- [DITAMBAH] ---
                    // label: "Purpose", // --- [DIHAPUS] ---
                    inputWidget: _buildTextInput(
                      hint:
                          "e.g., Data Structure or Meeting with Head of Dept", // --- [DITAMBAH] ---
                      // hint: "e.g., Practicum session on Data Structure", // --- [DIHAPUS] ---
                      initialValue: _selectedCourse, // --- [DITAMBAH] ---
                      // initialValue: _selectedPurpose, // --- [DIHAPUS] ---
                      onChanged: (String newValue) {
                        setState(() {
                          _selectedCourse = newValue; // --- [DITAMBAH] ---
                          // _selectedPurpose = newValue; // --- [DIHAPUS] ---
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Tombol "Check Availability"
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _checkAvailability,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  side: BorderSide(color: Colors.blue.shade800, width: 1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  "Check Availability",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 🌟 BARU: Blok informasi ketersediaan yang muncul setelah cek
            if (_isAvailable) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color:
                      Colors
                          .grey
                          .shade200, // Warna latar belakang seperti di gambar
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: const Offset(0, 3), // Pergeseran bayangan
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const FaIcon(
                      FontAwesomeIcons.circleCheck, // Ikon centang
                      color: Colors.green,
                      size: 50,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      "Rooms available, you can continue your booking!",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Tombol "Book Now"
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _bookNow, // Fungsi untuk memproses booking
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          "Booking Now",
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ],
        ),
      ),

      // Bottom Navigation Bar (TETAP)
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
