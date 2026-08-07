import 'package:flutter/material.dart';
import '../app_colors.dart';
import 'docdash_glass_card.dart';

enum RecordCategory { prescription, labReport, xray, vaccination, certificate }

class MedicalRecordModel {
  final String id;
  final String title;
  final RecordCategory category;
  final String doctorName;
  final DateTime date;
  final String fileSize;
  final String fileFormat;

  const MedicalRecordModel({
    required this.id,
    required this.title,
    required this.category,
    required this.doctorName,
    required this.date,
    required this.fileSize,
    required this.fileFormat,
  });
}

class MedicalRecordCard extends StatelessWidget {
  final MedicalRecordModel record;
  final VoidCallback onTap;
  final VoidCallback onDownload;
  final VoidCallback onShare;

  const MedicalRecordCard({
    super.key,
    required this.record,
    required this.onTap,
    required this.onDownload,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DocDashGlassCard(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _getCategoryColor(record.category).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              _getCategoryIcon(record.category),
              color: _getCategoryColor(record.category),
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${record.doctorName} • ${record.date.day}/${record.date.month}/${record.date.year}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightDivider,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${record.fileFormat.toUpperCase()} • ${record.fileSize}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.download_rounded, color: AppColors.primary, size: 22),
            onPressed: onDownload,
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, size: 20),
            onPressed: onShare,
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(RecordCategory cat) {
    switch (cat) {
      case RecordCategory.prescription:
        return Icons.medical_services_outlined;
      case RecordCategory.labReport:
        return Icons.science_outlined;
      case RecordCategory.xray:
        return Icons.portrait_outlined;
      case RecordCategory.vaccination:
        return Icons.vaccines_outlined;
      case RecordCategory.certificate:
        return Icons.card_membership_outlined;
    }
  }

  Color _getCategoryColor(RecordCategory cat) {
    switch (cat) {
      case RecordCategory.prescription:
        return AppColors.primary;
      case RecordCategory.labReport:
        return AppColors.secondary;
      case RecordCategory.xray:
        return AppColors.warning;
      case RecordCategory.vaccination:
        return AppColors.accent;
      case RecordCategory.certificate:
        return Colors.purple;
    }
  }
}
