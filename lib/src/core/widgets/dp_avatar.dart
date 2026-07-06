import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_text_styles.dart';

class DPAvatar extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final double radius;
  final Color? backgroundColor;

  const DPAvatar({
    super.key,
    this.imageUrl,
    required this.name,
    this.radius = 24,
    this.backgroundColor,
  });

  String get _initials {
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor ?? AppColors.primaryContainer,
      backgroundImage: imageUrl != null && imageUrl!.isNotEmpty
          ? NetworkImage(imageUrl!)
          : null,
      child: (imageUrl == null || imageUrl!.isEmpty)
          ? Text(
              _initials,
              style: AppTextStyles.titleSmall.copyWith(
                color: AppColors.primary,
                fontSize: radius * 0.55,
              ),
            )
          : null,
    );
  }
}

class DPDoctorAvatar extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final double size;

  const DPDoctorAvatar({
    super.key,
    this.imageUrl,
    required this.name,
    this.size = 56,
  });

  String get _initials {
    final parts = name.replaceFirst('Dr. ', '').trim().split(' ');
    if (parts.isEmpty) return 'DR';
    if (parts.length == 1) return parts[0].substring(0, 2).toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: const LinearGradient(
          colors: [Color(0xFFE8F5FE), Color(0xFFD1ECF9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          _initials,
          style: AppTextStyles.titleMedium.copyWith(
            color: AppColors.blue,
            fontSize: size * 0.32,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
