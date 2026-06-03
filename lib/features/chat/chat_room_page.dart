import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../core/services/chat_service.dart';
import '../../core/models/chat_models.dart';
import '../../core/storage/token_storage.dart';

/// Unified chat room page — works for both group and private rooms.
class ChatRoomPage extends StatefulWidget {
  final ChatRoomModel room;

  const ChatRoomPage({super.key, required this.room});

  @override
  State<ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends State<ChatRoomPage> {
  static const Color _navy = Color(0xFF132440);
  static const Color _teal = Color(0xFF016178);

  final _chatService      = ChatService();
  final _msgController    = TextEditingController();
  final _scrollController = ScrollController();

  List<ChatRoomMessage> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  String? _myUserId;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _myUserId = await TokenStorage.getUserId();
    await _loadMessages();
    // Poll every 5 seconds
    if (mounted) Future.delayed(const Duration(seconds: 5), _poll);
  }

  Future<void> _poll() async {
    if (!mounted) return;
    await _loadMessages();
    Future.delayed(const Duration(seconds: 5), _poll);
  }

  Future<void> _loadMessages() async {
    final msgs = await _chatService.getRoomMessages(widget.room.id);
    if (!mounted) return;
    setState(() {
      _messages  = msgs;
      _isLoading = false;
    });
    _scrollToBottom();
  }

  Future<void> _send() async {
    final text = _msgController.text.trim();
    if (text.isEmpty || _isSending) return;
    setState(() => _isSending = true);
    _msgController.clear();

    final msg = await _chatService.sendRoomMessage(widget.room.id, text);
    if (!mounted) return;
    if (msg != null) {
      setState(() { _messages.add(msg); _isSending = false; });
      _scrollToBottom();
    } else {
      setState(() => _isSending = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengirim pesan')),
        );
      }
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
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    final isGroup = widget.room.isGroup;

    return Scaffold(
      backgroundColor: const Color(0xFFEAF2FF),
      body: Stack(children: [
        // ── Gradient header ──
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
          child: Image.asset('assets/images/logoBaru.png',
              width: sx(84), height: sy(28.33), fit: BoxFit.contain),
        ),

        // ── Header icons ──
        Positioned(
          left: sx(325), top: sy(58),
          child: Icon(Icons.notifications_outlined, size: sx(24), color: Colors.white),
        ),
        Positioned(
          left: sx(357), top: sy(58),
          child: Icon(Icons.logout_outlined, size: sx(25), color: Colors.white),
        ),

        // ── Room header ──
        Positioned(
          left: sx(13), top: sy(105),
          right: sx(13),
          child: Row(children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Icon(Icons.arrow_back_ios_new,
                  size: sx(18), color: Colors.white),
            ),
            SizedBox(width: sx(8)),
            // Avatar circle
            Container(
              width: sx(28), height: sx(28),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                    colors: [_navy, _teal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight),
              ),
              child: Center(
                child: Icon(
                  isGroup ? Icons.groups_rounded : Icons.person_rounded,
                  size: sx(16), color: Colors.white,
                ),
              ),
            ),
            SizedBox(width: sx(8)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.room.name,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: sx(12),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (isGroup)
                    Text(
                      '${widget.room.participants.length} anggota',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.70),
                        fontSize: sx(9),
                        fontFamily: 'Poppins',
                      ),
                    ),
                ],
              ),
            ),
          ]),
        ),

        // ── Messages area ──
        Positioned(
          left: sx(12), right: sx(12),
          top: sy(145),
          bottom: sy(874 - 770),
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF016178)))
              : _messages.isEmpty
                  ? Center(
                      child: Text(
                        'Belum ada pesan. Mulai percakapan!',
                        style: TextStyle(
                          color: const Color(0xFF016178).withValues(alpha: 0.6),
                          fontSize: sx(12),
                          fontFamily: 'Poppins',
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.symmetric(vertical: sy(8)),
                      itemCount: _messages.length,
                      itemBuilder: (_, i) {
                        final msg = _messages[i];
                        final isMe = msg.senderId == _myUserId;

                        // Show sender name in group chats for other people's messages
                        final showName = isGroup && !isMe;

                        return _ChatBubble(
                          msg: msg,
                          isMe: isMe,
                          showSenderName: showName,
                          sx: sx, sy: sy,
                        );
                      },
                    ),
        ),

        // ── Input bar ──
        Positioned(
          left: sx(16), right: sx(16),
          bottom: sy(874 - 790),
          child: Row(children: [
            Expanded(
              child: Container(
                height: sy(40),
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
                child: Row(children: [
                  SizedBox(width: sx(16)),
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      style: TextStyle(
                        color: _navy,
                        fontSize: sx(11),
                        fontFamily: 'Poppins',
                      ),
                      decoration: InputDecoration(
                        hintText: 'Ketik di sini...',
                        hintStyle: TextStyle(
                          color: Colors.black.withValues(alpha: 0.28),
                          fontSize: sx(11),
                          fontFamily: 'Poppins',
                        ),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  SizedBox(width: sx(8)),
                ]),
              ),
            ),
            SizedBox(width: sx(8)),
            GestureDetector(
              onTap: _isSending ? null : _send,
              child: Container(
                width: sx(40), height: sx(40),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment(0.03, -0.06),
                    end: Alignment(0.95, 1.41),
                    colors: [_navy, _teal],
                  ),
                ),
                child: Center(
                  child: _isSending
                      ? SizedBox(
                          width: sx(18), height: sx(18),
                          child: const CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : Icon(Icons.send_rounded,
                          size: sx(18), color: Colors.white),
                ),
              ),
            ),
          ]),
        ),

        // ── Bottom navbar ──
        AppBottomNavBar(
          activeItem: NavItem.chat,
          showFab: false,
          onItemTap: (item) => Navigator.pop(context),
        ),
      ]),
    );
  }
}

