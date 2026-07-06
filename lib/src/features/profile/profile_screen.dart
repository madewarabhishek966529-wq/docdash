import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_text_styles.dart';
import '../../core/widgets/dp_button.dart';
import '../../core/widgets/dp_text_field.dart';
import '../../state/auth_provider.dart';
import '../../models/user_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _nameCtrl.text = user.name;
      _emailCtrl.text = user.email;
      _phoneCtrl.text = user.phone;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final auth = context.read<AuthProvider>();
    final updated = auth.user!.copyWith(
      name: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
    );
    await auth.updateProfile(updated);
    if (mounted) {
      setState(() {
        _isSaving = false;
        _isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Profile', style: AppTextStyles.headingSmall),
        actions: [
          TextButton(
            onPressed: () => setState(() => _isEditing = !_isEditing),
            child: Text(
              _isEditing ? 'Cancel' : 'Edit',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.blue),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildProfileHeader(user),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DPTextField(
                    controller: _nameCtrl,
                    label: 'Name',
                    prefixIcon: const Icon(Icons.person_outlined),
                    enabled: _isEditing,
                  ),
                  const SizedBox(height: 16),
                  DPTextField(
                    controller: _emailCtrl,
                    label: 'Email',
                    prefixIcon: const Icon(Icons.email_outlined),
                    enabled: false,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  DPTextField(
                    controller: _phoneCtrl,
                    label: 'Mobile Number',
                    prefixIcon: const Icon(Icons.phone_outlined),
                    enabled: _isEditing,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  DPTextField(
                    controller: TextEditingController(
                        text: 'Kuasha, Khulna, Bangladesh'),
                    label: 'Location',
                    prefixIcon: const Icon(Icons.location_on_outlined),
                    enabled: false,
                  ),
                  if (_isEditing) ...[
                    const SizedBox(height: 24),
                    DPButton(
                      label: 'Save Changes',
                      isLoading: _isSaving,
                      onPressed: _save,
                    ),
                  ],
                  const SizedBox(height: 28),
                  _buildMenuItems(context, auth),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(UserModel? user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.blue, AppColors.blueLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 44,
                backgroundColor: Colors.white,
                child: user != null
                    ? Text(
                        _initials(user.name),
                        style: AppTextStyles.headingLarge
                            .copyWith(color: AppColors.blue),
                      )
                    : const Icon(Icons.person_rounded,
                        size: 44, color: AppColors.blue),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt_rounded,
                      size: 14, color: AppColors.blue),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            user?.name ?? 'User',
            style: AppTextStyles.headingSmall.copyWith(color: Colors.white),
          ),
          Text(
            user?.email ?? '',
            style: AppTextStyles.bodySmall.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.substring(0, 2).toUpperCase();
  }

  Widget _buildMenuItems(BuildContext context, AuthProvider auth) {
    return Column(
      children: [
        _MenuItem(
          icon: Icons.calendar_today_rounded,
          label: 'My Appointment',
          onTap: () => context.go('/appointments'),
        ),
        _MenuItem(
          icon: Icons.settings_rounded,
          label: 'Settings',
          onTap: () => context.push('/settings'),
        ),
        _MenuItem(
          icon: Icons.logout_rounded,
          label: 'Log Out',
          color: AppColors.error,
          onTap: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                title: const Text('Log Out'),
                content: const Text(
                    'Are you sure you want to log out?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: TextButton.styleFrom(
                        foregroundColor: AppColors.error),
                    child: const Text('Log Out'),
                  ),
                ],
              ),
            );
            if (confirm == true && context.mounted) {
              auth.signOut();
            }
          },
        ),
      ],
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textDark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: c.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: c, size: 20),
            ),
            const SizedBox(width: 14),
            Text(label,
                style: AppTextStyles.titleSmall.copyWith(color: c)),
            const Spacer(),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: c.withValues(alpha: 0.5)),
          ],
        ),
      ),
    );
  }
}
