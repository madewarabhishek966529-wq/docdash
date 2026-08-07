import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/widgets/appointment_card.dart';
import '../../core/widgets/docdash_glass_card.dart';
import '../../core/widgets/doctor_card.dart';

import '../../state/appointment_provider.dart';
import '../../state/auth_provider.dart';
import '../../state/doctor_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedSpecialty = 'all';

  final List<Map<String, dynamic>> _specialties = [
    {'id': 'all', 'name': 'All', 'icon': Icons.apps_rounded},
    {'id': 'cardiologist', 'name': 'Cardiology', 'icon': Icons.favorite_rounded},
    {'id': 'neurologist', 'name': 'Neurology', 'icon': Icons.psychology_rounded},
    {'id': 'pediatrician', 'name': 'Pediatrics', 'icon': Icons.child_care_rounded},
    {'id': 'dermatologist', 'name': 'Dermatology', 'icon': Icons.face_rounded},
    {'id': 'orthopedic', 'name': 'Orthopedics', 'icon': Icons.accessibility_new_rounded},
    {'id': 'dentist', 'name': 'Dentistry', 'icon': Icons.clean_hands_rounded},
    {'id': 'psychiatrist', 'name': 'Psychiatry', 'icon': Icons.self_improvement_rounded},
  ];

  final List<Map<String, String>> _healthTips = [
    {
      'title': 'Stay Hydrated Daily',
      'body': 'Drinking 8-10 glasses of water improves energy levels, kidney health, and skin vitality.',
      'category': 'Wellness',
    },
    {
      'title': '30 Min Daily Exercise',
      'body': 'Regular brisk walking or cardio lowers blood pressure and boosts cardiovascular strength.',
      'category': 'Cardio',
    },
    {
      'title': 'Prioritize 7-8 Hours Sleep',
      'body': 'Restful sleep repairs cellular damage, stabilizes immunity, and sharpens mental focus.',
      'category': 'Mental Health',
    },
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DoctorProvider>().loadData();
      context.read<AppointmentProvider>().fetchAppointments();
    });
  }

  void _showEmergencyDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 28),
              SizedBox(width: 10),
              Text('Medical Emergency', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          content: const Text(
            'If you or someone near you requires immediate medical attention, call 911 or our 24/7 DocDash Emergency Hotline immediately.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Dialing 24/7 DocDash Emergency Response Hotline...'),
                    backgroundColor: AppColors.error,
                  ),
                );
              },
              icon: const Icon(Icons.phone_in_talk_rounded, color: Colors.white),
              label: const Text('Call 911 Hotline'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            ),
          ],
        );
      },
    );
  }

  void _showLocationPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final cities = ['San Francisco, CA', 'New York, NY', 'Austin, TX', 'Seattle, WA', 'Chicago, IL'];
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select Your Location', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ...cities.map(
                (city) => ListTile(
                  leading: const Icon(Icons.location_on_rounded, color: AppColors.primary),
                  title: Text(city, style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: city.contains('San Francisco') ? const Icon(Icons.check_circle_rounded, color: AppColors.accent) : null,
                  onTap: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();
    final doctorProv = context.watch<DoctorProvider>();
    final appointmentProv = context.watch<AppointmentProvider>();

    final user = auth.user;
    final userName = user?.name ?? 'Alex';

    final upcoming = appointmentProv.upcomingAppointments;
    final doctors = doctorProv.doctors;
    final featured = doctorProv.featuredDoctors;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Greeting & Location
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(colors: AppColors.primaryGradient),
                        ),
                        child: Center(
                          child: Text(
                            userName.isNotEmpty ? userName[0].toUpperCase() : 'A',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, $userName 👋',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                            ),
                          ),
                          GestureDetector(
                            onTap: _showLocationPicker,
                            child: Row(
                              children: [
                                const Icon(Icons.location_on_rounded, size: 14, color: AppColors.primary),
                                const SizedBox(width: 4),
                                Text(
                                  'San Francisco, CA',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface : AppColors.lightCard,
                        shape: BoxShape.circle,
                        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                      ),
                      child: const Stack(
                        children: [
                          Icon(Icons.notifications_none_rounded, size: 22),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: CircleAvatar(radius: 4, backgroundColor: AppColors.error),
                          ),
                        ],
                      ),
                    ),
                    onPressed: () => context.push('/notifications'),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Search Bar Button
              GestureDetector(
                onTap: () => context.push('/search'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    boxShadow: [
                      BoxShadow(
                        color: isDark ? Colors.black26 : AppColors.primary.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded, color: AppColors.primary, size: 22),
                      const SizedBox(width: 12),
                      Text(
                        'Search doctors, specialties, clinics...',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.tune_rounded, color: AppColors.primary, size: 18),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Emergency Hotline Banner
              DocDashGlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                gradient: const LinearGradient(
                  colors: AppColors.emergencyGradient,
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                onTap: _showEmergencyDialog,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Colors.white24,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.support_agent_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '24/7 Emergency Assistance',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Connect with urgent care in under 30s',
                            style: TextStyle(fontSize: 12, color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _showEmergencyDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.error,
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('Call 911', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Upcoming Appointment Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Upcoming Consultation',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/appointments'),
                    child: const Text('See All', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (upcoming.isNotEmpty)
                AppointmentCard(
                  appointment: upcoming.first,
                  onTap: () => context.push('/appointments'),
                )
              else
                DocDashGlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.event_available_rounded, color: AppColors.primary, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'No Upcoming Appointments',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Find top specialists and book in under 1 minute.',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              // Specialties Chips
              Text(
                'Doctor Specialties',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _specialties.length,
                  itemBuilder: (context, index) {
                    final item = _specialties[index];
                    final isSelected = _selectedSpecialty == item['id'];
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: FilterChip(
                        selected: isSelected,
                        showCheckmark: false,
                        avatar: Icon(
                          item['icon'] as IconData,
                          size: 16,
                          color: isSelected
                              ? Colors.white
                              : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                        ),
                        label: Text(item['name'] as String),
                        onSelected: (selected) {
                          setState(() => _selectedSpecialty = item['id'] as String);
                          context.read<DoctorProvider>().selectCategory(item['id'] as String);
                          if (item['id'] != 'all') {
                            context.push('/search');
                          }
                        },
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 28),

              // Popular Doctors Horizontal Carousel
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Popular Doctors',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/search'),
                    child: const Text('View All', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 170,
                child: featured.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: featured.length,
                        itemBuilder: (context, index) {
                          final doc = featured[index];
                          return DoctorCard(
                            doctor: doc,
                            isHorizontal: true,
                            onTap: () => context.push('/doctor/${doc.id}'),
                          );
                        },
                      ),
              ),

              const SizedBox(height: 28),

              // Nearby Doctors List
              Text(
                'Nearby Top Doctors',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ...doctors.take(3).map(
                    (doc) => DoctorCard(
                      doctor: doc,
                      onTap: () => context.push('/doctor/${doc.id}'),
                      onBookTap: () => context.push('/doctor/${doc.id}'),
                    ),
                  ),

              const SizedBox(height: 24),

              // Featured Hospitals
              DocDashGlassCard(
                padding: const EdgeInsets.all(20),
                gradient: LinearGradient(
                  colors: [
                    AppColors.secondary.withValues(alpha: 0.2),
                    AppColors.primary.withValues(alpha: 0.1),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(Icons.local_hospital_rounded, color: Colors.white, size: 32),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Stanford Health Care Center',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Verified Partner • 24/7 ICU & Telehealth',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Health Tips Carousel
              Text(
                'Daily Health Tips',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 130,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _healthTips.length,
                  itemBuilder: (context, index) {
                    final tip = _healthTips[index];
                    return Container(
                      width: 260,
                      margin: const EdgeInsets.only(right: 14),
                      child: DocDashGlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                tip['category']!,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.accent,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              tip['title']!,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              tip['body']!,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
