import 'package:flutter/material.dart';
import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  late Future<List<Appointment>> _appointments;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _appointments = ServiceScope.of(context).store.getAll();
  }

  Future<void> _confirmDelete(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete booking?'),
        actions: [
          TextButton(
            key: K.cancelDelete,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: K.confirmDelete,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: const Text('Delete'),
          )
        ]
      )
    );

    if(!mounted || confirmed != true) return;

    final store = ServiceScope.of(context).store;
    setState(() {
      _deleting = true;
    });
    try {
      await store.delete(id);
      if (!mounted) return;

      setState(() {
        _appointments = store.getAll();
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete booking.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _deleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context){
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('My appointments')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FutureBuilder<List<Appointment>>(
            future: _appointments,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Could not load bookings.',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                );
              }

              final appointments = snapshot.data ?? const <Appointment>[];

              if (appointments.isEmpty) {
                return const Center(
                  child: Text('No bookings yet.', key: K.emptyAppointments),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total: ${appointments.length}'),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.separated(
                      itemCount: appointments.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final appointment = appointments[index];
                        final id = appointment.id!;

                        return Card(
                          key: K.appointmentCard(id),
                          child: ListTile(
                            title: Text(
                              appointment.patientName,
                              style: theme.textTheme.titleMedium,
                            ),
                            subtitle: Text(
                              '${appointment.doctorName}\n'
                              '${appointment.date} · ${appointment.time}',
                              style: theme.textTheme.bodyMedium,
                            ),
                            trailing: IconButton(
                              key: K.appointmentDelete(id),
                              tooltip: 'Delete',
                              color: theme.colorScheme.error,
                              onPressed: _deleting
                                  ? null
                                  : () => _confirmDelete(id),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            }
          )
        )
      )
    );
  }

}