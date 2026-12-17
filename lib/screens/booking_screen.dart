import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';
import '../utils/validators.dart';
import 'appointments_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.city,
  });

  final int doctorId;
  final String doctorName;
  final String city;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientName = TextEditingController();
  final _phone = TextEditingController();
  final _date = TextEditingController();
  final _time = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _saving = false;

  String _twoDigits(int value) => value.toString().padLeft(2, '0');

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + 2, 12, 31),
    );

    if (!mounted || picked == null) return;

    _selectedDate = picked;
    _date.text = '${picked.year}-${_twoDigits(picked.month)}'
        '-${_twoDigits(picked.day)}';
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );

    if (!mounted || picked == null) return;

    _selectedTime = picked;
    _time.text = '${_twoDigits(picked.hour)}:${_twoDigits(picked.minute)}';
  }

  Future<void> _confirm() async {
    if(!_formKey.currentState!.validate()) return;

    final services = ServiceScope.of(context);
    final userEmail = services.auth.currentEmail;

    if (userEmail == null) return;

    final appointment = Appointment(
      doctorId: widget.doctorId,
      doctorName: widget.doctorName,
      patientName: _patientName.text.trim(),
      phone: _phone.text.trim(),
      date: _date.text,
      time: _time.text,
      userEmail: userEmail,
    );

    setState(() {
      _saving = true;
    });

    try {
      await services.store.insert(appointment);
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _saving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save booking.')),
      );
      return;
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Booking saved')),
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const AppointmentsScreen()),
    );
    
  }

  @override
  void dispose() {
    _patientName.dispose();
    _phone.dispose();
    _date.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Book')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  key: K.bookingDoctorCard,
                  color: theme.colorScheme.primaryContainer,
                  child: ListTile(
                    title: Text(
                      widget.doctorName,
                      style: theme.textTheme.titleMedium
                    ),
                    subtitle: Text(widget.city)
                  )
                ),
              const SizedBox(height: 16),
                TextFormField(
                  key: K.patientName,
                  controller: _patientName,
                  validator: validatePatientName,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Patient name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: K.phone,
                  controller: _phone,
                  validator: validatePhone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: K.date,
                  controller: _date,
                  validator: validateDate,
                  readOnly: true,
                  onTap: _pickDate,
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: K.time,
                  controller: _time,
                  validator: validateTime,
                  readOnly: true,
                  onTap: _pickTime,
                  decoration: const InputDecoration(
                    labelText: 'Time',
                    suffixIcon: Icon(Icons.access_time),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  key: K.confirm,
                  onPressed: _saving ? null : _confirm,
                  child: const Text('Confirm booking'),
                )  
              ],
            )
          )
        )
      )
    );
  }


}