// ─── Chat Bubble ───────────────────────────────────────────
class _ChatBubble extends StatelessWidget {
  final ChatRoomMessage msg;
  final bool isMe;
  final bool showSenderName;
  final double Function(double) sx;
  final double Function(double) sy;

  static const Color _teal = Color(0xFF016178);
  static const Color _navy = Color(0xFF132440);

  const _ChatBubble({
    required this.msg,
    required this.isMe,
    required this.showSenderName,
    required this.sx,
    required this.sy,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          bottom: sy(8),
          left: isMe ? sx(60) : 0,
          right: isMe ? 0 : sx(60),
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (showSenderName)
              Padding(
                padding: EdgeInsets.only(left: sx(4), bottom: sy(2)),
                child: Text(
                  msg.senderName,
                  style: TextStyle(
                    color: _teal,
                    fontSize: sx(8),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: sx(260)),
              child: Container(
                padding: EdgeInsets.symmetric(
                    horizontal: sx(12), vertical: sy(9)),
                decoration: BoxDecoration(
                  color: isMe ? _teal : Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(sx(14)),
                    topRight: Radius.circular(sx(14)),
                    bottomLeft:
                        isMe ? Radius.circular(sx(14)) : Radius.circular(sx(3)),
                    bottomRight:
                        isMe ? Radius.circular(sx(3)) : Radius.circular(sx(14)),
                  ),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x10000000),
                        blurRadius: 3,
                        offset: Offset(0, 1)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: isMe
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Text(
                      msg.content,
                      style: TextStyle(
                        color: isMe ? Colors.white : _navy,
                        fontSize: sx(10),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                        height: 1.5,
                      ),
                    ),
                    SizedBox(height: sy(3)),
                    Text(
                      msg.timeLabel,
                      style: TextStyle(
                        color: isMe
                            ? Colors.white.withValues(alpha: 0.55)
                            : Colors.black.withValues(alpha: 0.30),
                        fontSize: sx(7),
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
