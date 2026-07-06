import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_text_styles.dart';
import '../../core/widgets/dp_avatar.dart';
import '../../core/widgets/dp_doctor_card.dart';
import '../../core/widgets/dp_chips.dart';
import '../../state/auth_provider.dart';
import '../../state/doctor_provider.dart';
import '../../state/appointment_provider.dart';
import '../../state/notification_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final docProvider = context.read<DoctorProvider>();
      final authProvider = context.read<AuthProvider>();
      final apptProvider = context.read<AppointmentProvider>();
      docProvider.loadData();
      apptProvider.loadAppointments(authProvider.user?.id ?? 'guest');
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final doctorProv = context.watch<DoctorProvider>();
    final notifProv = context.watch<NotificationProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(auth, notifProv),
                    const SizedBox(height: 20),
                    _buildSearchBar(doctorProv),
                    const SizedBox(height: 24),
                    _buildFeaturedBanner(doctorProv),
                    const SizedBox(height: 24),
                    _buildCategorySection(doctorProv),
                    const SizedBox(height: 24),
                    _buildAvailableDoctors(doctorProv),
                    const SizedBox(height: 24),
                    _buildMorningSlots(doctorProv),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AuthProvider auth, NotificationProvider notifProv) {
    final name = auth.user?.name.split(' ').first ?? 'User';
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Good Morning 👋',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textLight)),
              Text(name, style: AppTextStyles.headingMedium),
            ],
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            GestureDetector(
              onTap: () => context.go('/notifications'),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: const Icon(Icons.notifications_outlined,
                    color: AppColors.textDark, size: 22),
              ),
            ),
            if (notifProv.unreadCount > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${notifProv.unreadCount}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () => context.go('/profile'),
          child: DPAvatar(
            name: auth.user?.name ?? 'User',
            radius: 22,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(DoctorProvider doctorProv) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          const Icon(Icons.search_rounded,
              color: AppColors.textLight, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              onChanged: doctorProv.search,
              style: AppTextStyles.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Search Your Specialist',
                hintStyle: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textHint),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(6),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.blue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.tune_rounded,
                color: Colors.white, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedBanner(DoctorProvider doctorProv) {
    final featured = doctorProv.featuredDoctors.isNotEmpty
        ? doctorProv.featuredDoctors.first
        : null;
    if (featured == null) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () => context.push('/doctor/${featured.id}'),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: AppColors.featuredCardGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.blue.withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Looking For Your Desire\nSpecialist Doctor ?',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    featured.name,
                    style: AppTextStyles.titleMedium
                        .copyWith(color: Colors.white),
                  ),
                  Text(
                    '${featured.specialization}\n${featured.hospital}',
                    style: AppTextStyles.bodySmall
                        .copyWith(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(
                        5,
                        (i) => Icon(
                              i < featured.rating.floor()
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: AppColors.star,
                              size: 14,
                            )),
                  ),
                ],
              ),
            ),
            DPDoctorAvatar(name: featured.name, size: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection(DoctorProvider doctorProv) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Categories', style: AppTextStyles.headingSmall),
            TextButton(
              onPressed: () => context.go('/search'),
              child: Text('See All',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.blue)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: doctorProv.categories.length,
            itemBuilder: (_, i) {
              final cat = doctorProv.categories[i];
              return DPCategoryChip(
                category: cat,
                isSelected: doctorProv.selectedCategory == cat.name,
                onTap: () {
                  if (doctorProv.selectedCategory == cat.name) {
                    doctorProv.clearCategoryFilter();
                  } else {
                    doctorProv.selectCategory(cat.name);
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAvailableDoctors(DoctorProvider doctorProv) {
    final doctors = doctorProv.doctors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Available Doctor', style: AppTextStyles.headingSmall),
            TextButton(
              onPressed: () => context.go('/search'),
              child: Text('See All',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.blue)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (doctorProv.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (doctors.isEmpty)
          Center(
            child: Text('No doctors found',
                style: AppTextStyles.bodyMedium),
          )
        else
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: doctors.length,
              itemBuilder: (_, i) => DPDoctorCard(
                doctor: doctors[i],
                showIndex: true,
                index: i + 1,
                onTap: () => context.push('/doctor/${doctors[i].id}'),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMorningSlots(DoctorProvider doctorProv) {
    final slots = doctorProv.getSlots('morning');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Morning Slots', style: AppTextStyles.headingSmall),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: slots
              .map((s) => DPTimeSlotChip(
                    slot: s,
                    isSelected: false,
                    onTap: () => context.go('/search'),
                  ))
              .toList(),
        ),
      ],
    );
  }
}
