import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/app_colors.dart';
import '../../core/app_text_styles.dart';
import '../../core/widgets/dp_avatar.dart';
import '../../core/widgets/dp_chips.dart';
import '../../core/widgets/dp_button.dart';
import '../../state/doctor_provider.dart';
import '../../state/appointment_provider.dart';
import '../../models/user_model.dart';

class DoctorDetailScreen extends StatefulWidget {
  final String doctorId;
  const DoctorDetailScreen({super.key, required this.doctorId});

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  String? _selectedSlotId;
  bool _expandAbout = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DoctorProvider>().selectDoctor(widget.doctorId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final doctorProv = context.watch<DoctorProvider>();
    final apptProv = context.watch<AppointmentProvider>();
    final doctor = doctorProv.selectedDoctor;

    if (doctor == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              _buildSliverHeader(doctor),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDoctorInfo(doctor),
                      const SizedBox(height: 20),
                      _buildActionButtons(doctor),
                      const SizedBox(height: 24),
                      _buildStats(doctor),
                      const SizedBox(height: 24),
                      _buildAbout(doctor),
                      const SizedBox(height: 24),
                      _buildCalendar(),
                      const SizedBox(height: 24),
                      _buildSlots(doctorProv, 'morning', 'Morning Slots'),
                      const SizedBox(height: 16),
                      _buildSlots(doctorProv, 'afternoon', 'Afternoon Slots'),
                      const SizedBox(height: 16),
                      _buildSlots(doctorProv, 'evening', 'Evening Slots'),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomBar(doctor, apptProv),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverHeader(UserModel doctor) {
    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      backgroundColor: AppColors.blue,
      leading: GestureDetector(
        onTap: () => context.pop(),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back_ios_rounded,
              color: Colors.white, size: 18),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: AppColors.featuredCardGradient,
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 60),
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    color: Colors.white.withValues(alpha: 0.15),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.4), width: 2),
                  ),
                  child: Center(
                    child: DPDoctorAvatar(name: doctor.name, size: 100),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDoctorInfo(UserModel doctor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(doctor.name, style: AppTextStyles.headingLarge),
        const SizedBox(height: 4),
        Text(doctor.specialization ?? '',
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textLight)),
        const SizedBox(height: 4),
        Text(
          '${doctor.hospital}, ${doctor.qualifications}',
          style: AppTextStyles.bodySmall,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ...List.generate(
              5,
              (i) => Icon(
                i < doctor.rating.floor()
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                color: AppColors.star,
                size: 18,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${doctor.rating} (${doctor.reviewCount} reviews)',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textLight),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons(UserModel doctor) {
    return Row(
      children: [
        Expanded(
          child: _actionBtn(
            icon: Icons.phone_rounded,
            label: 'Voice Call',
            color: AppColors.primaryLight,
            onTap: () {},
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _actionBtn(
            icon: Icons.videocam_rounded,
            label: 'Video Call',
            color: AppColors.blue,
            onTap: () {},
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _actionBtn(
            icon: Icons.message_rounded,
            label: 'Message',
            color: AppColors.primary,
            onTap: () => context.push('/chat/${doctor.id}'),
          ),
        ),
      ],
    );
  }

  Widget _actionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(label,
                style:
                    AppTextStyles.captionText.copyWith(color: color, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildStats(UserModel doctor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _statItem(
              label: 'Patients',
              value: doctor.formattedPatients,
              icon: Icons.people_rounded,
            ),
          ),
          _divider(),
          Expanded(
            child: _statItem(
              label: 'Experience',
              value: '${doctor.experienceYears} Yrs',
              icon: Icons.workspace_premium_rounded,
            ),
          ),
          _divider(),
          Expanded(
            child: _statItem(
              label: 'Procedures',
              value: doctor.formattedProcedures,
              icon: Icons.medical_services_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      children: [
        Icon(icon, color: AppColors.blue, size: 22),
        const SizedBox(height: 6),
        Text(value, style: AppTextStyles.headingSmall.copyWith(fontSize: 16)),
        Text(label,
            style: AppTextStyles.captionText.copyWith(fontSize: 11)),
      ],
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 48,
        color: AppColors.divider,
      );

  Widget _buildAbout(UserModel doctor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('About ${doctor.name.split(' ').first}',
            style: AppTextStyles.headingSmall),
        const SizedBox(height: 8),
        Text(
          _expandAbout
              ? (doctor.about ?? '')
              : '${(doctor.about ?? '').substring(0, (doctor.about ?? '').length.clamp(0, 120))}...',
          style: AppTextStyles.bodyMedium,
        ),
        GestureDetector(
          onTap: () => setState(() => _expandAbout = !_expandAbout),
          child: Text(
            _expandAbout ? 'Read Less' : 'Read More',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.blue,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCalendar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Appointment', style: AppTextStyles.headingSmall),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
              ),
            ],
          ),
          child: TableCalendar(
            firstDay: DateTime.now().subtract(const Duration(days: 1)),
            lastDay: DateTime.now().add(const Duration(days: 90)),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
                _selectedSlotId = null;
              });
              context
                  .read<AppointmentProvider>()
                  .selectDate(selectedDay);
            },
            calendarFormat: CalendarFormat.week,
            availableCalendarFormats: const {CalendarFormat.week: 'Week'},
            calendarStyle: CalendarStyle(
              selectedDecoration: const BoxDecoration(
                color: AppColors.blue,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: AppColors.blue.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              selectedTextStyle: AppTextStyles.labelMedium
                  .copyWith(color: Colors.white),
              defaultTextStyle: AppTextStyles.labelMedium
                  .copyWith(color: AppColors.textDark),
              weekendTextStyle: AppTextStyles.labelMedium
                  .copyWith(color: AppColors.error),
            ),
            headerStyle: HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: AppTextStyles.titleSmall,
              leftChevronIcon: const Icon(Icons.chevron_left_rounded,
                  color: AppColors.textDark),
              rightChevronIcon: const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textDark),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSlots(DoctorProvider doctorProv, String period, String title) {
    final slots = doctorProv.getSlots(period);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: slots
              .map((s) => DPTimeSlotChip(
                    slot: s,
                    isSelected: _selectedSlotId == s.id,
                    onTap: () {
                      setState(() => _selectedSlotId = s.id);
                      context
                          .read<AppointmentProvider>()
                          .selectSlot(s);
                    },
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildBottomBar(UserModel doctor, AppointmentProvider apptProv) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: DPButton(
        label: _selectedSlotId != null
            ? 'Confirm Appointment'
            : 'Book an Appointment',
        onPressed: _selectedSlotId != null
            ? () => context.push('/booking-confirm')
            : () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please select a date and time slot'),
                    backgroundColor: AppColors.blue,
                  ),
                );
              },
      ),
    );
  }
}
