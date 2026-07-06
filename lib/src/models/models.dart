class CategoryModel {
  final String id;
  final String name;
  final String iconName;
  final int doctorCount;
  final String colorHex;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.iconName,
    required this.doctorCount,
    required this.colorHex,
  });
}

class MessageModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime timestamp;
  final bool isRead;

  const MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.timestamp,
    this.isRead = false,
  });
}

class ConversationModel {
  final String id;
  final String doctorId;
  final String doctorName;
  final String? doctorImageUrl;
  final String doctorSpecialization;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final List<MessageModel> messages;

  const ConversationModel({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    this.doctorImageUrl,
    required this.doctorSpecialization,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
    this.messages = const [],
  });
}

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final bool isRead;
  final String type; // 'reminder', 'booking', 'cancellation', 'update'

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isRead = false,
    required this.type,
  });
}

class TimeSlotModel {
  final String id;
  final String label; // e.g. "10:10 am - 11:30 am"
  final String startTime;
  final String endTime;
  final String period; // 'morning', 'afternoon', 'evening'
  final bool isAvailable;

  const TimeSlotModel({
    required this.id,
    required this.label,
    required this.startTime,
    required this.endTime,
    required this.period,
    this.isAvailable = true,
  });
}
