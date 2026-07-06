import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_text_styles.dart';
import '../../state/notification_provider.dart';
import '../../models/models.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Notifications', style: AppTextStyles.headingSmall),
        actions: [
          Consumer<NotificationProvider>(
            builder: (_, prov, __) => TextButton(
              onPressed: prov.markAllRead,
              child: Text('Mark all read',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.blue)),
            ),
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, prov, _) {
          final today = prov.todayNotifications;
          final yesterday = prov.yesterdayNotifications;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (today.isNotEmpty) ...[
                Text('Today', style: AppTextStyles.headingSmall),
                const SizedBox(height: 12),
                ...today.map((n) => _NotificationItem(notification: n)),
              ],
              if (yesterday.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text('Yesterday', style: AppTextStyles.headingSmall),
                const SizedBox(height: 12),
                ...yesterday
                    .map((n) => _NotificationItem(notification: n)),
              ],
              if (today.isEmpty && yesterday.isEmpty)
                Center(
                  child: Column(
                    children: [
                      const SizedBox(height: 60),
                      const Icon(Icons.notifications_off_outlined,
                          size: 72, color: AppColors.textHint),
                      const SizedBox(height: 12),
                      Text('No notifications',
                          style: AppTextStyles.bodyMedium),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  final NotificationModel notification;
  const _NotificationItem({required this.notification});

  IconData get _icon {
    switch (notification.type) {
      case 'reminder':
        return Icons.alarm_rounded;
      case 'booking':
        return Icons.calendar_today_rounded;
      case 'cancellation':
        return Icons.cancel_outlined;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color get _iconColor {
    switch (notification.type) {
      case 'reminder':
        return AppColors.primaryLight;
      case 'booking':
        return AppColors.blue;
      case 'cancellation':
        return AppColors.error;
      default:
        return AppColors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeStr =
        DateFormat('HH:mm').format(notification.timestamp);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: notification.isRead
            ? Colors.white
            : AppColors.blue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: notification.isRead
            ? null
            : Border.all(color: AppColors.blue.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_icon, color: _iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(notification.title,
                    style: AppTextStyles.titleSmall.copyWith(fontSize: 13)),
                const SizedBox(height: 3),
                Text(
                  notification.body,
                  style: AppTextStyles.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(timeStr, style: AppTextStyles.captionText),
        ],
      ),
    );
  }
}
