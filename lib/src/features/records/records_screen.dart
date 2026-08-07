import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/widgets/docdash_button.dart';
import '../../core/widgets/docdash_text_field.dart';
import '../../core/widgets/medical_record_card.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  RecordCategory _selectedCategory = RecordCategory.prescription;

  final List<MedicalRecordModel> _sampleRecords = [
    MedicalRecordModel(
      id: 'rec_1',
      title: 'Blood Pressure & Lipid Profile',
      category: RecordCategory.labReport,
      doctorName: 'Dr. Sarah Jenkins',
      date: DateTime.now().subtract(const Duration(days: 3)),
      fileSize: '1.8 MB',
      fileFormat: 'pdf',
    ),
    MedicalRecordModel(
      id: 'rec_2',
      title: 'Cardiovascular ECG Report',
      category: RecordCategory.xray,
      doctorName: 'Dr. Sarah Jenkins',
      date: DateTime.now().subtract(const Duration(days: 10)),
      fileSize: '4.2 MB',
      fileFormat: 'png',
    ),
    MedicalRecordModel(
      id: 'rec_3',
      title: 'Daily Medication Prescription',
      category: RecordCategory.prescription,
      doctorName: 'Dr. Robert Fox',
      date: DateTime.now().subtract(const Duration(days: 15)),
      fileSize: '850 KB',
      fileFormat: 'pdf',
    ),
    MedicalRecordModel(
      id: 'rec_4',
      title: 'COVID-19 Booster Vaccination Certificate',
      category: RecordCategory.vaccination,
      doctorName: 'Stanford Health Center',
      date: DateTime.now().subtract(const Duration(days: 45)),
      fileSize: '1.2 MB',
      fileFormat: 'pdf',
    ),
    MedicalRecordModel(
      id: 'rec_5',
      title: 'Medical Fitness Certificate',
      category: RecordCategory.certificate,
      doctorName: 'Dr. Emily Watson',
      date: DateTime.now().subtract(const Duration(days: 60)),
      fileSize: '920 KB',
      fileFormat: 'pdf',
    ),
  ];

  void _showUploadModal() {
    final titleController = TextEditingController();
    RecordCategory chosenCategory = RecordCategory.prescription;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Upload Medical Record', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DocDashTextField(
                    labelText: 'Document Title',
                    hintText: 'e.g. Annual Blood Test 2026',
                    controller: titleController,
                    prefixIcon: Icons.description_outlined,
                  ),
                  const SizedBox(height: 16),
                  const Text('Category', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: RecordCategory.values.map((cat) {
                      final isSelected = chosenCategory == cat;
                      return ChoiceChip(
                        label: Text(_getCategoryLabel(cat)),
                        selected: isSelected,
                        onSelected: (val) => setModalState(() => chosenCategory = cat),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  DocDashButton(
                    text: 'Select PDF or Image File',
                    variant: DocDashButtonVariant.outlined,
                    icon: Icons.upload_file_rounded,
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Document encrypted and uploaded to DocDash secure vault!'),
                          backgroundColor: AppColors.accent,
                        ),
                      );
                    },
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
    final filtered = _sampleRecords.where((r) => r.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Records'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              // Category Tabs Bar
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: RecordCategory.values.map((cat) {
                    final isSelected = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        selected: isSelected,
                        showCheckmark: false,
                        label: Text(_getCategoryLabel(cat)),
                        onSelected: (val) => setState(() => _selectedCategory = cat),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                '${filtered.length} Documents in ${_getCategoryLabel(_selectedCategory)}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'No records found in this category.',
                          style: TextStyle(color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final rec = filtered[index];
                          return MedicalRecordCard(
                            record: rec,
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Opening ${rec.title}...')),
                              );
                            },
                            onDownload: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Downloading ${rec.title}...'), backgroundColor: AppColors.primary),
                              );
                            },
                            onShare: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Secure document link copied!'), backgroundColor: AppColors.secondary),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showUploadModal,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Upload Record', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  String _getCategoryLabel(RecordCategory cat) {
    switch (cat) {
      case RecordCategory.prescription:
        return 'Prescriptions';
      case RecordCategory.labReport:
        return 'Lab Reports';
      case RecordCategory.xray:
        return 'X-rays & Scans';
      case RecordCategory.vaccination:
        return 'Vaccinations';
      case RecordCategory.certificate:
        return 'Certificates';
    }
  }
}
