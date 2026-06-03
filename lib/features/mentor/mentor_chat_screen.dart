import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../core/services/chat_service.dart';
import '../../core/models/chat_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mentor Chat Screen — matches Figma 402×874 (node 183:1808).
/// Dynamically loads chat messages from API using ChatService.
/// Requires [targetUserId] — the user to open conversation with.
class MentorChatScreen extends StatefulWidget {
  final String? targetUserId;
  final String? targetName;

  const MentorChatScreen({
    super.key,
    this.targetUserId,
    this.targetName,
  });

  @override
  State<MentorChatScreen> createState() => _MentorChatScreenState();
}

class _MentorChatScreenState extends State<MentorChatScreen> {
  final _chatService = ChatService();
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  List<MessageModel> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  String? _currentUserId;
  String? _displayName;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    // Get current user ID from shared_preferences (saved at login)
    final prefs = await SharedPreferences.getInstance();
    _currentUserId = prefs.getString('user_id');
    _displayName = widget.targetName;

    if (widget.targetUserId != null) {
      await _loadMessages();
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMessages() async {
    if (widget.targetUserId == null) return;

    final result = await _chatService.getChatRoom(widget.targetUserId!);
    if (!mounted) return;

    setState(() {
      if (result != null) {
        _messages = result['messages'] as List<MessageModel>? ?? [];
        final conv = result['conversation'] as ConversationModel?;
        // Infer display name if not passed
        if (_displayName == null && conv != null) {
          if (_currentUserId == conv.student?.id) {
            _displayName = conv.mentor?.name ?? 'Mentor';
          } else {
            _displayName = conv.student?.name ?? 'Peserta';
          }
        }
      }
      _isLoading = false;
    });

    _scrollToBottom();
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || widget.targetUserId == null || _isSending) return;

    setState(() => _isSending = true);
    _controller.clear();

    final msg = await _chatService.sendMessage(widget.targetUserId!, text);
    if (!mounted) return;

    if (msg != null) {
      setState(() {
        _messages.add(msg);
        _isSending = false;
      });
      _scrollToBottom();
    } else {
      setState(() => _isSending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mengirim pesan')),
      );
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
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
          // ── Gradient header ──
          Positioned(
            left: 0, right: 0, top: 0,
            height: sy(135),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-0.00, 0.37),
                  end: Alignment(1.00, 0.63),
                  colors: [Color(0xFF132440), Color(0xFF016178)],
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
            left: sx(20), top: sy(58),
            child: Image.asset(
              'assets/images/logoBaru.png',
              width: sx(84), height: sy(28.33),
              fit: BoxFit.contain,
            ),
          ),

          // ── Header icons ──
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

          // ── Back button ──
          Positioned(
            left: sx(13), top: sy(99),
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Icon(Icons.arrow_back_ios,
                  size: sx(24), color: Colors.white),
            ),
          ),

          // ── Mentor avatar + name ──
          Positioned(
            left: sx(45), top: sy(95),
            child: Container(
              width: sx(32), height: sx(32),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFEAF2FF),
              ),
              child: Icon(Icons.person, size: sx(20), color: const Color(0xFF016178)),
            ),
          ),
          Positioned(
            left: sx(85), top: sy(100),
            child: Text(
              _displayName ?? 'Mentor NextGen',
              style: TextStyle(
                color: Colors.white,
                fontSize: sx(14),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          // ── Chat messages area ──
          Positioned(
            left: 0, right: 0,
            top: sy(138),
            bottom: sy(80),
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF016178)),
                  )
                : _messages.isEmpty
                    ? Center(
                        child: Text(
                          widget.targetUserId == null
                              ? 'Pilih mentor untuk memulai chat'
                              : 'Belum ada pesan. Mulai percakapan!',
                          style: TextStyle(
                            color: const Color(0xFF016178).withValues(alpha: 0.6),
                            fontSize: sx(12),
                            fontFamily: 'Poppins',
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: EdgeInsets.symmetric(
                            horizontal: sx(16), vertical: sy(12)),
                        itemCount: _messages.length,
                        itemBuilder: (context, i) {
                          final msg = _messages[i];
                          final isMe = msg.senderId == _currentUserId;
                          return _buildBubble(sx, sy, msg, isMe);
                        },
                      ),
          ),

          // ── Bottom input bar ──
          Positioned(
            left: sx(20), right: sx(20),
            bottom: sy(90),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: sy(38),
                    decoration: ShapeDecoration(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(sx(24))),
                    ),
                    child: TextField(
                      controller: _controller,
                      style: TextStyle(
                        fontSize: sx(12),
                        fontFamily: 'Poppins',
                      ),
                      decoration: InputDecoration(
                        hintText: 'Ketik di sini...',
                        hintStyle: TextStyle(
                          color: const Color(0x66016178),
                          fontSize: sx(12),
                          fontFamily: 'Poppins',
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: sx(16), vertical: sy(10)),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                ),
                SizedBox(width: sx(8)),
                // Send button
                GestureDetector(
                  onTap: _isSending ? null : _sendMessage,
                  child: Container(
                    width: sx(38), height: sx(38),
                    decoration: const ShapeDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(0.03, -0.06),
                        end: Alignment(0.95, 1.41),
                        colors: [Color(0xFF132440), Color(0xFF016178)],
                      ),
                      shape: OvalBorder(),
                    ),
                    child: Center(
                      child: _isSending
                          ? SizedBox(
                              width: sx(18), height: sx(18),
                              child: const CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : Icon(Icons.send_rounded,
                              size: sx(21), color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Bottom navbar ──
          AppBottomNavBar(
            activeItem: NavItem.home,
            showFab: false,
            onItemTap: (item) {
              if (item == NavItem.home) {
                Navigator.popUntil(context, (route) => route.isFirst);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBubble(
    double Function(double) sx,
    double Function(double) sy,
    MessageModel msg,
    bool isMe,
  ) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(bottom: sy(8)),
        constraints: BoxConstraints(maxWidth: sx(280)),
        padding: EdgeInsets.symmetric(horizontal: sx(12), vertical: sy(8)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(sx(8)),
            topRight: Radius.circular(sx(8)),
            bottomLeft: isMe ? Radius.circular(sx(8)) : Radius.zero,
            bottomRight: isMe ? Radius.zero : Radius.circular(sx(8)),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x3F000000),
              blurRadius: 2,
              offset: Offset(0, 1),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              msg.content,
              style: TextStyle(
                color: Colors.black,
                fontSize: sx(10),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
                height: 1.6,
              ),
            ),
            SizedBox(height: sy(2)),
            Text(
              msg.timeLabel,
              style: TextStyle(
                color: Colors.black.withValues(alpha: 0.25),
                fontSize: sx(6),
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
