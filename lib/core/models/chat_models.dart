import '../models/user_model.dart';

// ── Chat Room ─────────────────────────────────────────────
// type: 'group' | 'private'
class ChatRoomModel {
  final String id;
  final String type; // 'group' | 'private'
  final String name;
  final String? beasiswaName;
  final String lastMessage;
  final String lastMessageAt;
  final List<String> participants;
  final int unreadCount;

  const ChatRoomModel({
    required this.id,
    required this.type,
    required this.name,
    this.beasiswaName,
    required this.lastMessage,
    required this.lastMessageAt,
    required this.participants,
    this.unreadCount = 0,
  });

  bool get isGroup => type == 'group';
  bool get hasUnread => unreadCount > 0;

  factory ChatRoomModel.fromJson(Map<String, dynamic> json) => ChatRoomModel(
        id: json['id']?.toString() ?? '',
        type: json['type']?.toString() ?? 'private',
        name: json['name']?.toString() ?? '',
        beasiswaName: json['beasiswa_name']?.toString(),
        lastMessage: json['last_message']?.toString() ?? '',
        lastMessageAt: json['last_message_at']?.toString() ?? '',
        participants: (json['participants'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      );

  String get timeLabel {
    if (lastMessageAt.isEmpty) return '';
    try {
      final dt = DateTime.parse(lastMessageAt).toLocal();
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    } catch (_) {
      return '';
    }
  }
}

// ── Chat Room Message ─────────────────────────────────────
class ChatRoomMessage {
  final String id;
  final String roomId;
  final String senderId;
  final String senderName;
  final String senderRole;
  final String content;
  final String createdAt;

  const ChatRoomMessage({
    required this.id,
    required this.roomId,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.content,
    required this.createdAt,
  });

  factory ChatRoomMessage.fromJson(Map<String, dynamic> json) {
    final sender = json['sender'] as Map<String, dynamic>? ?? {};
    return ChatRoomMessage(
      id: json['id']?.toString() ?? '',
      roomId: json['room_id']?.toString() ?? '',
      senderId: json['sender_id']?.toString() ?? '',
      senderName: sender['name']?.toString() ?? 'Unknown',
      senderRole: sender['role']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

  String get timeLabel {
    if (createdAt.isEmpty) return '';
    try {
      final dt = DateTime.parse(createdAt).toLocal();
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    } catch (_) {
      return '';
    }
  }
}

// ── Message (legacy — kept for backward compat) ───────────
class MessageModel {
  final String id;
  final String conversationId;
  final String senderId;
  final String content;
  final bool isRead;
  final String createdAt;

  const MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    required this.isRead,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
        id: json['id']?.toString() ?? '',
        conversationId: json['conversation_id']?.toString() ?? '',
        senderId: json['sender_id']?.toString() ?? '',
        content: json['content'] ?? '',
        isRead: json['is_read'] as bool? ?? false,
        createdAt: json['created_at'] ?? '',
      );

  String get timeLabel {
    if (createdAt.isEmpty) return '';
    try {
      final dt = DateTime.parse(createdAt).toLocal();
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h.$m';
    } catch (_) {
      return '';
    }
  }
}

// ── Conversation (legacy) ─────────────────────────────────
class ConversationModel {
  final String id;
  final UserModel? student;
  final UserModel? mentor;
  final String lastMessage;
  final String lastMessageAt;

  const ConversationModel({
    required this.id,
    this.student,
    this.mentor,
    required this.lastMessage,
    required this.lastMessageAt,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) =>
      ConversationModel(
        id: json['id']?.toString() ?? '',
        student: json['student'] != null
            ? UserModel.fromJson(json['student'])
            : null,
        mentor: json['mentor'] != null
            ? UserModel.fromJson(json['mentor'])
            : null,
        lastMessage: json['last_message'] ?? '',
        lastMessageAt: json['last_message_at'] ?? '',
      );

  String get timeLabel {
    if (lastMessageAt.isEmpty) return '';
    try {
      final dt = DateTime.parse(lastMessageAt).toLocal();
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    } catch (_) {
      return '';
    }
  }
}
