import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/group.dart';
import '../../models/group_event.dart';
import '../../models/class_timetable.dart';
import '../../generated/l10n/app_localizations.dart';
import '../../routes/app_routes.dart';
import '../../services/group_event_service.dart';
import '../../services/group_service.dart';
import '../../services/class_timetable_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/slug_generator.dart';
import '../../widgets/admin_bottom_nav.dart';
import '../../widgets/dashboard_bottom_nav.dart';
import '../../widgets/navigation/app_bottom_navigation.dart';
import '../../widgets/quick_access_app_bar.dart';

enum _CalendarView { month, week, day }

class FutureEventCalendarPage extends StatefulWidget {
  const FutureEventCalendarPage({
    super.key,
    required this.groupId,
    required this.groupName,
    this.isEdit = false,
    this.isStaffView = false,
    this.studentGroupOnly = false,
    this.studentView = false,
    this.quickAccessTitle,
  });

  final String groupId;
  final String groupName;
  final bool isEdit;
  final bool isStaffView;
  final bool studentGroupOnly;
  final bool studentView;
  final String? quickAccessTitle;

  @override
  State<FutureEventCalendarPage> createState() =>
      _FutureEventCalendarPageState();
}

class _FutureEventCalendarPageState extends State<FutureEventCalendarPage> {
  final GroupEventService _eventService = GroupEventService();
  late DateTime _displayedMonth;
  late DateTime _selectedDate;
  List<CalendarEvent> _events = [];
  final ClassTimetableService _timetableService = ClassTimetableService();
  List<ClassTimetableEntry> _timetableEntries = [];
  bool _timetableLoading = true;
  String? _timetableError;
  late DateTime _timetableWeekStart;
  _CalendarView _view = _CalendarView.month;
  bool _isLoading = true;
  String? _errorMessage;
  int _selectedBottomIndex = 2;

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacementNamed(
      widget.quickAccessTitle != null
          ? AppRoutes.studentDashboard
          : widget.isStaffView
          ? AppRoutes.staffDashboard
          : AppRoutes.teacherGroupClasses,
      arguments: Group(id: widget.groupId, name: widget.groupName),
    );
  }

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _displayedMonth = DateTime(today.year, today.month);
    _selectedDate = DateUtils.dateOnly(today);
    _timetableWeekStart = today.subtract(Duration(days: today.weekday - 1));
    _loadEvents();
    _loadTimetable();
  }

  Future<void> _loadEvents() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }
    try {
      if (widget.studentGroupOnly && widget.groupId.trim().isEmpty) {
        throw StateError('A student group is required to load events.');
      }
      final events = widget.isEdit || widget.studentGroupOnly
          ? (await _eventService.getEventsForGroup(
              widget.groupId,
            )).map(CalendarEvent.fromGroupEvent).toList()
          : await _eventService.getCalendarEvents();
      if (!mounted) return;
      setState(() {
        _events = events;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error is ApiException
            ? error.message
            : 'Unable to load events.';
      });
    }
  }

  Future<void> _loadTimetable() async {
    try {
      final groupId = widget.groupId.trim().isNotEmpty
          ? widget.groupId.trim()
          : widget.groupName.trim();
      final entries = await _timetableService.getForGroup(groupId);
      if (!mounted) return;
      setState(() {
        _timetableEntries = entries;
        _timetableLoading = false;
        _timetableError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _timetableLoading = false;
        _timetableError = error is ApiException
            ? error.message
            : 'Unable to load class timetable.';
      });
    }
  }

  void _changeTimetableWeek(int offset) {
    setState(() {
      _timetableWeekStart = _timetableWeekStart.add(Duration(days: offset * 7));
    });
  }

  void _goToTimetableToday() {
    final today = DateTime.now();
    setState(() {
      _timetableWeekStart = today.subtract(Duration(days: today.weekday - 1));
    });
  }

  void _changeMonth(int offset) {
    setState(() {
      if (_view == _CalendarView.month) {
        _displayedMonth = DateTime(
          _displayedMonth.year,
          _displayedMonth.month + offset,
        );
        _selectedDate = DateTime(
          _displayedMonth.year,
          _displayedMonth.month,
          1,
        );
      } else {
        final dayOffset = _view == _CalendarView.week ? 7 : 1;
        _selectedDate = _selectedDate.add(Duration(days: offset * dayOffset));
        _displayedMonth = DateTime(_selectedDate.year, _selectedDate.month);
      }
    });
  }

  void _goToToday() {
    final today = DateTime.now();
    setState(() {
      _displayedMonth = DateTime(today.year, today.month);
      _selectedDate = DateUtils.dateOnly(today);
    });
  }

  List<CalendarEvent> _eventsForDate(DateTime date) {
    final day = DateUtils.dateOnly(date);
    return _events.where((event) {
      final start = DateUtils.dateOnly(event.startDate);
      final end = DateUtils.dateOnly(event.endDate ?? event.startDate);
      return !day.isBefore(start) && !day.isAfter(end);
    }).toList();
  }

  List<DateTime> _monthDates() {
    final first = DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    final firstCell = first.subtract(Duration(days: first.weekday % 7));
    return List.generate(
      42,
      (index) => DateUtils.dateOnly(firstCell.add(Duration(days: index))),
    );
  }

  List<DateTime> _weekDates() {
    final first = _selectedDate.subtract(
      Duration(days: _selectedDate.weekday % 7),
    );
    return List.generate(
      7,
      (index) => DateUtils.dateOnly(first.add(Duration(days: index))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.quickAccessTitle != null
          ? QuickAccessAppBar(title: widget.quickAccessTitle!)
          : AppBar(
              backgroundColor: const Color(0xFFF7FAFC),
              foregroundColor: const Color(0xFF26344F),
              elevation: 0,
              centerTitle: true,
              title: Text(
                'Future Events',
                style: GoogleFonts.poppins(
                  color: const Color(0xFF26344F),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFF26344F)),
                onPressed: _goBack,
              ),
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(1),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFE3E8EF)),
                    ),
                  ),
                  child: SizedBox(height: 1),
                ),
              ),
            ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!widget.isEdit) ...[
              Text(
                '${widget.groupName} Upcoming Events!',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 8),
              _buildReferenceHeader(),
              const SizedBox(height: 10),
              _buildUpcomingEventsList(),
              const SizedBox(height: 14),
              _buildEventsCalendarHeading(),
              const SizedBox(height: 5),
              _buildCalendarToolbar(),
            ],
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_errorMessage != null)
              _buildErrorState()
            else if (widget.isEdit)
              _buildEditContent()
            else ...[
              if (_view == _CalendarView.day)
                _buildDayView()
              else
                _buildCalendarGrid(
                  dates: _view == _CalendarView.month
                      ? _monthDates()
                      : _weekDates(),
                ),
              if (_events.isEmpty) _buildMessage('No events scheduled'),
            ],
            if (!widget.isEdit) ...[
              const SizedBox(height: 14),
              _buildClassTimetableSection(),
            ],
          ],
        ),
      ),
      bottomNavigationBar: widget.studentView
          ? const AppBottomNavigation()
          : widget.isStaffView
          ? ReusableBottomNavigationBar(
              currentIndex: _selectedBottomIndex,
              onItemSelected: (index) {
                if (index == 4) {
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
                  return;
                }
                setState(() => _selectedBottomIndex = index);
              },
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.home),
                  label: l10n.home,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.person),
                  label: l10n.user,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.info),
                  label: l10n.dashboard,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.help),
                  label: l10n.support,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.logout),
                  label: l10n.logout,
                ),
              ],
            )
          : AdminBottomNavigationBar(
              currentIndex: _selectedBottomIndex,
              onItemSelected: (index) =>
                  setState(() => _selectedBottomIndex = index),
            ),
    );
  }

  Widget _buildReferenceHeader() {
    return Container(
      padding: const EdgeInsets.only(left: 10),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: Color(0xFF2BAAC8), width: 3)),
      ),
      child: Text(
        'Future Upcoming Events & Reminders',
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF26344F),
        ),
      ),
    );
  }

  Widget _buildUpcomingEventsList() {
    if (_isLoading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Upcoming List of Events',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 6),
          const SizedBox(
            height: 92,
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }

    if (_errorMessage != null) {
      return const SizedBox.shrink();
    }

    final today = DateUtils.dateOnly(DateTime.now());
    final upcoming = _events.where((event) {
      final end = DateUtils.dateOnly(event.endDate ?? event.startDate);
      return !end.isBefore(today);
    }).toList()..sort((a, b) => a.startDate.compareTo(b.startDate));

    if (upcoming.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Upcoming List of Events',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 70,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border.all(color: const Color(0xFFE3E8EF)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'No upcoming events',
              style: GoogleFonts.poppins(
                color: AppColors.secondaryText,
                fontSize: 12,
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Upcoming List of Events',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryText,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: upcoming.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final event = upcoming[index];
              return LayoutBuilder(
                builder: (context, constraints) {
                  final width = MediaQuery.sizeOf(context).width;
                  final cardWidth = width >= 1100
                      ? 260.0
                      : width >= 700
                      ? 220.0
                      : 190.0;
                  return SizedBox(
                    width: cardWidth,
                    child: InkWell(
                      onTap: () => _showEventDetails(event),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          border: Border.all(color: const Color(0xFFE1E7EF)),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x0D26344F),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_formatEventDate(event.startDate)}${event.startTime != null && event.startTime!.trim().isNotEmpty ? ' • ${event.startTime}' : ''}${event.endTime != null && event.endTime!.trim().isNotEmpty ? ' - ${event.endTime}' : ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: _eventTextColor(event),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              event.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryText,
                              ),
                            ),
                            if (event.description.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                event.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 9,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEventsCalendarHeading() {
    return Container(
      padding: const EdgeInsets.only(left: 10),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: Color(0xFF2BAAC8), width: 3)),
      ),
      child: Text(
        'Events Calendar',
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF26344F),
        ),
      ),
    );
  }

  static const _timetableDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  int _timetableMinutes(String value) {
    final match = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(value.trim());
    if (match == null) return 0;
    var hours = int.parse(match.group(1)!);
    final minutes = int.parse(match.group(2)!);
    final isPm = value.toUpperCase().contains('PM');
    if (isPm && hours != 12) hours += 12;
    if (!isPm && hours == 12) hours = 0;
    return hours * 60 + minutes;
  }

  List<ClassTimetableEntry> _timetableEntriesForDay(String day) {
    final entries = _timetableEntries
        .where((entry) => entry.day.toLowerCase() == day.toLowerCase())
        .toList();
    entries.sort(
      (a, b) => _timetableMinutes(
        a.startTime,
      ).compareTo(_timetableMinutes(b.startTime)),
    );
    return entries;
  }

  Widget _buildClassTimetableSection() {
    final weekEnd = _timetableWeekStart.add(const Duration(days: 6));
    final range =
        '${_monthNames[_timetableWeekStart.month - 1].substring(0, 3)} ${_timetableWeekStart.day} – ${_monthNames[weekEnd.month - 1].substring(0, 3)} ${weekEnd.day}, ${weekEnd.year}';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: const Color(0xFFE1E7EF)),
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D26344F),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Separate Class Timetable Calendar',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _CompactToolbarButton(
                label: '<',
                onTap: () => _changeTimetableWeek(-1),
                width: 32,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  range,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              _CompactToolbarButton(
                label: '>',
                onTap: () => _changeTimetableWeek(1),
                width: 32,
              ),
              const SizedBox(width: 6),
              _CompactToolbarButton(label: 'today', onTap: _goToTimetableToday),
            ],
          ),
          const SizedBox(height: 8),
          if (_timetableLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_timetableError != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  Text(
                    _timetableError!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(color: Colors.red, fontSize: 11),
                  ),
                  TextButton(
                    onPressed: _loadTimetable,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = constraints.maxWidth >= 700
                    ? (constraints.maxWidth - 24) / 7
                    : 112.0;
                return SizedBox(
                  height: 150,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const ClampingScrollPhysics(),
                    itemCount: _timetableDays.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 4),
                    itemBuilder: (context, index) {
                      final day = _timetableDays[index];
                      final date = _timetableWeekStart.add(
                        Duration(days: index),
                      );
                      final entries = _timetableEntriesForDay(day);
                      return SizedBox(
                        width: cardWidth,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFBFDFE),
                            border: Border.all(color: const Color(0xFFE4EAF1)),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${day.substring(0, 3)} ${date.day}',
                                style: GoogleFonts.poppins(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryText,
                                ),
                              ),
                              const Divider(height: 6),
                              if (entries.isEmpty)
                                Expanded(
                                  child: Center(
                                    child: Text(
                                      '-',
                                      style: GoogleFonts.poppins(
                                        fontSize: 9,
                                        color: AppColors.hintText,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                Expanded(
                                  child: ListView.separated(
                                    physics: const ClampingScrollPhysics(),
                                    itemCount: entries.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 3),
                                    itemBuilder: (context, entryIndex) {
                                      final entry = entries[entryIndex];
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.blueButton
                                              .withValues(alpha: 0.10),
                                          borderRadius: BorderRadius.circular(
                                            3,
                                          ),
                                        ),
                                        child: Text(
                                          '${entry.startTime}-${entry.endTime}\n${entry.subject}${entry.room.isNotEmpty ? ' • ${entry.room}' : ''}',
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.poppins(
                                            fontSize: 8,
                                            height: 1.15,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primaryText,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildCalendarToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE3E8EF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _CompactToolbarButton(
            label: 'month',
            selected: _view == _CalendarView.month,
            onTap: () => setState(() => _view = _CalendarView.month),
          ),
          _CompactToolbarButton(
            label: 'week',
            selected: _view == _CalendarView.week,
            onTap: () => setState(() => _view = _CalendarView.week),
          ),
          _CompactToolbarButton(
            label: 'day',
            selected: _view == _CalendarView.day,
            onTap: () => setState(() => _view = _CalendarView.day),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              _monthTitle(_displayedMonth),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryText,
              ),
            ),
          ),
          const Spacer(),
          _CompactToolbarButton(label: 'today', onTap: _goToToday),
          _CompactToolbarButton(
            label: '<',
            onTap: () => _changeMonth(-1),
            width: 25,
          ),
          _CompactToolbarButton(
            label: '>',
            onTap: () => _changeMonth(1),
            width: 25,
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid({required List<DateTime> dates}) {
    final maxEventsPerDate = dates.fold<int>(
      0,
      (maximum, date) => math.max(maximum, _eventsForDate(date).length),
    );
    final cellHeight = math.max(70.0, 28.0 + maxEventsPerDate * 13.0);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E6ED)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x100F2747),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: _weekdayNames
                .map(
                  (name) => Expanded(child: Center(child: _weekdayLabel(name))),
                )
                .toList(),
          ),
          const Divider(height: 1, color: Color(0xFFE3E8EF)),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: dates.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: cellHeight,
              crossAxisSpacing: 0,
              mainAxisSpacing: 0,
            ),
            itemBuilder: (context, index) {
              final date = dates[index];
              return _buildDateCell(date);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDateCell(DateTime date) {
    final events = _eventsForDate(date);
    final isToday = DateUtils.isSameDay(date, DateTime.now());
    final isSelected = DateUtils.isSameDay(date, _selectedDate);
    final isOutsideMonth = date.month != _displayedMonth.month;

    return InkWell(
      onTap: () => setState(() => _selectedDate = date),
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.fromLTRB(5, 4, 4, 4),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFEAF7FA)
              : isOutsideMonth
              ? const Color(0xFFF8FAFC)
              : AppColors.white,
          border: Border(
            right: const BorderSide(color: Color(0xFFE7ECF2)),
            bottom: const BorderSide(color: Color(0xFFE7ECF2)),
            top: isToday
                ? const BorderSide(color: Color(0xFF2BAAC8), width: 2)
                : BorderSide.none,
            left: isToday
                ? const BorderSide(color: Color(0xFF2BAAC8), width: 2)
                : BorderSide.none,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Text(
                '${date.day}',
                style: GoogleFonts.poppins(
                  fontSize: 9,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                  color: isOutsideMonth
                      ? AppColors.hintText
                      : AppColors.primaryText,
                ),
              ),
            ),
            ...events.map(_eventChip),
          ],
        ),
      ),
    );
  }

  Widget _eventChip(CalendarEvent event) {
    final color = _eventColor(event);
    return InkWell(
      onTap: () => _showEventDetails(event),
      borderRadius: BorderRadius.circular(2),
      child: Container(
        margin: const EdgeInsets.only(top: 3),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          border: Border(left: BorderSide(color: color, width: 3)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          event.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 8,
            height: 1.1,
            fontWeight: FontWeight.w700,
            color: _eventTextColor(color),
          ),
        ),
      ),
    );
  }

  Future<void> _showEventDetails(CalendarEvent event) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(20, 16, 8, 0),
        contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        actionsPadding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        title: Row(
          children: [
            const Expanded(child: Text('Calendar Event Detail')),
            IconButton(
              tooltip: 'Close',
              onPressed: () => Navigator.of(dialogContext).pop(),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                event.title,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _eventTextColor(event),
                  backgroundColor: _eventColor(event),
                ),
              ),
              if (event.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('Description:'),
                const SizedBox(height: 3),
                Text(event.description),
              ],
              const SizedBox(height: 12),
              _detailRow('Start Date', _formatEventDate(event.startDate)),
              _detailRow(
                'End Date',
                _formatEventDate(event.endDate ?? event.startDate),
              ),
              if (event.category != null && event.category!.isNotEmpty)
                _detailRow('Category', event.category!),
              if (event.startTime != null)
                _detailRow('Start Time', event.startTime!),
              if (event.endTime != null) _detailRow('End Time', event.endTime!),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text('$label: $value'),
    );
  }

  String _formatEventDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Widget _buildDayView() {
    final events = _eventsForDate(_selectedDate);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _dateTitle(_selectedDate),
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        if (events.isEmpty)
          _buildMessage('No events scheduled for this day.')
        else
          ...events.map(
            (event) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.event, color: AppColors.orangeButton),
                title: Text(event.title),
                subtitle: Text(_eventDetails(event)),
              ),
            ),
          ),
      ],
    );
  }

  Color _eventColor(CalendarEvent event) {
    final value = event.color.replaceFirst('#', '');
    final parsed = int.tryParse(value, radix: 16);
    return parsed == null ? AppColors.yellowButton : Color(0xFF000000 | parsed);
  }

  Color _eventTextColor(dynamic eventOrColor) {
    final color = eventOrColor is CalendarEvent
        ? _eventColor(eventOrColor)
        : eventOrColor as Color;
    final brightness = ThemeData.estimateBrightnessForColor(color);
    return brightness == Brightness.dark ? Colors.white : Colors.black;
  }

  Widget _buildEditContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            onPressed: () => _openEventForm(),
            icon: const Icon(Icons.add, size: 17),
            label: const Text('Add event'),
          ),
        ),
        const SizedBox(height: 10),
        if (_events.isEmpty) _buildMessage('No upcoming events'),
        ..._events.map(
          (event) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            shape: Border(
              left: BorderSide(color: _eventColor(event), width: 4),
            ),
            child: ListTile(
              title: Text(
                event.title,
                style: TextStyle(
                  color: _eventTextColor(event),
                  backgroundColor: _eventColor(event),
                ),
              ),
              subtitle: Text(
                '${_dateTitle(event.startDate)}\n${_eventDetails(event)}',
              ),
              isThreeLine: true,
              trailing: Wrap(
                children: [
                  IconButton(
                    tooltip: 'Edit event',
                    onPressed: event.groupEvent == null
                        ? null
                        : () => _openEventForm(event.groupEvent!),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: 'Delete event',
                    onPressed: event.groupEvent == null
                        ? null
                        : () => _deleteEvent(event.groupEvent!),
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openEventForm([GroupEvent? event]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _GroupEventForm(
          service: _eventService,
          groupId: widget.groupId,
          groupName: widget.groupName,
          event: event,
        ),
      ),
    );
    if (saved == true && mounted) {
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.teacherFutureEventCalendar,
        arguments: Group(id: widget.groupId, name: widget.groupName),
      );
    }
  }

  Future<void> _deleteEvent(GroupEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete event?'),
        content: Text('Delete "${event.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _eventService.deleteEvent(event);
      if (mounted) _loadEvents();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to delete event: $error')),
        );
      }
    }
  }

  Widget _buildMessage(String message, {bool isError = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            color: isError ? Colors.red : AppColors.secondaryText,
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Column(
        children: [
          _buildMessage(_errorMessage!, isError: true),
          TextButton.icon(
            onPressed: _loadEvents,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  String _eventDetails(CalendarEvent event) {
    final time = [
      event.startTime,
      event.endTime,
    ].whereType<String>().join(' - ');
    if (time.isNotEmpty && event.description.isNotEmpty) {
      return '$time\n${event.description}';
    }
    if (time.isNotEmpty) {
      return time;
    }
    return event.description.isNotEmpty ? event.description : 'All day';
  }

  String _monthTitle(DateTime date) =>
      '${_monthNames[date.month - 1]} ${date.year}';

  String _dateTitle(DateTime date) =>
      '${_weekdayNames[date.weekday % 7]}, ${_monthTitle(date)} ${date.day}';

  Widget _weekdayLabel(String name) {
    return Container(
      height: 34,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Color(0xFFF7FAFC),
        border: Border(right: BorderSide(color: Color(0xFFE7ECF2))),
      ),
      child: Text(
        name,
        style: GoogleFonts.poppins(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF53627A),
        ),
      ),
    );
  }

  static const _weekdayNames = [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];
  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
}

class _GroupEventForm extends StatefulWidget {
  const _GroupEventForm({
    required this.service,
    required this.groupId,
    required this.groupName,
    this.event,
  });

  final GroupEventService service;
  final String groupId;
  final String groupName;
  final GroupEvent? event;

  @override
  State<_GroupEventForm> createState() => _GroupEventFormState();
}

class _GroupEventFormState extends State<_GroupEventForm> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _startTimeController;
  late final TextEditingController _endTimeController;
  late DateTime _date;
  late String _color;
  String? _selectedGroupId;
  List<Group> _groups = [];
  bool _groupsLoading = true;
  bool _saving = false;
  String? _error;

  void _goBack() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(
        AppRoutes.teacherFutureEventCalendar,
        arguments: Group(id: widget.groupId, name: widget.groupName),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    _titleController = TextEditingController(text: event?.title ?? '');
    _descriptionController = TextEditingController(
      text: event?.description ?? '',
    );
    _startTimeController = TextEditingController(text: event?.startTime ?? '');
    _endTimeController = TextEditingController(text: event?.endTime ?? '');
    _date = event?.startDate ?? DateUtils.dateOnly(DateTime.now());
    _color = event?.color ?? '#FF9800';
    _selectedGroupId = widget.groupId;
    _loadGroups();
  }

  Future<void> _loadGroups() async {
    try {
      final groups = await GroupService().getGroups();
      if (!mounted) return;
      Group? matchingGroup;
      for (final group in groups) {
        final groupEventId =
            group.id.toUpperCase().startsWith('MMHS-2022-') ||
                group.id.toUpperCase().startsWith('SAMUNI-2022-')
            ? group.id
            : generateGroupDatabaseId(group.name);
        if (groupEventId == widget.groupId ||
            group.id == widget.groupId ||
            group.name.trim() == widget.groupName.trim()) {
          matchingGroup = group;
          break;
        }
      }
      setState(() {
        _groups = groups;
        _selectedGroupId = matchingGroup == null
            ? _selectedGroupId
            : _eventGroupId(matchingGroup);
        _groupsLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _groupsLoading = false);
    }
  }

  String _eventGroupId(Group group) {
    final id = group.id.trim();
    final normalizedId = id.toUpperCase();
    if (normalizedId.startsWith('MMHS-2022-') ||
        normalizedId.startsWith('SAMUNI-2022-')) {
      return id;
    }
    return generateGroupDatabaseId(group.name.isEmpty ? id : group.name);
  }

  String? _dropdownGroupId() {
    for (final group in _groups) {
      if (_eventGroupId(group) == _selectedGroupId) return _selectedGroupId;
    }
    return null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (selected != null) setState(() => _date = DateUtils.dateOnly(selected));
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Title is required.');
      return;
    }
    final groupId = _selectedGroupId;
    final normalizedGroupId = (groupId ?? '').toLowerCase();
    if (groupId == null ||
        groupId.isEmpty ||
        normalizedGroupId == 'unknown' ||
        normalizedGroupId == 'mmhs-2022-unknown' ||
        normalizedGroupId == 'samuni-2022-unknown') {
      setState(() => _error = 'Select a group before saving the event.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final event = GroupEvent(
      id: widget.event?.id ?? '',
      groupId: groupId,
      title: title,
      startDate: _date,
      endDate: _date,
      startTime: _emptyToNull(_startTimeController.text),
      endTime: _emptyToNull(_endTimeController.text),
      description: _descriptionController.text.trim(),
      createdBy: widget.event?.createdBy ?? '',
      color: _color,
    );
    try {
      if (widget.event == null) {
        await widget.service.createEvent(event);
      } else {
        await widget.service.updateEvent(event);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Unable to save event: $error';
        });
      }
    }
  }

  String? _emptyToNull(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.event != null;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.topBar,
        centerTitle: true,
        title: Text(
          isEditing ? 'Edit Event' : 'Add Event',
          style: AppTextStyles.appTitle,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: _goBack,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _dropdownGroupId(),
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Select group'),
              items: _groups
                  .map(
                    (group) => DropdownMenuItem<String>(
                      value: _eventGroupId(group),
                      child: Text(group.name),
                    ),
                  )
                  .toList(),
              onChanged: _groupsLoading
                  ? null
                  : (value) => setState(() => _selectedGroupId = value),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              readOnly: true,
              controller: TextEditingController(text: _formatDate(_date)),
              onTap: _pickDate,
              decoration: const InputDecoration(
                labelText: 'Date',
                suffixIcon: Icon(Icons.calendar_month),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _startTimeController,
                    decoration: const InputDecoration(labelText: 'Start time'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _endTimeController,
                    decoration: const InputDecoration(labelText: 'End time'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Event Color',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              children: _colorOptions.map((color) {
                final selected = _color == color;
                return GestureDetector(
                  onTap: () => setState(() => _color = color),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: _parseColor(color),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? AppColors.primaryText
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: selected
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(_saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AdminBottomNavigationBar(
        currentIndex: 2,
        onItemSelected: (_) {},
      ),
    );
  }

  Color _parseColor(String value) {
    final parsed = int.tryParse(value.replaceFirst('#', ''), radix: 16);
    return parsed == null ? AppColors.yellowButton : Color(0xFF000000 | parsed);
  }

  static const _colorOptions = [
    '#FF9800',
    '#2196F3',
    '#4CAF50',
    '#E91E63',
    '#9C27B0',
    '#607D8B',
  ];
}

class _CompactToolbarButton extends StatelessWidget {
  const _CompactToolbarButton({
    required this.label,
    required this.onTap,
    this.selected = false,
    this.width,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 19,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          backgroundColor: selected
              ? const Color(0xFF26344F)
              : const Color(0xFFF7FAFC),
          foregroundColor: selected ? Colors.white : const Color(0xFF53627A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
            side: const BorderSide(color: Color(0xFFDDE5EE)),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(fontSize: 8, fontWeight: FontWeight.w400),
        ),
      ),
    );
  }
}
