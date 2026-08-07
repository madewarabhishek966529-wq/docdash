import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/widgets/appointment_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../state/appointment_provider.dart';
import '../../state/auth_provider.dart';

class AppointmentScreen extends StatelessWidget {
  const AppointmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Appointments'),
          bottom: TabBar(
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            tabs: const [
              Tab(text: 'Upcoming'),
              Tab(text: 'Past Consultations'),
            ],
          ),
        ),
        body: Consumer2<AppointmentProvider, AuthProvider>(
          builder: (context, apptProv, authProv, _) {
            final upcoming = apptProv.upcomingAppointments;
            final past = apptProv.pastAppointments;

            return TabBarView(
              children: [
                _buildList(context, upcoming, isPast: false, apptProv: apptProv),
                _buildList(context, past, isPast: true, apptProv: apptProv),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List appointments, {
    required bool isPast,
    required AppointmentProvider apptProv,
  }) {
    if (appointments.isEmpty) {
      return EmptyStateWidget(
        title: isPast ? 'No Past Consultations' : 'No Upcoming Appointments',
        description: isPast
            ? 'Your consultation history will appear here.'
            : 'Find top-rated specialists and book an appointment in under 1 minute.',
        icon: isPast ? Icons.history_rounded : Icons.calendar_month_rounded,
        buttonText: isPast ? null : 'Book Doctor Now',
        onButtonPressed: isPast ? null : () => context.push('/search'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        final item = appointments[index];
        return AppointmentCard(
          appointment: item,
          onCancel: isPast ? null : () => apptProv.cancelAppointment(item.id),
          onReschedule: () => context.push('/booking-confirm'),
        );
      },
    );
  }
}
