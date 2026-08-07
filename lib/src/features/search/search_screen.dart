import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/widgets/docdash_text_field.dart';
import '../../core/widgets/doctor_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../state/doctor_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  double _minRating = 4.0;
  int _minExperience = 5;
  String _selectedGender = 'Any';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(24),
              height: MediaQuery.of(context).size.height * 0.65,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filter Doctors',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 12),
                  const Text('Minimum Rating', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Row(
                    children: [3.5, 4.0, 4.5, 4.8].map((rating) {
                      final isSelected = _minRating == rating;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8, top: 8),
                        child: ChoiceChip(
                          label: Text('★ $rating+'),
                          selected: isSelected,
                          onSelected: (val) {
                            setModalState(() => _minRating = rating);
                            setState(() => _minRating = rating);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text('Minimum Experience', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Row(
                    children: [1, 5, 8, 12].map((exp) {
                      final isSelected = _minExperience == exp;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8, top: 8),
                        child: ChoiceChip(
                          label: Text('$exp+ Years'),
                          selected: isSelected,
                          onSelected: (val) {
                            setModalState(() => _minExperience = exp);
                            setState(() => _minExperience = exp);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text('Gender Preference', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Row(
                    children: ['Any', 'Male', 'Female'].map((gender) {
                      final isSelected = _selectedGender == gender;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8, top: 8),
                        child: ChoiceChip(
                          label: Text(gender),
                          selected: isSelected,
                          onSelected: (val) {
                            setModalState(() => _selectedGender = gender);
                            setState(() => _selectedGender = gender);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setModalState(() {
                              _minRating = 4.0;
                              _minExperience = 0;
                              _selectedGender = 'Any';
                            });
                            setState(() {
                              _minRating = 4.0;
                              _minExperience = 0;
                              _selectedGender = 'Any';
                            });
                          },
                          child: const Text('Reset All'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Apply Filters'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final doctorProv = context.watch<DoctorProvider>();
    final doctors = doctorProv.doctors.where((d) {
      if (d.rating < _minRating) return false;
      if (d.experienceYears < _minExperience) return false;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Doctors'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: AppColors.primary),
            onPressed: _showFilterModal,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 12),
              DocDashTextField(
                hintText: 'Search by doctor name, specialty, or clinic...',
                controller: _searchController,
                prefixIcon: Icons.search_rounded,
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          doctorProv.search('');
                        },
                      )
                    : null,
                onChanged: (q) => doctorProv.search(q),
              ),
              const SizedBox(height: 16),

              // Filter info tag
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${doctors.length} Doctors Available',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: _showFilterModal,
                    child: Row(
                      children: [
                        const Icon(Icons.filter_list_rounded, size: 16, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(
                          '★ $_minRating+ • $_minExperience+ Yrs',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Expanded(
                child: doctors.isEmpty
                    ? EmptyStateWidget(
                        title: 'No Doctors Found',
                        description: 'Try adjusting your search query or filter preferences.',
                        buttonText: 'Reset Search',
                        onButtonPressed: () {
                          _searchController.clear();
                          doctorProv.search('');
                          setState(() {
                            _minRating = 0;
                            _minExperience = 0;
                          });
                        },
                      )
                    : ListView.builder(
                        itemCount: doctors.length,
                        itemBuilder: (context, index) {
                          final doc = doctors[index];
                          return DoctorCard(
                            doctor: doc,
                            onTap: () => context.push('/doctor/${doc.id}'),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
