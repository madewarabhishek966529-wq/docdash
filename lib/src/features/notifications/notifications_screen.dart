import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/widgets/docdash_glass_card.dart';
import '../../state/notification_provider.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final notifProv = context.watch<NotificationProvider>();
    final notifs = notifProv.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (notifProv.hasUnread)
            TextButton(
              onPressed: () => notifProv.markAllAsRead(),
              child: const Text('Mark all as read', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      body: SafeArea(
        child: notifs.isEmpty
            ? Center(
                child: Text(
                  'No notifications yet!',
                  style: TextStyle(color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: notifs.length,
                itemBuilder: (context, index) {
                  final item = notifs[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: DocDashGlassCard(
                      padding: const EdgeInsets.all(16),
                      onTap: () => notifProv.markAsRead(item.id),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: _getNotificationColor(item.title).withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _getNotificationIcon(item.title),
                              color: _getNotificationColor(item.title),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: item.isRead ? FontWeight.w600 : FontWeight.bold,
                                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                        ),
                                      ),
                                    ),
                                    if (!item.isRead)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.body,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${item.timestamp.hour}:${item.timestamp.minute.toString().padLeft(2, '0')} AM',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  IconData _getNotificationIcon(String title) {
    if (title.toLowerCase().contains('appointment')) return Icons.event_rounded;
    if (title.toLowerCase().contains('prescription')) return Icons.medical_services_rounded;
    if (title.toLowerCase().contains('message') || title.toLowerCase().contains('doctor')) return Icons.chat_rounded;
    return Icons.lightbulb_rounded;
  }

  Color _getNotificationColor(String title) {
    if (title.toLowerCase().contains('appointment')) return AppColors.primary;
    if (title.toLowerCase().contains('prescription')) return AppColors.accent;
    if (title.toLowerCase().contains('message')) return AppColors.secondary;
    return AppColors.warning;
  }
}
