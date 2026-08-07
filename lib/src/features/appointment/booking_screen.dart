import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/widgets/docdash_button.dart';
import '../../core/widgets/docdash_glass_card.dart';
import '../../core/widgets/docdash_text_field.dart';
import '../../models/appointment_model.dart';
import '../../state/appointment_provider.dart';

class BookingConfirmScreen extends StatefulWidget {
  const BookingConfirmScreen({super.key});

  @override
  State<BookingConfirmScreen> createState() => _BookingConfirmScreenState();
}

class _BookingConfirmScreenState extends State<BookingConfirmScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String _selectedSlot = '09:30 AM';
  String _consultationType = 'In-person Visit';

  final _patientNameController = TextEditingController(text: 'Alex Johnson');
  final _patientPhoneController = TextEditingController(text: '+1 (555) 234-5678');
  final _reasonController = TextEditingController(text: 'Routine Annual Heart Checkup');

  final List<String> _morningSlots = ['08:30 AM', '09:00 AM', '09:30 AM', '10:30 AM', '11:00 AM'];
  final List<String> _afternoonSlots = ['12:30 PM', '01:30 PM', '02:30 PM', '03:30 PM'];
  final List<String> _eveningSlots = ['05:00 PM', '06:00 PM', '07:00 PM'];

  @override
  void dispose() {
    _patientNameController.dispose();
    _patientPhoneController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _onConfirmBooking() async {
    final provider = context.read<AppointmentProvider>();
    final newAppt = AppointmentModel(
      id: 'appt_${DateTime.now().millisecondsSinceEpoch}',
      patientId: 'user_curr',
      doctorId: 'doc_1',
      doctorName: 'Dr. Sarah Jenkins',
      doctorSpecialization: 'Cardiologist',
      place: 'Stanford Health Care Center',
      appointmentType: _consultationType,
      date: _selectedDate,
      timeSlot: _selectedSlot,
      status: AppointmentStatus.pending,
      notes: _reasonController.text,
      createdAt: DateTime.now(),
    );

    await provider.bookAppointment(newAppt);

    if (mounted) {
      context.go('/booking-success');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const double consultationFee = 120.0;
    const double bookingFee = 5.0;
    const double totalFee = consultationFee + bookingFee;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Appointment'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Doctor Quick Bar
              DocDashGlassCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(colors: AppColors.primaryGradient),
                      ),
                      child: const Center(
                        child: Text('SJ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Dr. Sarah Jenkins', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 2),
                          const Text('Cardiologist • Stanford Hospital', style: TextStyle(fontSize: 12, color: AppColors.primary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Consultation Type Selector
              const Text('Consultation Type', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(
                children: [
                  _buildTypeOption('In-person Visit', Icons.local_hospital_rounded, isDark),
                  const SizedBox(width: 10),
                  _buildTypeOption('Video Call', Icons.videocam_rounded, isDark),
                  const SizedBox(width: 10),
                  _buildTypeOption('Phone Call', Icons.phone_rounded, isDark),
                ],
              ),

              const SizedBox(height: 24),

              // Date Selector Chips
              const Text('Select Date', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              SizedBox(
                height: 75,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 14,
                  itemBuilder: (context, index) {
                    final dayDate = DateTime.now().add(Duration(days: index + 1));
                    final isSelected =
                        _selectedDate.day == dayDate.day && _selectedDate.month == dayDate.month;

                    return GestureDetector(
                      onTap: () => setState(() => _selectedDate = dayDate),
                      child: Container(
                        width: 64,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                          ),
                          boxShadow: isSelected
                              ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 8)]
                              : [],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              DateFormat('EEE').format(dayDate).toUpperCase(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white.withValues(alpha: 0.8)
                                    : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat('d').format(dayDate),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Time Slots Chips
              const Text('Select Time Slot', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildSlotGroup('Morning', _morningSlots, isDark),
              const SizedBox(height: 12),
              _buildSlotGroup('Afternoon', _afternoonSlots, isDark),
              const SizedBox(height: 12),
              _buildSlotGroup('Evening', _eveningSlots, isDark),

              const SizedBox(height: 24),

              // Patient Information Form
              const Text('Patient Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              DocDashTextField(
                labelText: 'Full Name',
                hintText: 'Alex Johnson',
                controller: _patientNameController,
                prefixIcon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: 12),
              DocDashTextField(
                labelText: 'Phone Number',
                hintText: '+1 (555) 000-0000',
                controller: _patientPhoneController,
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_outlined,
              ),
              const SizedBox(height: 12),
              DocDashTextField(
                labelText: 'Reason for Visit',
                hintText: 'Describe your symptoms or consultation goal',
                controller: _reasonController,
                prefixIcon: Icons.note_alt_outlined,
              ),

              const SizedBox(height: 24),

              // Payment Summary Breakdown
              const Text('Payment Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              DocDashGlassCard(
                child: Column(
                  children: [
                    _buildFeeRow('Consultation Fee', '\$${consultationFee.toInt()}', isDark),
                    const SizedBox(height: 8),
                    _buildFeeRow('Booking Fee', '\$${bookingFee.toInt()}', isDark),
                    const Divider(height: 24),
                    _buildFeeRow('Total Amount', '\$${totalFee.toInt()}', isDark, isTotal: true),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              DocDashButton(
                text: 'Confirm Appointment (\$${totalFee.toInt()})',
                variant: DocDashButtonVariant.gradient,
                onPressed: _onConfirmBooking,
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeOption(String label, IconData icon, bool isDark) {
    final isSelected = _consultationType == label;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _consultationType = label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary
                : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppColors.primary : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.white : AppColors.primary, size: 20),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSlotGroup(String title, List<String> slots, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: slots.map((slot) {
            final isSelected = _selectedSlot == slot;
            return ChoiceChip(
              label: Text(slot),
              selected: isSelected,
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              ),
              onSelected: (val) => setState(() => _selectedSlot = slot),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildFeeRow(String label, String value, bool isDark, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: FontWeight.w900,
            color: isTotal ? AppColors.primary : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
          ),
        ),
      ],
    );
  }
}
