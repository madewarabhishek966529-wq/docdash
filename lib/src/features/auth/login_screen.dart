import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_text_styles.dart';
import '../../core/widgets/dp_button.dart';
import '../../state/auth_provider.dart';

/// The only entry point into the app for unauthenticated users.
///
/// There is no email/password form and no hardcoded demo account here –
/// tapping the button drives a real Google Sign-In flow that produces a
/// real Supabase session (see AuthService.signInWithGoogle).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  Future<void> _continueWithGoogle() async {
    final auth = context.read<AuthProvider>();
    final success = await auth.signInWithGoogle();

    if (!success && mounted && auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage!),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      auth.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.authGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            _buildDecorations(),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildBrand(),
                            const SizedBox(height: 48),
                            _buildCard(),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDecorations() {
    return Stack(
      children: [
        Positioned(
          top: -40,
          right: -40,
          child: _blob(160, Colors.white.withValues(alpha: 0.07)),
        ),
        Positioned(
          bottom: 80,
          right: -20,
          child: _blob(100, AppColors.orange.withValues(alpha: 0.5)),
        ),
        Positioned(
          bottom: -30,
          left: 40,
          child: _blob(140, AppColors.primaryLight.withValues(alpha: 0.3)),
        ),
      ],
    );
  }

  Widget _blob(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );

  Widget _buildBrand() {
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.3),
              width: 1.5,
            ),
          ),
          child: const Icon(
            Icons.local_hospital_rounded,
            size: 46,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          "DOCTOR'S POINT",
          textAlign: TextAlign.center,
          style: AppTextStyles.displayMedium.copyWith(
            color: Colors.white,
            letterSpacing: 2,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Your Health, Our Priority',
          style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Welcome',
            textAlign: TextAlign.center,
            style: AppTextStyles.headingMedium.copyWith(
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sign in to book and manage your appointments',
            textAlign: TextAlign.center,
            style:
                AppTextStyles.bodySmall.copyWith(color: AppColors.textLight),
          ),
          const SizedBox(height: 28),
          Consumer<AuthProvider>(
            builder: (_, auth, __) => DPButton(
              label: 'Continue with Google',
              variant: DPButtonVariant.outline,
              isLoading: auth.isLoading,
              leading: const _GoogleLogo(),
              foregroundColor: AppColors.textDark,
              backgroundColor: AppColors.border,
              onPressed: _continueWithGoogle,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'By continuing you agree to our Terms of Service and '
            'Privacy Policy.',
            textAlign: TextAlign.center,
            style: AppTextStyles.captionText.copyWith(
              color: AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }
}

/// Minimal, dependency-free Google "G" logo drawn with paths so we don't
/// need to bundle an image asset just for the button icon.
class _GoogleLogo extends StatelessWidget {
  const _GoogleLogo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = w * 0.22;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      w - stroke,
      h - stroke,
    );

    // Red arc
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, _deg(-90), _deg(-90), false, paint);
    // Blue arc
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, _deg(0), _deg(90), false, paint);
    // Green arc
    paint.color = const Color(0xFF34A853);
    paint.strokeCap = StrokeCap.round;
    canvas.drawArc(rect, _deg(90), _deg(70), false, paint);
    // Yellow arc
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, _deg(160), _deg(70), false, paint);

    // Horizontal bar of the "G"
    final barPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF4285F4);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.5, h * 0.42, w * 0.46, h * 0.16),
      barPaint,
    );
  }

  double _deg(double degrees) => degrees * 3.1415926535 / 180;

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
