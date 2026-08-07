import 'package:flutter/material.dart';
import '../app_colors.dart';

enum DocDashButtonVariant { primary, secondary, outlined, gradient }

class DocDashButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final DocDashButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final double height;
  final double? width;
  final double borderRadius;

  const DocDashButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = DocDashButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.height = 54,
    this.width,
    this.borderRadius = 20,
  });

  @override
  State<DocDashButton> createState() => _DocDashButtonState();
}

class _DocDashButtonState extends State<DocDashButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 0.03,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null || widget.isLoading;

    Widget childContent = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.isLoading) ...[
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(width: 10),
        ] else if (widget.icon != null) ...[
          Icon(widget.icon, size: 20),
          const SizedBox(width: 8),
        ],
        Text(
          widget.text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );

    Decoration? containerDecoration;
    Color fgColor = Colors.white;

    switch (widget.variant) {
      case DocDashButtonVariant.primary:
        containerDecoration = BoxDecoration(
          color: isDisabled ? AppColors.lightTextMuted : AppColors.primary,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          boxShadow: isDisabled
              ? []
              : [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        );
        fgColor = Colors.white;
        break;

      case DocDashButtonVariant.gradient:
        containerDecoration = BoxDecoration(
          gradient: isDisabled
              ? null
              : const LinearGradient(
                  colors: AppColors.primaryGradient,
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
          color: isDisabled ? AppColors.lightTextMuted : null,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          boxShadow: isDisabled
              ? []
              : [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
        );
        fgColor = Colors.white;
        break;

      case DocDashButtonVariant.secondary:
        containerDecoration = BoxDecoration(
          color: isDisabled ? AppColors.lightTextMuted : AppColors.secondary,
          borderRadius: BorderRadius.circular(widget.borderRadius),
        );
        fgColor = Colors.white;
        break;

      case DocDashButtonVariant.outlined:
        final isDark = Theme.of(context).brightness == Brightness.dark;
        fgColor = isDark ? AppColors.primaryLight : AppColors.primary;
        containerDecoration = BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(
            color: isDisabled ? AppColors.lightTextMuted : fgColor,
            width: 1.5,
          ),
        );
        break;
    }

    return GestureDetector(
      onTapDown: (_) => !isDisabled ? _controller.forward() : null,
      onTapUp: (_) => !isDisabled ? _controller.reverse() : null,
      onTapCancel: () => !isDisabled ? _controller.reverse() : null,
      onTap: isDisabled ? null : widget.onPressed,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          height: widget.height,
          width: widget.width ?? double.infinity,
          decoration: containerDecoration,
          child: DefaultTextStyle(
            style: TextStyle(color: fgColor),
            child: IconTheme(
              data: IconThemeData(color: fgColor),
              child: childContent,
            ),
          ),
        ),
      ),
    );
  }
}
