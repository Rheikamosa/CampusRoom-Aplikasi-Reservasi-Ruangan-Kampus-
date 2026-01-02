import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 1. Import Firestore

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

  // 2. Referensi Firestore
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? _timeId; // Untuk mode edit
  String _initialTimeSlot = '';
  String _pageTitle = 'Add Time Slot';
  String _buttonText = 'Add Time Slot';
  bool _isLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;

    if (_initialTimeSlot.isEmpty && args != null) {
      if (args is Map<String, dynamic>) {
        // Mode Edit
        _timeId = args['id'];
        _startTimeController.text = args['start_str'] ?? '';
        _endTimeController.text = args['end_str'] ?? '';
        _initialTimeSlot =
            "${_startTimeController.text} - ${_endTimeController.text}";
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

  // Helper untuk mengubah string HH:MM menjadi Timestamp (menggunakan tanggal hari ini)
  Timestamp _stringToTimestamp(String timeString) {
    final now = DateTime.now();
    final parts = timeString.split(':');
    final dateTime = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
    return Timestamp.fromDate(dateTime);
  }

  Future<void> _selectTime(TextEditingController controller) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      // Format manual agar selalu 2 digit (HH:MM)
      final String hours = pickedTime.hour.toString().padLeft(2, '0');
      final String minutes = pickedTime.minute.toString().padLeft(2, '0');
      controller.text = '$hours:$minutes';
    }
  }

  // 3. Logika Submit ke Firestore
  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final startTimeTs = _stringToTimestamp(_startTimeController.text);
        final endTimeTs = _stringToTimestamp(_endTimeController.text);

        // Validasi logika: Waktu selesai tidak boleh sebelum waktu mulai
        if (endTimeTs.seconds <= startTimeTs.seconds) {
          throw 'End time must be after start time';
        }

        final data = {
          'waktu_mulai': startTimeTs,
          'waktu_selesai': endTimeTs,
          // id_time akan diisi di bawah
        };

        if (_timeId != null) {
          // UPDATE
          await _firestore.collection('times').doc(_timeId).update(data);
        } else {
          // ADD
          DocumentReference docRef = await _firestore
              .collection('times')
              .add(data);
          await docRef.update({'id_time': docRef.id});
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Time Slot saved successfully'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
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
          style: TextStyle(fontWeight: FontWeight.bold, color: _primaryColor),
        ),
        centerTitle: true,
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
                      const Text(
                        "Set the start and end time (24-hour format).",
                        style: TextStyle(fontSize: 16),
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

  Widget _buildTimeInputField(
    TextEditingController controller,
    String label,
    String hint,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          readOnly: true,
          onTap: () => _selectTime(controller),
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: const Icon(Icons.access_time),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
          ),
          validator:
              (value) =>
                  (value == null || value.isEmpty) ? 'Select $label' : null,
        ),
      ],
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
      currentIndex: 2,
      selectedItemColor: _primaryColor,
      onTap: (index) {
        if (index != 2) {
          Navigator.pushReplacementNamed(
            context,
            index == 0 ? '/admin-home' : '/admin-room',
          );
        }
      },
    );
  }
}
