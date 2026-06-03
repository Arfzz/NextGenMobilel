import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../core/services/chat_service.dart';
import '../../core/models/chat_models.dart';
import '../../core/storage/token_storage.dart';

/// Mentor Chat Room Page — Figma node 320:1213 ("Chat Detail").
/// Menampilkan percakapan antara mentor dan seorang peserta.
class MentorChatRoomPage extends StatefulWidget {
  final String studentName;
  final String conversationId;

  const MentorChatRoomPage({
    super.key,
    required this.studentName,
    required this.conversationId,
  });

  @override
  State<MentorChatRoomPage> createState() => _MentorChatRoomPageState();
}

class _MentorChatRoomPageState extends State<MentorChatRoomPage> {
  static const Color _navy = Color(0xFF132440);
  static const Color _teal = Color(0xFF016178);

  final _chatService = ChatService();
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  List<MessageModel> _messages = [];
  bool _isLoading = true;
  String? _myUserId;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _myUserId = await TokenStorage.getUserId();
    await _loadMessages();
    // Simple polling every 5 seconds
    if (mounted) {
      Future.delayed(const Duration(seconds: 5), _poll);
    }
  }

  Future<void> _poll() async {
    if (!mounted) return;
    await _loadMessages();
    Future.delayed(const Duration(seconds: 5), _poll);
  }

  Future<void> _loadMessages() async {
    final result = await _chatService.getChatRoom(widget.conversationId);
    if (!mounted) return;
    setState(() {
      _messages  = (result?['messages'] as List<MessageModel>?) ?? [];
      _isLoading = false;
    });
    // Auto-scroll to bottom
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(
            _scrollController.position.maxScrollExtent);
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    _messageController.clear();

    await _chatService.sendMessage(widget.conversationId, text);
    await _loadMessages();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    return Scaffold(
      backgroundColor: const Color(0xFFEAF2FF),
      body: Stack(
        children: [
          // ── Gradient header + backgroundBaru.png ──
          Positioned(
            left: 0, right: 0, top: 0,
            height: sy(135),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-0.00, 0.37),
                  end: Alignment(1.00, 0.63),
                  colors: [_navy, _teal],
                ),
              ),
              child: Image.asset(
                'assets/images/backgroundBaru.png',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
          ),

          // ── NEXTGEN logo ──
          Positioned(
            left: sx(20), top: sy(55),
            child: Image.asset(
              'assets/images/logoBaru.png',
              width: sx(84), height: sy(28.33),
              fit: BoxFit.contain,
            ),
          ),

          // ── Header action icons ──
          Positioned(
            left: sx(325), top: sy(58),
            child: Icon(Icons.notifications_outlined,
                size: sx(24), color: Colors.white),
          ),
          Positioned(
            left: sx(357), top: sy(58),
            child: Icon(Icons.logout_outlined,
                size: sx(25), color: Colors.white),
          ),

          // ── "← [avatar] Name" header row ──
          Positioned(
            left: sx(13), top: sy(105),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.arrow_back_ios_new,
                      size: sx(18), color: Colors.white),
                ),
                SizedBox(width: sx(8)),
                Container(
                  width: sx(28), height: sx(28),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: AssetImage('assets/images/avatar_profile.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(width: sx(8)),
                Text(
                  widget.studentName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: sx(12),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // ── Chat bubbles ──
          Positioned(
            left: sx(20), right: sx(20),
            top: sy(145),
            bottom: sy(874 - 770),
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF016178)))
                : ListView.separated(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    itemCount: _messages.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final msg = _messages[i];
                      final isMe = msg.senderId == _myUserId;
                      return _ChatBubble(
                        text: msg.content,
                        time: msg.timeLabel,
                        isMe: isMe,
                        sx: sx, sy: sy,
                      );
                    },
                  ),
          ),

          // ── Input bar ──
          Positioned(
            left: sx(20), right: sx(20),
            bottom: sy(874 - 790),
            child: Row(
              children: [
                // White pill text field
                Expanded(
                  child: Container(
                    height: sy(38),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(sx(20)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x12000000),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        SizedBox(width: sx(16)),
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            style: TextStyle(
                              color: const Color(0xFF132440),
                              fontSize: sx(10),
                              fontFamily: 'Poppins',
                            ),
                            decoration: InputDecoration(
                              hintText: 'Ketik di sini...',
                              hintStyle: TextStyle(
                                color: Colors.black.withValues(alpha: 0.28),
                                fontSize: sx(10),
                                fontFamily: 'Poppins',
                              ),
                              border: InputBorder.none,
                            ),
                            onSubmitted: (_) => _sendMessage(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: sx(8)),
                // Send button
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    width: sx(38), height: sx(38),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment(0.03, -0.06),
                        end: Alignment(0.95, 1.41),
                        colors: [_navy, _teal],
                      ),
                    ),
                    child: Center(
                      child: Icon(Icons.send_rounded,
                          size: sx(18), color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Bottom navbar ──
          AppBottomNavBar(
            activeItem: NavItem.chat,
            showFab: false,
            onItemTap: (item) {
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

// ─── Chat Bubble ──────────────────────────────────────
class _ChatBubble extends StatelessWidget {
  final String text;
  final String time;
  final bool isMe;
  final double Function(double) sx;
  final double Function(double) sy;

  const _ChatBubble({
    required this.text,
    required this.time,
    required this.isMe,
    required this.sx,
    required this.sy,
  });

  static const Color _teal = Color(0xFF016178);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: sx(250)),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: sx(14), vertical: sy(10)),
          decoration: BoxDecoration(
            color: isMe ? _teal : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(sx(16)),
              topRight: Radius.circular(sx(16)),
              bottomLeft: isMe ? Radius.circular(sx(16)) : Radius.circular(sx(4)),
              bottomRight: isMe ? Radius.circular(sx(4)) : Radius.circular(sx(16)),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x10000000),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: TextStyle(
                  color: isMe ? Colors.white : const Color(0xFF132440),
                  fontSize: sx(10),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: sy(3)),
              Text(
                time,
                style: TextStyle(
                  color: isMe
                      ? Colors.white.withValues(alpha: 0.55)
                      : Colors.black.withValues(alpha: 0.30),
                  fontSize: sx(7),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
