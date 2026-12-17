import 'dart:developer';

import 'package:flutter/material.dart';
import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../contract/services.dart';
import '../models/doctor.dart';
import 'appointments_screen.dart';
import 'booking_screen.dart';
import 'login_screen.dart';

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen>{
  late Future<List<Doctor>> _doctors;

  @override
  void initState(){
    super.initState();
    _doctors = ServiceScope.of(context).api.fetchDoctors();
  }

  void _retry(){
    setState(() {
      _doctors = ServiceScope.of(context).api.fetchDoctors();
    });
  }

  Future<void> _logout() async{
    try{
      await ServiceScope.of(context).auth.signOut();
      if(!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (_) => false
      );
    } on AuthFailure catch(e) {
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message))
      );
    }
  }

  void _openAppointments() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AppointmentsScreen())
    );
  }

  void _openBooking(Doctor doctor) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookingScreen(
          doctorId: doctor.id,
          doctorName: doctor.name,
          city: doctor.city,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final email = ServiceScope.of(context).auth.currentEmail ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctors'),
        actions: [
          IconButton(
            key: K.openAppointments,
            onPressed: _openAppointments,
            tooltip: 'My appointments',
            icon: const Icon(Icons.calendar_today)
          ),
          IconButton(
            key: K.logout,
            onPressed: _logout,
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Hello, $email', key: K.greeting),
              const SizedBox(height: 8),
              Expanded(
                child: FutureBuilder<List<Doctor>>(
                  future: _doctors,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(key: K.doctorsLoading),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Could not load doctors.',
                              key: K.doctorsError,
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                            TextButton(
                              onPressed: _retry,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }

                    final doctors = snapshot.data ?? const <Doctor>[];

                    return ListView.separated(
                      itemCount: doctors.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final doctor = doctors[index];

                        return Card(
                          key: K.doctorCard(doctor.id),
                          child: ListTile(
                            onTap: () => _openBooking(doctor),
                            leading: CircleAvatar(
                              backgroundColor: theme.colorScheme.primary,
                              foregroundColor: theme.colorScheme.onPrimary,
                              child: const Icon(Icons.person),
                            ),
                            title: Text(
                              doctor.name,
                              style: theme.textTheme.titleMedium,
                            ),
                            subtitle: Text(
                              '${doctor.city}\n${doctor.phone}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ]
          )
        )
      )
    );
  }
}