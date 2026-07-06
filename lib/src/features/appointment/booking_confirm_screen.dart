import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_text_styles.dart';
import '../../core/widgets/dp_button.dart';
import '../../state/appointment_provider.dart';
import '../../state/auth_provider.dart';

class BookingConfirmScreen extends StatelessWidget {
  const BookingConfirmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final apptProv = context.watch<AppointmentProvider>();
    final authProv = context.watch<AuthProvider>();
    final doctor = apptProv.bookingDoctor;
    final date = apptProv.selectedDate;
    final slot = apptProv.selectedSlot;

    if (doctor == null || date == null || slot == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/home');
      });
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Confirm Booking', style: AppTextStyles.headingSmall),
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: const Icon(Icons.arrow_back_ios_rounded),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_rounded,
                        color: AppColors.primary, size: 32),
                  ),
                  const SizedBox(height: 16),
                  Text('Booking Summary',
                      style: AppTextStyles.headingMedium),
                  const SizedBox(height: 20),
                  _infoRow('Doctor', doctor.name),
                  _infoRow('Specialty', doctor.specialization ?? ''),
                  _infoRow('Hospital', doctor.hospital ?? ''),
                  _infoRow('Date', DateFormat('EEEE, MMMM dd, yyyy').format(date)),
                  _infoRow('Time', slot.label),
                  _infoRow('Fee', '\$${doctor.consultationFee.toInt()}'),
                ],
              ),
            ),
            const Spacer(),
            Consumer<AppointmentProvider>(
              builder: (_, prov, __) => DPButton(
                label: 'Confirm Appointment',
                isLoading: prov.isLoading,
                onPressed: () async {
                  final success = await prov.confirmBooking(
                    authProv.user?.id ?? 'guest',
                  );
                  if (success && context.mounted) {
                    _showSuccessDialog(context);
                  }
                },
              ),
            ),
            const SizedBox(height: 12),
            DPButton(
              label: 'Cancel',
              variant: DPButtonVariant.outline,
              onPressed: () => context.pop(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMedium),
          Text(value,
              style: AppTextStyles.titleSmall,
              textAlign: TextAlign.right),
        ],
      ),
    );
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded,
                  color: AppColors.primary, size: 40),
            ),
            const SizedBox(height: 16),
            Text('Appointment Confirmed!',
                style: AppTextStyles.headingSmall,
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              'Your appointment has been successfully booked.',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            DPButton(
              label: 'View Appointments',
              onPressed: () {
                Navigator.of(context).pop();
                context.go('/appointments');
              },
            ),
          ],
        ),
      ),
    );
  }
}
