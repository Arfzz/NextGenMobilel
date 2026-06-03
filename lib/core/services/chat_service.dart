import 'package:dio/dio.dart';
import '../network/api_client.dart';
import '../constants/api_constants.dart';
import '../models/chat_models.dart';

class ChatService {
  final _client = ApiClient();

  // ═══════════════════════════════════════════════════════
  // NEW — Room-based chat (group + private)
  // ═══════════════════════════════════════════════════════

  /// GET /chat/rooms — list all rooms for authenticated user
  Future<List<ChatRoomModel>> getRooms() async {
    try {
      final res = await _client.get(ApiConstants.chatRooms);
      final list = (res.data['rooms'] as List? ?? []);
      return list.map((e) => ChatRoomModel.fromJson(e)).toList();
    } on DioException {
      return [];
    }
  }

  /// POST /chat/rooms/private/{targetUserId} — open/create private room
  Future<ChatRoomModel?> openPrivateRoom(String targetUserId) async {
    try {
      final res = await _client.post(
        ApiConstants.chatOpenPrivate(targetUserId),
      );
      return ChatRoomModel.fromJson(res.data['room']);
    } on DioException {
      return null;
    }
  }

  /// GET /chat/rooms/{roomId}/messages — messages in a room
  Future<List<ChatRoomMessage>> getRoomMessages(String roomId) async {
    try {
      final res = await _client.get(ApiConstants.chatRoomMessages(roomId));
      final list = (res.data['messages'] as List? ?? []);
      return list.map((e) => ChatRoomMessage.fromJson(e)).toList();
    } on DioException {
      return [];
    }
  }

  /// POST /chat/rooms/{roomId}/messages — send to room
  Future<ChatRoomMessage?> sendRoomMessage(
      String roomId, String content) async {
    try {
      final res = await _client.post(
        ApiConstants.chatRoomSend(roomId),
        data: {'content': content},
      );
      return ChatRoomMessage.fromJson(res.data['data']);
    } on DioException {
      return null;
    }
  }

  // ═══════════════════════════════════════════════════════
  // LEGACY — Kept for backward compat with old UI files
  // ═══════════════════════════════════════════════════════

  Future<List<ConversationModel>> getConversations() async {
    try {
      final res = await _client.get(ApiConstants.conversations);
      final data = res.data as Map<String, dynamic>? ?? {};
      final list = data['conversations'] as List? ?? [];
      return list.map((e) => ConversationModel.fromJson(e)).toList();
    } on DioException {
      return [];
    }
  }

  Future<Map<String, dynamic>?> getChatRoom(String targetUserId) async {
    try {
      final res = await _client.get(
        ApiConstants.conversation(targetUserId),
      );
      final data = res.data as Map<String, dynamic>? ?? {};
      final messages = (data['messages'] as List? ?? [])
          .map((e) => MessageModel.fromJson(e))
          .toList();
      final conversation = data['conversation'] != null
          ? ConversationModel.fromJson(
              data['conversation'] as Map<String, dynamic>)
          : null;
      return {'conversation': conversation, 'messages': messages};
    } on DioException {
      return null;
    }
  }

  Future<MessageModel?> sendMessage(
      String targetUserId, String content) async {
    try {
      final res = await _client.post(
        ApiConstants.conversation(targetUserId),
        data: {'content': content},
      );
      final responseData = res.data as Map<String, dynamic>;
      final msgData =
          responseData['data'] as Map<String, dynamic>? ?? responseData;
      return MessageModel.fromJson(msgData);
    } on DioException {
      return null;
    }
  }
}
