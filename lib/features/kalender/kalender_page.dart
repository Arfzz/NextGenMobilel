import 'package:flutter/material.dart';
import '../notifikasi/notifikasi_screen.dart';
import '../../core/services/calendar_service.dart';

/// Kalender page — shows task (blue) and mentoring (yellow) dots per day.
class KalenderPage extends StatefulWidget {
  const KalenderPage({super.key});

  @override
  State<KalenderPage> createState() => _KalenderPageState();
}

class _KalenderPageState extends State<KalenderPage> {
  DateTime _currentMonth =
      DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime? _selectedDay;
  String _activeFilter = 'Penugasan';

  List<CalendarEvent> _allEvents = [];
  // dateKey → set of types on that day
  Map<String, Set<String>> _eventTypeMap = {};
  bool _isLoading = false;

  final _svc = CalendarService();

  static const _navy  = Color(0xFF132440);
  static const _teal  = Color(0xFF016178);
  static const _blue  = Color(0xFF3B82F6);  // penugasan dot
  static const _gold  = Color(0xFFF2BC45);  // mentoring dot
  static const _bgBlue = Color(0xFFEAF2FF);

  static const _months = [
    'Januari','Februari','Maret','April','Mei','Juni',
    'Juli','Agustus','September','Oktober','November','Desember',
  ];
  static const _dayLabels = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _fetchEvents();
  }

  Future<void> _fetchEvents() async {
    setState(() => _isLoading = true);
    final events = await _svc.getEvents(_currentMonth.year, _currentMonth.month);
    if (!mounted) return;

    // Build type map — filter out checkpoints
    final typeMap = <String, Set<String>>{};
    for (final e in events) {
      if (e.type == 'checkpoint') continue; // skip checkpoint
      final key = _dateKey(e.dateTime);
      typeMap.putIfAbsent(key, () => {}).add(e.type);
    }

    setState(() {
      _allEvents    = events.where((e) => e.type != 'checkpoint').toList();
      _eventTypeMap = typeMap;
      _isLoading    = false;
    });
  }

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // Events for selected day filtered by active chip
  List<CalendarEvent> get _filteredEvents {
    final filterType = _activeFilter == 'Mentoring' ? 'mentoring' : 'task';
    if (_selectedDay == null) {
      return _allEvents.where((e) => e.type == filterType).toList()
        ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    }
    return _allEvents
        .where((e) => e.type == filterType &&
            e.dateTime.year  == _selectedDay!.year &&
            e.dateTime.month == _selectedDay!.month &&
            e.dateTime.day   == _selectedDay!.day)
        .toList();
  }

  // All events for the selected day (both types)
  List<CalendarEvent> get _selectedDayEvents {
    if (_selectedDay == null) return [];
    return _allEvents.where((e) =>
        e.dateTime.year  == _selectedDay!.year &&
        e.dateTime.month == _selectedDay!.month &&
        e.dateTime.day   == _selectedDay!.day).toList();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    return SizedBox.expand(
      child: Stack(children: [
        // ── Gradient header ──
        Positioned(
          left: 0, right: 0, top: 0, height: sy(99),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-0.68, -0.73),
                end:   Alignment(0.68,  0.73),
                colors: [_navy, _teal],
              ),
            ),
            child: Image.asset('assets/images/backgroundBaru.png',
                fit: BoxFit.cover, alignment: Alignment.topCenter),
          ),
        ),
        Positioned(
          left: 0, right: 0, top: sy(99), bottom: 0,
          child: Container(color: Colors.white),
        ),

        // ── Logo ──
        Positioned(
          left: sx(20), top: sy(55),
          child: Image.asset('assets/images/logoBaru.png',
              width: sx(84), height: sy(28.33), fit: BoxFit.contain),
        ),

        // ── Top-right icons ──
        Positioned(
          right: sx(16), top: sy(58),
          child: Row(children: [
            GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const NotifikasiScreen())),
              child: Icon(Icons.notifications_outlined, size: sx(24), color: Colors.white),
            ),
            SizedBox(width: sx(16)),
          ]),
        ),

        // ── Page title ──
        Positioned(
          left: sx(20), top: sy(111),
          child: Text('Kalender',
            style: TextStyle(color: _navy, fontSize: sx(16),
                fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        ),

        // ── Scrollable body ──
        Positioned(
          left: sx(16), right: sx(16),
          top: sy(140), bottom: sy(80),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _buildMonthNav(sx, sy),
              _buildCalendarGrid(sx, sy),
              SizedBox(height: sy(14)),
              _buildLegend(sx),
              SizedBox(height: sy(14)),
              _buildSelectedDaySummary(sx, sy),
              SizedBox(height: sy(10)),
              _buildFilterChips(sx, sy),
              SizedBox(height: sy(10)),
              ..._buildEventList(sx, sy),
              SizedBox(height: sy(32)),
            ]),
          ),
        ),
      ]),
    );
  }

  // ── Month Navigator ─────────────────────────────────────
  Widget _buildMonthNav(double Function(double) sx, double Function(double) sy) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: sx(16), vertical: sy(10)),
      decoration: BoxDecoration(
        color: _bgBlue,
        borderRadius: BorderRadius.only(
          topLeft:  Radius.circular(sx(10)),
          topRight: Radius.circular(sx(10)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              setState(() => _currentMonth =
                  DateTime(_currentMonth.year, _currentMonth.month - 1, 1));
              _fetchEvents();
            },
            child: Icon(Icons.chevron_left, size: sx(22), color: _navy),
          ),
          Text(
            '${_months[_currentMonth.month - 1]} ${_currentMonth.year}',
            style: TextStyle(color: _navy, fontSize: sx(14),
                fontFamily: 'Poppins', fontWeight: FontWeight.w700),
          ),
          GestureDetector(
            onTap: () {
              setState(() => _currentMonth =
                  DateTime(_currentMonth.year, _currentMonth.month + 1, 1));
              _fetchEvents();
            },
            child: Icon(Icons.chevron_right, size: sx(22), color: _navy),
          ),
        ],
      ),
    );
  }

  // ── Calendar Grid ────────────────────────────────────────
  Widget _buildCalendarGrid(
      double Function(double) sx, double Function(double) sy) {
    final today      = DateTime.now();
    final firstDay   = DateTime(_currentMonth.year, _currentMonth.month, 1);
    // Mon=0 … Sun=6
    final startOff   = (firstDay.weekday % 7); // Mon=1→1, Sun=7→0
    final daysInMonth = DateUtils.getDaysInMonth(_currentMonth.year, _currentMonth.month);
    final prevMonth  = DateTime(_currentMonth.year, _currentMonth.month - 1);
    final daysInPrev  = DateUtils.getDaysInMonth(prevMonth.year, prevMonth.month);

    final cells = <Widget>[];

    // Day headers: Sun Mon Tue …
    for (int i = 0; i < 7; i++) {
      cells.add(_headerCell(sx, _dayLabels[i], i == 6 /* Sun */));
    }

    // Prev month trailing
    for (int i = startOff - 1; i >= 0; i--) {
      cells.add(_dayCell(sx, sy, daysInPrev - i, null, false, false, true));
    }

    // Current month
    for (int d = 1; d <= daysInMonth; d++) {
      final date  = DateTime(_currentMonth.year, _currentMonth.month, d);
      final key   = _dateKey(date);
      final types = _eventTypeMap[key];
      final isToday = date.year == today.year &&
                      date.month == today.month &&
                      date.day == today.day;
      final isSel = _selectedDay != null &&
                    date.year == _selectedDay!.year &&
                    date.month == _selectedDay!.month &&
                    date.day == _selectedDay!.day;

      cells.add(GestureDetector(
        onTap: () => setState(() => _selectedDay = date),
        child: _dayCell(sx, sy, d, types, isToday, isSel, false),
      ));
    }

    // Next month leading
    final total   = cells.length - 7;
    final remain  = total % 7;
    if (remain != 0) {
      for (int d = 1; d <= 7 - remain; d++) {
        cells.add(_dayCell(sx, sy, d, null, false, false, true));
      }
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft:  Radius.circular(sx(10)),
          bottomRight: Radius.circular(sx(10)),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 7,
        childAspectRatio: 1.1,
        children: cells,
      ),
    );
  }

  Widget _headerCell(double Function(double) sx, String label, bool isSun) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0), width: .5)),
      ),
      alignment: Alignment.center,
      child: Text(label,
        style: TextStyle(
          color: isSun ? Colors.red : _teal,
          fontSize: sx(11), fontFamily: 'Poppins', fontWeight: FontWeight.w600,
        )),
    );
  }

  Widget _dayCell(
    double Function(double) sx,
    double Function(double) sy,
    int day,
    Set<String>? types,
    bool isToday,
    bool isSelected,
    bool isOther,
  ) {
    final hasTask     = types?.contains('task') ?? false;
    final hasMentoring = types?.contains('mentoring') ?? false;
    final textColor = isOther
        ? Colors.black.withValues(alpha: 0.2)
        : isSelected
            ? Colors.white
            : isToday
                ? _teal
                : Colors.black87;

    return Container(
      decoration: BoxDecoration(
        color: isSelected
            ? _teal
            : isToday
                ? _bgBlue
                : Colors.white,
        border: Border.all(color: const Color(0xFFEAF2FF), width: .5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('$day',
            style: TextStyle(
              color: textColor,
              fontSize: sx(11.5),
              fontFamily: 'Poppins',
              fontWeight: isToday || isSelected ? FontWeight.w700 : FontWeight.w400,
            )),
          if (!isOther && (hasTask || hasMentoring)) ...[
            SizedBox(height: sy(2)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (hasTask)
                  _dot(sx, _blue),
                if (hasTask && hasMentoring)
                  SizedBox(width: sx(2)),
                if (hasMentoring)
                  _dot(sx, isSelected ? Colors.white : _gold),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _dot(double Function(double) sx, Color color) => Container(
    width: sx(4), height: sx(4),
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );

  // ── Legend ───────────────────────────────────────────────
  Widget _buildLegend(double Function(double) sx) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _legendItem(sx, 'Penugasan', _blue),
        SizedBox(width: sx(20)),
        _legendItem(sx, 'Mentoring', _gold),
      ],
    );
  }

  Widget _legendItem(double Function(double) sx, String label, Color color) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: sx(10), height: sx(10),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
      ),
      SizedBox(width: sx(6)),
      Text(label,
        style: TextStyle(color: Colors.black54, fontSize: sx(10), fontFamily: 'Poppins')),
    ]);
  }

  // ── Selected Day Summary ─────────────────────────────────
  Widget _buildSelectedDaySummary(
      double Function(double) sx, double Function(double) sy) {
    final sel = _selectedDay;
    if (sel == null) return const SizedBox.shrink();

    final dayEvents = _selectedDayEvents;
    final taskCount = dayEvents.where((e) => e.type == 'task').length;
    final mentCount = dayEvents.where((e) => e.type == 'mentoring').length;

    final dayLabel =
        '${sel.day} ${_months[sel.month - 1]} ${sel.year}';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: sx(14), vertical: sy(10)),
      decoration: BoxDecoration(
        color: _bgBlue,
        borderRadius: BorderRadius.circular(sx(10)),
      ),
      child: Row(children: [
        Icon(Icons.calendar_today_rounded, size: sx(16), color: _teal),
        SizedBox(width: sx(8)),
        Expanded(
          child: Text(dayLabel,
            style: TextStyle(color: _navy, fontSize: sx(12),
                fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        ),
        if (taskCount > 0)
          _summaryBadge(sx, '$taskCount Tugas', _blue),
        if (mentCount > 0) ...[
          SizedBox(width: sx(6)),
          _summaryBadge(sx, '$mentCount Mentoring', _gold),
        ],
        if (taskCount == 0 && mentCount == 0)
          Text('Tidak ada jadwal',
            style: TextStyle(color: Colors.black38, fontSize: sx(10),
                fontFamily: 'Poppins')),
      ]),
    );
  }

  Widget _summaryBadge(double Function(double) sx, String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: sx(8), vertical: sx(3)),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(sx(8)),
      ),
      child: Text(label,
        style: TextStyle(color: color, fontSize: sx(9),
            fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
    );
  }

  // ── Filter Chips ─────────────────────────────────────────
  Widget _buildFilterChips(
      double Function(double) sx, double Function(double) sy) {
    return Row(children: [
      _chip(sx, sy, 'Penugasan'),
      SizedBox(width: sx(8)),
      _chip(sx, sy, 'Mentoring'),
    ]);
  }

  Widget _chip(double Function(double) sx, double Function(double) sy, String label) {
    final isActive = _activeFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _activeFilter = label),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: sx(16), vertical: sy(5)),
        decoration: BoxDecoration(
          color: isActive ? _teal : Colors.transparent,
          border: Border.all(color: _teal, width: 1.5),
          borderRadius: BorderRadius.circular(sx(20)),
        ),
        child: Text(label,
          style: TextStyle(
            color: isActive ? Colors.white : _teal,
            fontSize: sx(11), fontFamily: 'Poppins', fontWeight: FontWeight.w600,
          )),
      ),
    );
  }

  // ── Event List ───────────────────────────────────────────
  List<Widget> _buildEventList(
      double Function(double) sx, double Function(double) sy) {
    if (_isLoading) {
      return [
        Center(
          child: Padding(
            padding: EdgeInsets.only(top: sy(20)),
            child: const CircularProgressIndicator(color: _teal),
          ),
        ),
      ];
    }

    final items = _filteredEvents;
    final isTask = _activeFilter == 'Penugasan';
    final dotColor = isTask ? _blue : _gold;
    final icon = isTask ? Icons.assignment_outlined : Icons.people_outline;

    // Title for list
    final selDay = _selectedDay;
    final subtitle = selDay != null
        ? '${selDay.day} ${_months[selDay.month - 1]} ${selDay.year}'
        : 'Bulan ini';

    return [
      // List heading
      Padding(
        padding: EdgeInsets.only(bottom: sy(8)),
        child: Row(children: [
          Container(
            width: sx(4), height: sx(16),
            decoration: BoxDecoration(
              color: dotColor, borderRadius: BorderRadius.circular(2)),
          ),
          SizedBox(width: sx(8)),
          Text('${_activeFilter} — $subtitle',
            style: TextStyle(color: _navy, fontSize: sx(12),
                fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        ]),
      ),

      if (items.isEmpty)
        Padding(
          padding: EdgeInsets.only(top: sy(8), bottom: sy(16)),
          child: Center(
            child: Column(children: [
              Icon(icon, size: sx(36), color: Colors.black12),
              SizedBox(height: sy(8)),
              Text('Tidak ada ${_activeFilter.toLowerCase()} pada hari ini',
                style: TextStyle(color: const Color(0xFF94A3B8),
                    fontSize: sx(11), fontFamily: 'Poppins')),
            ]),
          ),
        )
      else
        ...items.map((item) => Padding(
          padding: EdgeInsets.only(bottom: sy(8)),
          child: _eventCard(sx, sy, item, dotColor, icon),
        )),
    ];
  }

  Widget _eventCard(
    double Function(double) sx,
    double Function(double) sy,
    CalendarEvent item,
    Color dotColor,
    IconData icon,
  ) {
    // Deadline urgency
    final daysLeft = item.dateTime.difference(DateTime.now()).inDays;
    String urgencyLabel = '';
    Color urgencyColor = Colors.transparent;
    if (daysLeft == 0) {
      urgencyLabel = 'Hari ini';
      urgencyColor = Colors.red;
    } else if (daysLeft == 1) {
      urgencyLabel = 'Besok';
      urgencyColor = Colors.orange;
    } else if (daysLeft <= 3 && daysLeft > 0) {
      urgencyLabel = '$daysLeft hari lagi';
      urgencyColor = Colors.orange;
    } else if (daysLeft < 0) {
      urgencyLabel = 'Lewat';
      urgencyColor = Colors.grey;
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: sx(14), vertical: sy(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sx(10)),
        boxShadow: const [
          BoxShadow(color: Color(0x1A000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
        border: Border(left: BorderSide(color: dotColor, width: sx(4))),
      ),
      child: Row(children: [
        Container(
          width: sx(30), height: sx(30),
          decoration: BoxDecoration(
            color: dotColor.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: sx(15), color: dotColor),
        ),
        SizedBox(width: sx(10)),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.title,
              style: TextStyle(color: _navy, fontSize: sx(11.5),
                  fontFamily: 'Poppins', fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis),
            SizedBox(height: sy(2)),
            Text(item.formattedDate,
              style: TextStyle(color: Colors.black38, fontSize: sx(9.5),
                  fontFamily: 'Poppins')),
          ],
        )),
        if (urgencyLabel.isNotEmpty)
          Container(
            padding: EdgeInsets.symmetric(horizontal: sx(7), vertical: sx(3)),
            decoration: BoxDecoration(
              color: urgencyColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(sx(6)),
            ),
            child: Text(urgencyLabel,
              style: TextStyle(color: urgencyColor, fontSize: sx(8.5),
                  fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
          ),
      ]),
    );
  }
}
