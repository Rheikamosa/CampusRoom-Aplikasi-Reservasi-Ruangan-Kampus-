import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AdminEditTimeScreen extends StatefulWidget {
  const AdminEditTimeScreen({super.key});

  @override
  State<AdminEditTimeScreen> createState() => _AdminEditTimeScreenState();
}

class _AdminEditTimeScreenState extends State<AdminEditTimeScreen> {
  final Color _primaryColor = const Color(0xFF34699A);
  final TextEditingController _startTimeController = TextEditingController();
  final TextEditingController _endTimeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String _initialTimeSlot = '';
  String _pageTitle = 'Add Time Slot';
  String _buttonText = 'Add Time Slot';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ambil argumen dari rute. Argumen ini adalah slot waktu jika mode Edit.
    if (_initialTimeSlot.isEmpty &&
        ModalRoute.of(context)?.settings.arguments != null) {
      final timeSlot = ModalRoute.of(context)?.settings.arguments as String?;

      if (timeSlot != null && timeSlot.isNotEmpty) {
        // Mode Edit
        _initialTimeSlot = timeSlot;
        // Format slot waktu yang disimpan (24-jam) harus dipisahkan
        final parts = timeSlot.split(' - ');
        if (parts.length == 2) {
          _startTimeController.text = parts[0];
          _endTimeController.text = parts[1];
        }
        _pageTitle = 'Edit Time Slot';
        _buttonText = 'Save Changes';
      }
    }
  }

  @override
  void dispose() {
    _startTimeController.dispose();
    _endTimeController.dispose();
    super.dispose();
  }

  // Fungsi utilitas untuk memilih waktu
  Future<void> _selectTime(TextEditingController controller) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      // >>> BAGIAN INI YANG DIPERBARUI: Memaksa UI TimePicker menjadi 24 jam <<<
      builder: (context, child) {
        return MediaQuery(
          // Menyalin data MediaQuery yang ada, tapi memaksa format 24 jam untuk TimePicker
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
      // showTimePicker di sini tetap mengikuti locale, tapi kita paksa hasilnya 24 jam
    );

    if (pickedTime != null) {
      // Menggunakan MaterialLocalizations untuk format 24 jam (HH:MM)
      final localizations = MaterialLocalizations.of(context);
      final formattedTime = localizations.formatTimeOfDay(
        pickedTime,
        alwaysUse24HourFormat:
            true, // Memaksa output menjadi 24 jam (misal 13:45)
      );

      // Hasil yang dimasukkan ke controller pasti berformat HH:MM
      controller.text = formattedTime;
    }
  }

  // Fungsi yang dipanggil saat tombol Add/Save ditekan
  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      // Karena formatnya HH:MM, tidak perlu trim spasi
      final startTime = _startTimeController.text;
      final endTime = _endTimeController.text;
      final newTimeSlot = '$startTime - $endTime';
      String action;

      if (_initialTimeSlot.isNotEmpty) {
        // Mode Edit
        action = 'updated';
        // TODO: Implementasikan logika untuk menyimpan perubahan di database
        print('Updating time slot: $_initialTimeSlot to $newTimeSlot');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Time Slot "$newTimeSlot" successfully $action.'),
            backgroundColor: Colors.green,
          ),
        );

        // Kembalikan slot waktu BARU
        Navigator.pop(context, newTimeSlot);
      } else {
        // Mode Tambah
        action = 'added';
        // TODO: Implementasikan logika untuk menambahkan slot waktu baru ke database
        print('Adding new time slot: $newTimeSlot');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Time Slot "$newTimeSlot" successfully $action.'),
            backgroundColor: Colors.green,
          ),
        );

        // Kembalikan slot waktu BARU
        Navigator.pop(context, newTimeSlot);
      }
    }
  }

  // Widget Bottom Navigation Bar (Sama untuk semua halaman Admin)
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
      currentIndex: 2, // Tetap menyorot 'Time' karena ini terkait Time
      selectedItemColor: _primaryColor,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        // Hanya pindah jika bukan index Time (2)
        if (index != 2) {
          Navigator.pushReplacementNamed(context, adminRoutes[index]);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (didPop) {
        if (didPop) return;
        Navigator.pop(
          context,
          null,
        ); // Kembali dengan hasil null jika tombol kembali ditekan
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
          actions: const [SizedBox(width: 50)],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Set the start and end time for the slot you want to ${_initialTimeSlot.isNotEmpty ? 'edit' : 'add'} (24-hour format, e.g., 13:40).",
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _buildTimeInputField(
                        _startTimeController,
                        'Start Time',
                        '08:00',
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildTimeInputField(
                        _endTimeController,
                        'End Time',
                        '14:30',
                      ),
                    ),
                  ],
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

  // Widget untuk input waktu yang bisa diklik
  Widget _buildTimeInputField(
    TextEditingController controller,
    String label,
    String hint,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          readOnly: true, // Membuat field hanya bisa diisi dari TimePicker
          onTap: () => _selectTime(controller),
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: const Icon(Icons.access_time),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 10.0,
              horizontal: 15.0,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: const BorderSide(color: Colors.black, width: 1.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: BorderSide(color: _primaryColor, width: 2.0),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Select $label';
            }
            // >>> REGEX UNTUK 24 JAM (HH:MM) <<<
            // Memastikan formatnya selalu 2 digit jam, titik dua, 2 digit menit.
            if (!RegExp(r'^\d{2}:\d{2}$').hasMatch(value)) {
              // Pesan ini tidak akan muncul selama _selectTime() berfungsi dengan benar
              return 'Invalid format. Use HH:MM.';
            }
            return null;
          },
        ),
      ],
    );
  }
}
