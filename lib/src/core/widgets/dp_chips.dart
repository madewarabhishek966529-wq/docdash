import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_text_styles.dart';
import '../../models/models.dart';

class DPCategoryChip extends StatelessWidget {
  final CategoryModel category;
  final bool isSelected;
  final VoidCallback onTap;

  const DPCategoryChip({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  IconData get _icon {
    switch (category.iconName) {
      case 'pediatrics':
        return Icons.child_care_rounded;
      case 'neurology':
        return Icons.psychology_rounded;
      case 'cardiology':
        return Icons.favorite_rounded;
      case 'prosthetics':
        return Icons.accessible_rounded;
      case 'dentistry':
        return Icons.medical_services_rounded;
      case 'orthopedics':
        return Icons.sports_handball_rounded;
      case 'dermatology':
        return Icons.face_retouching_natural_rounded;
      case 'psychiatry':
        return Icons.self_improvement_rounded;
      default:
        return Icons.local_hospital_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.blue : Colors.white,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: isSelected ? AppColors.blue : AppColors.border,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.blue.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _icon,
              size: 16,
              color: isSelected ? Colors.white : AppColors.primary,
            ),
            const SizedBox(width: 6),
            Text(
              category.name,
              style: AppTextStyles.labelMedium.copyWith(
                color: isSelected ? Colors.white : AppColors.textDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DPTimeSlotChip extends StatelessWidget {
  final TimeSlotModel slot;
  final bool isSelected;
  final VoidCallback? onTap;

  const DPTimeSlotChip({
    super.key,
    required this.slot,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = !slot.isAvailable;
    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.blue
              : isDisabled
                  ? AppColors.background
                  : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? AppColors.blue
                : isDisabled
                    ? AppColors.border
                    : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.blue.withValues(alpha: 0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          slot.label,
          style: AppTextStyles.labelMedium.copyWith(
            color: isSelected
                ? Colors.white
                : isDisabled
                    ? AppColors.textHint
                    : AppColors.textDark,
            fontSize: 12,
            decoration: isDisabled ? TextDecoration.lineThrough : null,
          ),
        ),
      ),
    );
  }
}

class DPAppointmentCard extends StatelessWidget {
  final String date;
  final String time;
  final String doctor;
  final String type;
  final String place;
  final bool isCancelled;
  final bool isPast;
  final VoidCallback? onCancel;
  final VoidCallback? onReschedule;

  const DPAppointmentCard({
    super.key,
    required this.date,
    required this.time,
    required this.doctor,
    required this.type,
    required this.place,
    this.isCancelled = false,
    this.isPast = false,
    this.onCancel,
    this.onReschedule,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _infoItem('Date', date),
              ),
              Expanded(
                child: _infoItem('Time', time),
              ),
              Expanded(
                child: _infoItem('Doctor', doctor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Appointment Type',
                        style: AppTextStyles.captionText),
                    Text(type, style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.textDark,
                      fontSize: 12,
                    )),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Place', style: AppTextStyles.captionText),
                    Text(place, style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.textDark,
                      fontSize: 12,
                    )),
                  ],
                ),
              ),
              if (!isPast)
                _actionButton(
                  label: 'Cancel',
                  color: AppColors.error,
                  onTap: onCancel,
                  isCancelled: isCancelled,
                )
              else
                _actionButton(
                  label: 'Reschedule',
                  color: AppColors.blue,
                  onTap: onReschedule,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.captionText),
        Text(value,
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.textDark,
              fontSize: 12,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
      ],
    );
  }

  Widget _actionButton({
    required String label,
    required Color color,
    VoidCallback? onTap,
    bool isCancelled = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isCancelled ? Colors.grey : color,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          isCancelled ? 'Cancelled' : label,
          style: AppTextStyles.labelSmall.copyWith(
            color: Colors.white,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
