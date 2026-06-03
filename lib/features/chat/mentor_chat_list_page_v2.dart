import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../core/services/chat_service.dart';
import '../../core/models/chat_models.dart';
import '../chat/chat_room_page.dart';

/// Mentor Chat List Page — shows:
///   - GRUP: group rooms sesuai beasiswa yang diampu mentor
///   - PESAN LANGSUNG: private rooms dengan student-student yang diampu
class MentorChatListPageV2 extends StatefulWidget {
  const MentorChatListPageV2({super.key});

  @override
  State<MentorChatListPageV2> createState() => _MentorChatListPageV2State();
}

class _MentorChatListPageV2State extends State<MentorChatListPageV2> {
  static const Color _navy = Color(0xFF132440);
  static const Color _teal = Color(0xFF016178);

  final _chatService = ChatService();
  List<ChatRoomModel> _groupRooms   = [];
  List<ChatRoomModel> _privateRooms = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rooms = await _chatService.getRooms();
    if (!mounted) return;
    setState(() {
      _groupRooms   = rooms.where((r) => r.isGroup).toList();
      _privateRooms = rooms.where((r) => !r.isGroup).toList();
      _isLoading    = false;
    });
  }

  void _openRoom(ChatRoomModel room) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChatRoomPage(room: room)),
    ).then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(children: [
        // ── Gradient header ──
        Positioned(
          left: 0, right: 0, top: 0,
          height: sy(99),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-0.00, 0.37),
                end: Alignment(1.00, 0.63),
                colors: [_navy, _teal],
              ),
            ),
            child: Image.asset('assets/images/backgroundBaru.png',
                fit: BoxFit.cover, alignment: Alignment.topCenter),
          ),
        ),
        Positioned(left: 0, right: 0, top: sy(99), bottom: 0,
            child: Container(color: Colors.white)),

        Positioned(
          left: sx(20), top: sy(55),
          child: Image.asset('assets/images/logoBaru.png',
              width: sx(84), height: sy(28.33), fit: BoxFit.contain),
        ),
        Positioned(left: sx(325), top: sy(58),
            child: Icon(Icons.notifications_outlined, size: sx(24), color: Colors.white)),
        Positioned(left: sx(357), top: sy(58),
            child: Icon(Icons.logout_outlined, size: sx(25), color: Colors.white)),

        // ── "← Chat" title ──
        Positioned(
          left: sx(13), top: sy(111),
          child: Row(children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Icon(Icons.arrow_back_ios_new, size: sx(20), color: _navy),
            ),
            SizedBox(width: sx(8)),
            Text('Chat',
                style: TextStyle(
                  color: _navy, fontSize: sx(16),
                  fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
          ]),
        ),

        // ── Content ──
        Positioned(
          left: 0, right: 0,
          top: sy(151),
          bottom: sy(874 - 807),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF016178)))
              : ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: sx(20)),
                  children: [
                    // ─ GRUP section ─
                    _sectionHeader(sx, sy, 'GRUP'),
                    if (_groupRooms.isEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: sy(8), bottom: sy(12)),
                        child: Text('Belum ada grup beasiswa.',
                            style: TextStyle(
                              color: const Color(0xFF94A3B8),
                              fontSize: sx(11),
                              fontFamily: 'Poppins',
                            )),
                      )
                    else ...[
                      ..._groupRooms.map((r) => _roomRow(sx, sy, r, isGroup: true)),
                      SizedBox(height: sy(12)),
                    ],

                    // ─ PESAN LANGSUNG section ─
                    _sectionHeader(sx, sy, 'PESAN LANGSUNG'),
                    if (_privateRooms.isEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: sy(8)),
                        child: Text('Belum ada pesan dari peserta.',
                            style: TextStyle(
                              color: const Color(0xFF94A3B8),
                              fontSize: sx(11),
                              fontFamily: 'Poppins',
                            )),
                      )
                    else
                      ..._privateRooms.map((r) => _roomRow(sx, sy, r, isGroup: false)),
                  ],
                ),
        ),

        // ── Bottom navbar ──
        AppBottomNavBar(
          activeItem: NavItem.chat,
          onItemTap: (item) {
            if (item != NavItem.chat) Navigator.pop(context);
          },
        ),
      ]),
    );
  }

  Widget _sectionHeader(
      double Function(double) sx, double Function(double) sy, String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: sy(8), top: sy(4)),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.black.withValues(alpha: 0.35),
          fontSize: sx(9),
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _roomRow(
      double Function(double) sx,
      double Function(double) sy,
      ChatRoomModel room,
      {required bool isGroup}) {
    return Column(children: [
      GestureDetector(
        onTap: () => _openRoom(room),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: sy(11)),
          child: Row(children: [
            // Avatar + unread dot
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: sx(46), height: sx(46),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF132440), Color(0xFF016178)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      isGroup ? Icons.groups_rounded : Icons.person_rounded,
                      size: sx(22), color: Colors.white,
                    ),
                  ),
                ),
                if (room.hasUnread)
                  Positioned(
                    right: 0, top: 0,
                    child: Container(
                      width: sx(13), height: sx(13),
                      decoration: BoxDecoration(
                        color: const Color(0xFF22C55E),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: room.unreadCount < 100
                          ? Center(
                              child: Text(
                                room.unreadCount.toString(),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: sx(7),
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),
              ],
            ),
            SizedBox(width: sx(12)),
            // Name + preview
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    room.name,
                    style: TextStyle(
                      color: const Color(0xFF132440),
                      fontSize: sx(12),
                      fontFamily: 'Poppins',
                      fontWeight: room.hasUnread ? FontWeight.w800 : FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: sy(2)),
                  Text(
                    room.lastMessage.isNotEmpty
                        ? room.lastMessage
                        : (isGroup
                            ? '${room.participants.length} anggota'
                            : 'Mulai percakapan'),
                    style: TextStyle(
                      color: room.hasUnread
                          ? const Color(0xFF132440)
                          : Colors.black.withValues(alpha: 0.45),
                      fontSize: sx(10),
                      fontFamily: 'Poppins',
                      fontWeight: room.hasUnread ? FontWeight.w600 : FontWeight.w400,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
            SizedBox(width: sx(8)),
            Text(
              room.timeLabel,
              style: TextStyle(
                color: room.hasUnread
                    ? const Color(0xFF016178)
                    : Colors.black.withValues(alpha: 0.35),
                fontSize: sx(9),
                fontFamily: 'Poppins',
                fontWeight: room.hasUnread ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ]),
        ),
      ),
      Divider(
        color: const Color(0xFFEAF2FF),
        thickness: 1,
        height: 1,
      ),
    ]);
  }
}
