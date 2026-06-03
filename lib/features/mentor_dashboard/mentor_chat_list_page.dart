import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../core/services/chat_service.dart';
import '../../core/models/chat_models.dart';
import 'mentor_chat_room_page.dart';

/// Mentor Chat List Page — Figma node 320:1370.
/// Displays a list of students the mentor can chat with.
class MentorChatListPage extends StatefulWidget {
  const MentorChatListPage({super.key});

  @override
  State<MentorChatListPage> createState() => _MentorChatListPageState();
}

class _MentorChatListPageState extends State<MentorChatListPage> {
  static const Color _navy = Color(0xFF132440);
  static const Color _teal = Color(0xFF016178);

  final _chatService = ChatService();
  List<ConversationModel> _conversations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    final convos = await _chatService.getConversations();
    if (!mounted) return;
    setState(() {
      _conversations = convos;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ── Gradient header + backgroundBaru.png ──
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
              child: Image.asset(
                'assets/images/backgroundBaru.png',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
          ),

          // ── White content area ──
          Positioned(
            left: 0, right: 0,
            top: sy(99),
            bottom: 0,
            child: Container(color: Colors.white),
          ),

          // ── NEXTGEN logo ──
          Positioned(
            left: sx(20), top: sy(55),
            child: Image.asset(
              'assets/images/logoBaru.png',
              width: sx(84),
              height: sy(28.33),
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

          // ── "← Chat" header ──
          Positioned(
            left: sx(13), top: sy(111),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.arrow_back_ios_new,
                      size: sx(20), color: _navy),
                ),
                SizedBox(width: sx(8)),
                Text(
                  'Chat',
                  style: TextStyle(
                    color: _navy,
                    fontSize: sx(16),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // ── Chat list ──
          Positioned(
            left: 0, right: 0,
            top: sy(151),
            bottom: sy(874 - 807),
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF016178)))
                : _conversations.isEmpty
                    ? Center(
                        child: Text(
                          'Belum ada percakapan',
                          style: TextStyle(
                            color: const Color(0xFF94A3B8),
                            fontSize: sx(12),
                            fontFamily: 'Poppins',
                          ),
                        ),
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.symmetric(horizontal: sx(20)),
                        itemCount: _conversations.length,
                        separatorBuilder: (_, __) => Divider(
                          color: const Color(0xFFEAF2FF),
                          thickness: 1,
                          height: sy(1),
                        ),
                        itemBuilder: (context, index) {
                          final convo = _conversations[index];
                          // Mentor sees student info in each conversation
                          final otherUser = convo.student;
                          return _buildChatRow(
                            context, sx, sy,
                            otherUser?.name ?? 'Unknown',
                            convo.lastMessage,
                            convo.timeLabel,
                            convo.id,
                          );
                        },
                      ),
          ),

          // ── Bottom navbar ──
          AppBottomNavBar(
            activeItem: NavItem.chat,
            onItemTap: (item) {
              if (item != NavItem.chat) {
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildChatRow(
    BuildContext context,
    double Function(double) sx,
    double Function(double) sy,
    String name,
    String message,
    String time,
    String conversationId,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MentorChatRoomPage(
              studentName: name,
              conversationId: conversationId,
            ),
          ),
        );
      },
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: sy(14)),
        child: Row(
          children: [
            // Avatar
            Container(
              width: sx(46), height: sx(46),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: AssetImage('assets/images/avatar_profile.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(width: sx(12)),

            // Name + message preview
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      color: _navy,
                      fontSize: sx(12),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: sy(2)),
                  Text(
                    message,
                    style: TextStyle(
                      color: Colors.black.withValues(alpha: 0.45),
                      fontSize: sx(10),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
            SizedBox(width: sx(8)),

            // Time
            Text(
              time,
              style: TextStyle(
                color: Colors.black.withValues(alpha: 0.35),
                fontSize: sx(9),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
