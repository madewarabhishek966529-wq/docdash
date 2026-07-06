import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_text_styles.dart';
import '../../core/widgets/dp_chips.dart';
import '../../state/appointment_provider.dart';
import '../../state/auth_provider.dart';
import '../../models/appointment_model.dart';

class AppointmentScreen extends StatelessWidget {
  const AppointmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('My Appointment', style: AppTextStyles.headingSmall),
          leading: GestureDetector(
            onTap: () => context.go('/home'),
            child: const Icon(Icons.arrow_back_ios_rounded),
          ),
          bottom: TabBar(
            indicatorColor: AppColors.blue,
            indicatorWeight: 3,
            labelColor: AppColors.blue,
            unselectedLabelColor: AppColors.textLight,
            labelStyle: AppTextStyles.titleSmall,
            tabs: const [
              Tab(text: 'Upcoming'),
              Tab(text: 'Past'),
            ],
          ),
        ),
        body: Consumer2<AppointmentProvider, AuthProvider>(
          builder: (context, apptProv, authProv, _) {
            if (apptProv.appointments.isEmpty) {
              apptProv.loadAppointments(authProv.user?.id ?? 'guest');
            }
            return TabBarView(
              children: [
                _AppointmentList(
                  appointments: apptProv.upcomingAppointments,
                  isPast: false,
                  onCancel: apptProv.cancelAppointment,
                ),
                _AppointmentList(
                  appointments: apptProv.pastAppointments,
                  isPast: true,
                  onReschedule: (id) {},
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AppointmentList extends StatelessWidget {
  final List<AppointmentModel> appointments;
  final bool isPast;
  final void Function(String)? onCancel;
  final void Function(String)? onReschedule;

  const _AppointmentList({
    required this.appointments,
    required this.isPast,
    this.onCancel,
    this.onReschedule,
  });

  @override
  Widget build(BuildContext context) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isPast ? Icons.history_rounded : Icons.calendar_today_rounded,
              size: 72,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 16),
            Text(
              isPast
                  ? 'No past appointments'
                  : 'No upcoming appointments',
              style: AppTextStyles.bodyMedium,
            ),
            if (!isPast) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/search'),
                child: Text('Book a Doctor',
                    style: AppTextStyles.titleSmall
                        .copyWith(color: AppColors.blue)),
              ),
            ],
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: appointments.length,
      itemBuilder: (_, i) {
        final a = appointments[i];
        final dateStr = DateFormat('dd MMMM yyyy').format(a.date);
        return DPAppointmentCard(
          date: dateStr,
          time: a.timeSlot,
          doctor: a.doctorName.replaceFirst('Dr. ', ''),
          type: a.appointmentType,
          place: a.place,
          isCancelled: a.status == AppointmentStatus.rejected,
          isPast: isPast,
          onCancel: () => onCancel?.call(a.id),
          onReschedule: () => onReschedule?.call(a.id),
        );
      },
    );
  }
}
