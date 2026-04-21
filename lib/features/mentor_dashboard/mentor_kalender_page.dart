import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import 'mentor_notifikasi_screen.dart';

/// Mentor Kalender page — same layout as user KalenderPage.
/// Accessible from mentor dashboard navbar (calendar icon).
class MentorKalenderPage extends StatefulWidget {
  const MentorKalenderPage({super.key});

  @override
  State<MentorKalenderPage> createState() => _MentorKalenderPageState();
}

class _MentorKalenderPageState extends State<MentorKalenderPage> {
  DateTime _currentMonth = DateTime(2026, 11, 1); // November 2026
  String _activeFilter = 'Penugasan';

  // Sample events: date → list of types ('penugasan' or 'mentoring')
  final Map<String, List<String>> _events = {
    '2026-11-10': ['mentoring'],
    '2026-11-13': ['penugasan'],
    '2026-11-20': ['penugasan'],
    '2026-11-30': ['mentoring'],
  };

  // Sample event list items
  final List<Map<String, String>> _penugasanItems = [
    {'title': 'Berkas Administrasi', 'date': '13 November 2026'},
    {'title': 'Pengetahuan Ekonomi Syariah', 'date': '20 November 2026'},
  ];

  final List<Map<String, String>> _mentoringItems = [
    {'title': 'Mentoring #1 Perkenalan', 'date': '10 November 2026'},
    {'title': 'Mentoring #2 Pembahasan', 'date': '30 November 2026'},
  ];

  static const _navy = Color(0xFF132440);
  static const _teal = Color(0xFF016178);
  static const _cyan = Color(0xFF02BBE5);
  static const _gold = Color(0xFFF2BC45);

  static const List<String> _dayLabels = ['M', 'S', 'S', 'R', 'K', 'J', 'S'];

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
          // ── Gradient header with backgroundBaru.png ──
          Positioned(
            left: 0, right: 0, top: 0,
            height: sy(99),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-0.68, -0.73),
                  end: Alignment(0.68, 0.73),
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

