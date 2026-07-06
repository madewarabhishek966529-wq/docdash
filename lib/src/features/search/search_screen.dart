import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_text_styles.dart';
import '../../core/widgets/dp_doctor_card.dart';
import '../../state/doctor_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedArea = '';
  String _selectedDate = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DoctorProvider>().loadData();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final doctorProv = context.watch<DoctorProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => context.go('/home'),
          child: const Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.textDark),
        ),
        title: Text('Search Here', style: AppTextStyles.headingSmall),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Search Your', style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textLight)),
            Text('Specialist', style: AppTextStyles.displayMedium),
            const SizedBox(height: 24),
            _buildSearchForm(doctorProv),
            const SizedBox(height: 28),
            _buildResultsList(doctorProv),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchForm(DoctorProvider doctorProv) {
    return Column(
      children: [
        _searchField(
          hint: 'Select Area',
          icon: Icons.location_on_outlined,
          value: _selectedArea,
          onTap: () async {
            setState(() => _selectedArea = 'Boston');
          },
        ),
        const SizedBox(height: 14),
        _searchField(
          hint: 'Doctor, Specialist',
          icon: Icons.person_search_outlined,
          controller: _searchCtrl,
          onChanged: doctorProv.search,
        ),
        const SizedBox(height: 14),
        _searchField(
          hint: 'Select Date',
          icon: Icons.calendar_today_outlined,
          value: _selectedDate,
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 90)),
            );
            if (picked != null) {
              setState(() =>
                  _selectedDate = '${picked.day}/${picked.month}/${picked.year}');
            }
          },
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text('Search', style: AppTextStyles.buttonText),
          ),
        ),
      ],
    );
  }

  Widget _searchField({
    required String hint,
    required IconData icon,
    String? value,
    TextEditingController? controller,
    VoidCallback? onTap,
    void Function(String)? onChanged,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.textLight),
            const SizedBox(width: 12),
            Expanded(
              child: controller != null
                  ? TextField(
                      controller: controller,
                      onChanged: onChanged,
                      style: AppTextStyles.bodyMedium,
                      decoration: InputDecoration(
                        hintText: hint,
                        hintStyle: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.textHint),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                      ),
                    )
                  : Text(
                      (value ?? '').isEmpty ? hint : (value ?? ''),
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: (value ?? '').isEmpty
                            ? AppColors.textHint
                            : AppColors.textDark,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsList(DoctorProvider doctorProv) {
    final doctors = doctorProv.doctors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              doctorProv.selectedCategory.isEmpty
                  ? 'All Specialists'
                  : 'All ${doctorProv.selectedCategory}',
              style: AppTextStyles.headingSmall,
            ),
            Text('See All',
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.blue)),
          ],
        ),
        const SizedBox(height: 16),
        if (doctorProv.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (doctors.isEmpty)
          Center(
            child: Column(
              children: [
                const Icon(Icons.search_off_rounded,
                    size: 64, color: AppColors.textHint),
                const SizedBox(height: 12),
                Text('No doctors found',
                    style: AppTextStyles.bodyMedium),
              ],
            ),
          )
        else
          ...doctors
              .map((d) => DPDoctorListTile(
                    doctor: d,
                    onTap: () => context.push('/doctor/${d.id}'),
                  )),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Available Doctor', style: AppTextStyles.headingSmall),
            Text('See All',
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.blue)),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: doctorProv.allDoctors.take(4).length,
            itemBuilder: (_, i) {
              final doc = doctorProv.allDoctors[i];
              return DPDoctorCard(
                doctor: doc,
                onTap: () => context.push('/doctor/${doc.id}'),
              );
            },
          ),
        ),
      ],
    );
  }
}
