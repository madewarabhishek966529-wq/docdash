import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_text_styles.dart';
import '../../models/user_model.dart';
import 'dp_avatar.dart';

class DPStarRating extends StatelessWidget {
  final double rating;
  final double size;
  final bool showLabel;

  const DPStarRating({
    super.key,
    required this.rating,
    this.size = 14,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(5, (i) {
          final filled = i < rating.floor();
          final half = !filled && i < rating;
          return Icon(
            filled
                ? Icons.star_rounded
                : half
                    ? Icons.star_half_rounded
                    : Icons.star_outline_rounded,
            color: AppColors.star,
            size: size,
          );
        }),
        if (showLabel) ...[
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: AppTextStyles.labelSmall
                .copyWith(color: AppColors.textMedium, fontSize: size - 1),
          ),
        ],
      ],
    );
  }
}

class DPDoctorCard extends StatelessWidget {
  final UserModel doctor;
  final VoidCallback onTap;
  final bool showIndex;
  final int? index;

  const DPDoctorCard({
    super.key,
    required this.doctor,
    required this.onTap,
    this.showIndex = false,
    this.index,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showIndex && index != null) ...[
              Text(
                index!.toString().padLeft(2, '0'),
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.blue,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Center(
              child: DPDoctorAvatar(name: doctor.name, size: 64),
            ),
            const SizedBox(height: 10),
            Text(
              doctor.name,
              style: AppTextStyles.titleSmall.copyWith(fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              doctor.specialization ?? '',
              style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            DPStarRating(rating: doctor.rating, size: 12, showLabel: false),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Experience',
                          style: AppTextStyles.captionText.copyWith(fontSize: 9)),
                      Text('${doctor.experienceYears} Years',
                          style: AppTextStyles.labelSmall
                              .copyWith(color: AppColors.textDark, fontSize: 11)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Patients',
                          style: AppTextStyles.captionText.copyWith(fontSize: 9)),
                      Text(doctor.formattedPatients,
                          style: AppTextStyles.labelSmall
                              .copyWith(color: AppColors.textDark, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class DPDoctorListTile extends StatelessWidget {
  final UserModel doctor;
  final VoidCallback onTap;

  const DPDoctorListTile({
    super.key,
    required this.doctor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            DPDoctorAvatar(name: doctor.name, size: 56),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(doctor.name, style: AppTextStyles.titleSmall),
                  Text(doctor.specialization ?? '',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.blue,
                        fontSize: 12,
                      )),
                  const SizedBox(height: 4),
                  DPStarRating(rating: doctor.rating, size: 13),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded,
                          size: 12, color: AppColors.textLight),
                      const SizedBox(width: 3),
                      Text('12:05pm - 4:30pm',
                          style: AppTextStyles.captionText),
                      const SizedBox(width: 8),
                      const Icon(Icons.location_on_outlined,
                          size: 12, color: AppColors.textLight),
                      const SizedBox(width: 2),
                      Flexible(
                        child: Text(
                          doctor.hospital ?? '',
                          style: AppTextStyles.captionText,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.more_vert_rounded,
                color: AppColors.textLight, size: 20),
          ],
        ),
      ),
    );
  }
}