          // ── Action icons (top right) ──
          Positioned(
            left: sx(293), top: sy(58),
            child: GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const MentorNotifikasiScreen())),
              child: Icon(Icons.notifications_outlined,
                  size: sx(24), color: Colors.white),
            ),
          ),
          Positioned(
            left: sx(325), top: sy(58),
            child: Icon(Icons.settings_outlined,
                size: sx(24), color: Colors.white),
          ),
          Positioned(
            left: sx(357), top: sy(58),
            child: Icon(Icons.logout_outlined,
                size: sx(25), color: Colors.white),
          ),

          // ── "← Kalender" header ──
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
                  'Kalender',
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

          // ── Scrollable calendar content ──
          Positioned(
            left: sx(20),
            right: sx(20),
            top: sy(151),
            bottom: sy(874 - 807),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Month navigator ──
                  _buildMonthNavigator(sx, sy),

                  // ── Calendar grid ──
                  _buildCalendarGrid(sx, sy),

                  SizedBox(height: sy(12)),

                  // ── Legend ──
                  _buildLegend(sx, sy),

                  SizedBox(height: sy(12)),

                  // ── Filter chips ──
                  _buildFilterChips(sx, sy),

                  SizedBox(height: sy(12)),

                  // ── Event list ──
                  ..._buildEventList(sx, sy),

                  SizedBox(height: sy(24)),
                ],
              ),
            ),
          ),

          // ── Bottom navbar ──
          AppBottomNavBar(
            activeItem: NavItem.calendar,
            onItemTap: (item) {
              if (item != NavItem.calendar) {
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  // ─── Month Navigator ──────────────────────────────────
  Widget _buildMonthNavigator(
      double Function(double) sx, double Function(double) sy) {
    final months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    final label = '${months[_currentMonth.month - 1]} ${_currentMonth.year}';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: sx(16), vertical: sy(8)),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(sx(8)),
          topRight: Radius.circular(sx(8)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => setState(() {
              _currentMonth = DateTime(
                  _currentMonth.year, _currentMonth.month - 1, 1);
            }),
            child: Icon(Icons.chevron_left, size: sx(16), color: _navy),
          ),
          Text(
            label,
            style: TextStyle(
              color: _navy,
              fontSize: sx(14),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
          ),
          GestureDetector(
            onTap: () => setState(() {
              _currentMonth = DateTime(
                  _currentMonth.year, _currentMonth.month + 1, 1);
            }),
            child: Icon(Icons.chevron_right, size: sx(16), color: _navy),
          ),
        ],
      ),
    );
  }

  // ─── Calendar Grid ────────────────────────────────────
  Widget _buildCalendarGrid(
      double Function(double) sx, double Function(double) sy) {
    final firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final startWeekday = (firstDay.weekday - 1) % 7;
    final daysInMonth = DateUtils.getDaysInMonth(
        _currentMonth.year, _currentMonth.month);

    final prevMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
    final daysInPrevMonth = DateUtils.getDaysInMonth(
        prevMonth.year, prevMonth.month);

    final cells = <Widget>[];

    // Day headers
    for (int i = 0; i < 7; i++) {
      final isSunday = i == 0;
      cells.add(_buildDayHeaderCell(
        sx, sy, _dayLabels[i],
        isSunday ? Colors.red : _teal,
      ));
    }

    // Previous month trailing days
    for (int i = startWeekday - 1; i >= 0; i--) {
      cells.add(_buildDayCell(
        sx, sy, daysInPrevMonth - i,
        Colors.black.withValues(alpha: 0.25), null,
      ));
    }

    // Current month days
    for (int d = 1; d <= daysInMonth; d++) {
      final date = DateTime(_currentMonth.year, _currentMonth.month, d);
      final dayOfWeek = (date.weekday - 1) % 7;
      final isSunday = dayOfWeek == 0;
      final dateKey =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final eventTypes = _events[dateKey];

      Color? dotColor;
      if (eventTypes != null && eventTypes.isNotEmpty) {
        if (eventTypes.contains('penugasan')) {
          dotColor = _cyan;
        } else if (eventTypes.contains('mentoring')) {
          dotColor = _gold;
        }
      }

      cells.add(_buildDayCell(
        sx, sy, d,
        isSunday ? Colors.red : Colors.black,
        dotColor,
      ));
    }

    // Next month leading days
    final totalCells = cells.length - 7;
    final remainder = totalCells % 7;
    if (remainder != 0) {
      final fill = 7 - remainder;
      for (int d = 1; d <= fill; d++) {
        cells.add(_buildDayCell(
          sx, sy, d,
          Colors.black.withValues(alpha: 0.25), null,
        ));
      }
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(sx(8)),
          bottomRight: Radius.circular(sx(8)),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 7,
        childAspectRatio: 52 / 40,
        children: cells,
      ),
    );
  }

  Widget _buildDayHeaderCell(
      double Function(double) sx, double Function(double) sy,
      String label, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFEAF2FF), width: 1),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: sx(12),
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildDayCell(
      double Function(double) sx, double Function(double) sy,
      int day, Color textColor, Color? dotColor) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFEAF2FF), width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$day',
            style: TextStyle(
              color: textColor,
              fontSize: sx(12),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
            ),
          ),
          if (dotColor != null)
            Container(
              width: sx(4),
              height: sx(4),
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }

  // ─── Legend ───────────────────────────────────────────
  Widget _buildLegend(
      double Function(double) sx, double Function(double) sy) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _legendItem(sx, 'Penugasan', _cyan),
        SizedBox(width: sx(24)),
        _legendItem(sx, 'Mentoring', _gold),
      ],
    );
  }

  Widget _legendItem(double Function(double) sx, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: sx(10),
          height: sx(10),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        SizedBox(width: sx(6)),
        Text(
          label,
          style: TextStyle(
            color: Colors.black.withValues(alpha: 0.50),
            fontSize: sx(8),
            fontFamily: 'Poppins',
          ),
        ),
      ],
    );
  }

  // ─── Filter Chips ─────────────────────────────────────
  Widget _buildFilterChips(
      double Function(double) sx, double Function(double) sy) {
    return Row(
      children: [
        _chip(sx, sy, 'Penugasan', _activeFilter == 'Penugasan'),
        SizedBox(width: sx(8)),
        _chip(sx, sy, 'Mentoring', _activeFilter == 'Mentoring'),
      ],
    );
  }

  Widget _chip(double Function(double) sx, double Function(double) sy,
      String label, bool isActive) {
    return GestureDetector(
      onTap: () => setState(() => _activeFilter = label),
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: sx(16), vertical: sy(4)),
        decoration: BoxDecoration(
          color: isActive ? _teal : Colors.transparent,
          border: Border.all(color: _teal, width: 1.5),
          borderRadius: BorderRadius.circular(sx(16)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : _teal,
            fontSize: sx(10),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ─── Event List ───────────────────────────────────────
  List<Widget> _buildEventList(
      double Function(double) sx, double Function(double) sy) {
    final items = _activeFilter == 'Penugasan'
        ? _penugasanItems
        : _mentoringItems;

    return items.map((item) {
      return Padding(
        padding: EdgeInsets.only(bottom: sy(8)),
        child: Container(
          width: double.infinity,
          height: sy(51),
          padding: EdgeInsets.symmetric(horizontal: sx(12)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(sx(8)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26000000),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: sx(27),
                height: sx(27),
                decoration: const ShapeDecoration(
                  color: Color(0xFFF0FCFF),
                  shape: OvalBorder(),
                ),
                child: Icon(
                  Icons.assignment_outlined,
                  size: sx(14),
                  color: _teal,
                ),
              ),
              SizedBox(width: sx(8)),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['title']!,
                      style: TextStyle(
                        color: _teal,
                        fontSize: sx(10),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: sx(2)),
                    Text(
                      item['date']!,
                      style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.25),
                        fontSize: sx(8),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }
}
