import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/widgets/docdash_button.dart';
import '../../core/widgets/docdash_glass_card.dart';
import '../../models/user_model.dart';
import '../../state/doctor_provider.dart';

class DoctorDetailScreen extends StatefulWidget {
  final String doctorId;

  const DoctorDetailScreen({super.key, required this.doctorId});

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DoctorProvider>().selectDoctor(widget.doctorId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final doctorProv = context.watch<DoctorProvider>();
    final doctor = doctorProv.selectedDoctor ??
        UserModel(
          id: widget.doctorId,
          name: 'Dr. Sarah Jenkins',
          email: 'sarah.jenkins@docdash.com',
          specialization: 'Cardiologist',
          hospital: 'Stanford Health Care Center',
          qualifications: 'MD, FACC - Harvard Medical School',
          rating: 4.9,
          reviewCount: 328,
          experienceYears: 12,
          patientsCount: 2400,
          consultationFee: 120,
          about:
              'Dr. Sarah Jenkins is a board-certified Senior Cardiologist with over 12 years of clinical excellence in cardiovascular surgery, preventative heart care, and non-invasive lipidology.',
          createdAt: DateTime.now(),
        );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Hero Profile Header
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: AppColors.primaryGradient,
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 40),
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 16,
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            backgroundImage: doctor.avatarUrl != null && doctor.avatarUrl!.startsWith('http')
                                ? NetworkImage(doctor.avatarUrl!)
                                : null,
                            child: doctor.avatarUrl == null || !doctor.avatarUrl!.startsWith('http')
                                ? Text(
                                    doctor.name.isNotEmpty ? doctor.name[0] : 'D',
                                    style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: AppColors.primary),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          doctor.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${doctor.specialization ?? 'Specialist'} • ${doctor.hospital ?? 'DocDash Hospital'}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Details Body
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Key Stats Bar
                  DocDashGlassCard(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem('Patients', '${doctor.patientsCount}+', Icons.people_outline_rounded, isDark),
                        _buildStatDivider(isDark),
                        _buildStatItem('Experience', '${doctor.experienceYears} Yrs', Icons.work_outline_rounded, isDark),
                        _buildStatDivider(isDark),
                        _buildStatItem('Rating', '${doctor.rating} ★', Icons.star_border_rounded, isDark),
                        _buildStatDivider(isDark),
                        _buildStatItem('Reviews', '${doctor.reviewCount}', Icons.chat_bubble_outline_rounded, isDark),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Qualifications & Languages Spoken
                  const Text('Qualifications & Languages', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildBadge(doctor.qualifications ?? 'MD, FACC', AppColors.primary, isDark),
                      _buildBadge('English', AppColors.secondary, isDark),
                      _buildBadge('Spanish', AppColors.secondary, isDark),
                      _buildBadge('French', AppColors.secondary, isDark),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // About Section
                  const Text('About Doctor', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(
                    doctor.about ??
                        'Dr. Sarah is an acclaimed specialist providing personalized care with cutting-edge medical technologies.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Working Hours
                  const Text('Working Hours', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  DocDashGlassCard(
                    child: Column(
                      children: [
                        _buildWorkingRow('Monday - Friday', '09:00 AM - 05:00 PM', true, isDark),
                        const Divider(height: 1),
                        _buildWorkingRow('Saturday', '10:00 AM - 02:00 PM', true, isDark),
                        const Divider(height: 1),
                        _buildWorkingRow('Sunday', 'Closed', false, isDark),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Stylized Map Location Card
                  const Text('Location & Clinic', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  DocDashGlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 24),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${doctor.hospital ?? 'Stanford Health Center'}, Suite 402, San Francisco, CA',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          height: 120,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: AppColors.secondary.withValues(alpha: 0.15),
                            image: const DecorationImage(
                              image: NetworkImage('https://images.unsplash.com/photo-1526778548025-fa2f459cd5c1?auto=format&fit=crop&w=600&q=80'),
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.directions_rounded, color: Colors.white, size: 18),
                                  SizedBox(width: 6),
                                  Text(
                                    'Get Directions (2.4 mi)',
                                    style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Patient Reviews
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Patient Reviews', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('★ ${doctor.rating} (${doctor.reviewCount})', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.star)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildReviewTile('Emily Watson', 5, 'Dr. Sarah was extraordinarily attentive and diagnosed my cardiac rhythm issue quickly.', isDark),
                  _buildReviewTile('Michael Chen', 5, 'Booking was effortless. Short waiting room time and thorough explanation!', isDark),

                  const SizedBox(height: 100), // Bottom padding for sticky bar
                ],
              ),
            ),
          ),
        ],
      ),

      // Sticky Bottom Booking Bar
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Consultation Fee',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                  ),
                ),
                Text(
                  '\$${doctor.consultationFee.toInt()}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: DocDashButton(
                text: 'Book Appointment',
                variant: DocDashButtonVariant.gradient,
                onPressed: () => context.push('/booking-confirm'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, bool isDark) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
        ),
      ],
    );
  }

  Widget _buildStatDivider(bool isDark) {
    return Container(
      height: 28,
      width: 1,
      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
    );
  }

  Widget _buildBadge(String text, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  Widget _buildWorkingRow(String days, String hours, bool isOpen, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(days, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          Text(
            hours,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: isOpen ? AppColors.accent : AppColors.error,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewTile(String name, int stars, String comment, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: DocDashGlassCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Row(
                  children: List.generate(
                    stars,
                    (i) => const Icon(Icons.star_rounded, color: AppColors.star, size: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              comment,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
