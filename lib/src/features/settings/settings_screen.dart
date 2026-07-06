import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_text_styles.dart';
import '../../state/notification_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Settings', style: AppTextStyles.headingSmall),
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, prov, _) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _SettingsTile(
                icon: Icons.notifications_rounded,
                iconColor: AppColors.blue,
                label: 'Notifications',
                value: prov.notificationsEnabled,
                onChanged: prov.toggleNotifications,
              ),
              _SettingsTile(
                icon: Icons.message_rounded,
                iconColor: AppColors.primaryLight,
                label: 'Message Option',
                value: prov.messageEnabled,
                onChanged: prov.toggleMessage,
              ),
              _SettingsTile(
                icon: Icons.phone_rounded,
                iconColor: AppColors.orange,
                label: 'Call Option',
                value: prov.callEnabled,
                onChanged: prov.toggleCall,
              ),
              _SettingsTile(
                icon: Icons.videocam_rounded,
                iconColor: AppColors.error,
                label: 'Video Call Option',
                value: prov.videoCallEnabled,
                onChanged: prov.toggleVideoCall,
              ),
              const SizedBox(height: 32),
              _infoTile(
                icon: Icons.info_outline_rounded,
                label: 'App Version',
                value: '1.0.0',
              ),
              _infoTile(
                icon: Icons.privacy_tip_outlined,
                label: 'Privacy Policy',
                value: '',
                showArrow: true,
              ),
              _infoTile(
                icon: Icons.description_outlined,
                label: 'Terms of Service',
                value: '',
                showArrow: true,
              ),
              const SizedBox(height: 32),
              Center(
                child: Column(
                  children: [
                    Text(
                      "Doctor's Point",
                      style: AppTextStyles.titleMedium.copyWith(
                          color: AppColors.textLight),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () {},
                      child: Text(
                        'Visit site',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.blue,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String label,
    required String value,
    bool showArrow = false,
  }) {
    return Container(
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
          Icon(icon, size: 22, color: AppColors.textLight),
          const SizedBox(width: 14),
          Text(label, style: AppTextStyles.titleSmall),
          const Spacer(),
          if (value.isNotEmpty)
            Text(value, style: AppTextStyles.bodyMedium),
          if (showArrow)
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: AppColors.textLight),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final bool value;
  final void Function(bool) onChanged;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: AppTextStyles.titleSmall)),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.blue,
            trackColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppColors.blue.withValues(alpha: 0.4);
              }
              return null;
            }),
          ),
        ],
      ),
    );
  }
}
