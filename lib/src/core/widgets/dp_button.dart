import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_text_styles.dart';

enum DPButtonVariant { primary, secondary, outline, ghost }

class DPButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final DPButtonVariant variant;
  final bool isLoading;
  final Widget? leading;
  final double? width;
  final double height;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const DPButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = DPButtonVariant.primary,
    this.isLoading = false,
    this.leading,
    this.width,
    this.height = 52,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: _buildButton(),
    );
  }

  Widget _buildButton() {
    switch (variant) {
      case DPButtonVariant.primary:
        return ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor ?? AppColors.blue,
            foregroundColor: foregroundColor ?? Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: _buildChild(Colors.white),
        );
      case DPButtonVariant.secondary:
        return ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor ?? AppColors.primaryLight,
            foregroundColor: foregroundColor ?? Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: _buildChild(Colors.white),
        );
      case DPButtonVariant.outline:
        return OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: foregroundColor ?? AppColors.blue,
            side: BorderSide(color: backgroundColor ?? AppColors.blue, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: _buildChild(foregroundColor ?? AppColors.blue),
        );
      case DPButtonVariant.ghost:
        return TextButton(
          onPressed: isLoading ? null : onPressed,
          style: TextButton.styleFrom(
            foregroundColor: foregroundColor ?? AppColors.blue,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: _buildChild(foregroundColor ?? AppColors.blue),
        );
    }
  }

  Widget _buildChild(Color color) {
    if (isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: color,
        ),
      );
    }
    if (leading != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          leading!,
          const SizedBox(width: 8),
          Text(label, style: AppTextStyles.buttonText.copyWith(color: color)),
        ],
      );
    }
    return Text(label, style: AppTextStyles.buttonText.copyWith(color: color));
  }
}
