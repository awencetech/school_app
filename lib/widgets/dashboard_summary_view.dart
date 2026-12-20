import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/admin_message.dart';
import '../models/group_event.dart';
import '../models/news_item.dart';
import '../models/school_news.dart';
import '../routes/app_routes.dart';
import '../services/admin_message_service.dart';
import '../services/group_event_service.dart';
import '../services/school_config_service.dart';
import '../services/school_news_service.dart';
import 'cards/important_news_marquee.dart';

class DashboardSummaryView extends StatefulWidget {
  const DashboardSummaryView({
    super.key,
    required this.initialRole,
    this.showRoleTabs = true,
    this.onBack,
  });

  final String initialRole;
  final bool showRoleTabs;
  final VoidCallback? onBack;

  @override
  State<DashboardSummaryView> createState() => _DashboardSummaryViewState();
}

class _DashboardSummaryViewState extends State<DashboardSummaryView> {
  final _messageService = AdminMessageService();
  final _eventService = GroupEventService();
  final _newsService = SchoolNewsService();
  late String _viewerRole;
  late String _selectedRole;
  late Future<List<AdminMessage>> _messagesFuture;
  late Future<List<CalendarEvent>> _eventsFuture;
  late Future<List<SchoolNews>> _newsFuture;

  @override
  void initState() {
    super.initState();
    _viewerRole = _normalizeRole(widget.initialRole);
    _selectedRole = _viewerRole;
    _loadData();
  }

  static String _normalizeRole(String role) {
    final normalizedRole = role.trim().toLowerCase();
    return switch (normalizedRole) {
      'admin' => 'admin',
      'staff' => 'staff',
      _ => 'student',
    };
  }

  List<String> get _availableRoles => _viewerRole == 'staff'
      ? const ['staff', 'admin']
      : const ['student', 'admin'];

  String _roleLabel(String role) => switch (role) {
    'student' => 'User Dash',
    'staff' => 'Staff Dash',
    _ => 'Admin Dash',
  };

  Future<List<AdminMessage>> _loadMessages(String role) => role == 'student'
      ? _messageService.getStudentMessages()
      : _messageService.getMessagesForRole(role);

  void _loadData() {
    _messagesFuture = _loadMessages(_selectedRole);
    _eventsFuture = _eventService.getCalendarEvents();
    _newsFuture = _newsService.getSchoolNews(onlyPublished: true);
  }

  void _selectRole(String role) {
    final normalizedRole = _normalizeRole(role);
    if (normalizedRole == _selectedRole) return;
    setState(() {
      _selectedRole = normalizedRole;
      _messagesFuture = _loadMessages(_selectedRole);
    });
  }

  String get _messagesRoute => switch (_viewerRole) {
    'admin' => AppRoutes.adminQuickMessages,
    'staff' => AppRoutes.staffDashboardMessages,
    _ => AppRoutes.studentDashboardMessages,
  };

  String get _newsRoute => switch (_viewerRole) {
    'admin' => AppRoutes.adminSchoolNews,
    'staff' => AppRoutes.staffAnnouncements,
    _ => AppRoutes.studentMoreOptions,
  };

  String get _calendarRoute => switch (_viewerRole) {
    'admin' => AppRoutes.adminQuickCalendar,
    'staff' => AppRoutes.staffEventCalendar,
    _ => AppRoutes.studentDashboardCalendar,
  };

  @override
  Widget build(BuildContext context) {
    final runningItems = context.watch<SchoolConfigService>().runningItems;
    final tickerItems = runningItems
        .map((item) => NewsItem(title: item, description: ''))
        .toList(growable: false);

    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 760;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (widget.onBack != null) ...[
                    IconButton(
                      tooltip: 'Back to dashboard',
                      onPressed: widget.onBack,
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    'Dashboard',
                    style: const TextStyle(
                      color: Color(0xFF303C5C),
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (widget.showRoleTabs) ...[
                Row(
                  children: [
                    for (final (index, role) in _availableRoles.indexed) ...[
                      if (index > 0) const SizedBox(width: 6),
                      Expanded(
                        child: _RoleTab(
                          label: _roleLabel(role),
                          selected: _selectedRole == role,
                          onTap: () => _selectRole(role),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
              ],
              ImportantNewsMarquee(
                items: tickerItems,
                height: 36,
                horizontalPadding: 0,
              ),
              const SizedBox(height: 12),
              if (twoColumns)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _messagesCard(),
                          const SizedBox(height: 12),
                          _eventsCard(),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _newsCard(),
                          const SizedBox(height: 12),
                          _calendarCard(),
                        ],
                      ),
                    ),
                  ],
                )
              else ...[
                _messagesCard(),
                const SizedBox(height: 12),
                _newsCard(),
                const SizedBox(height: 12),
                _eventsCard(),
                const SizedBox(height: 12),
                _calendarCard(),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _messagesCard() => _SummaryCard(
    title: 'New Messages',
    route: _messagesRoute,
    child: FutureBuilder<List<AdminMessage>>(
      future: _messagesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _SummaryStatus('Loading messages...');
        }
        if (snapshot.hasError) {
          return _SummaryRetry(
            message: 'Unable to load messages.',
            onRetry: () =>
                setState(() => _messagesFuture = _loadMessages(_selectedRole)),
          );
        }
        final messages = [...?snapshot.data]
          ..sort((first, second) {
            if (first.read != second.read) return first.read ? 1 : -1;
            return (second.createdAt ?? DateTime(1970)).compareTo(
              first.createdAt ?? DateTime(1970),
            );
          });
        final unreadCount = messages.where((message) => !message.read).length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '$unreadCount unread of ${messages.length} messages',
                style: const TextStyle(
                  color: Color(0xFF687386),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (messages.isEmpty)
              const _SummaryStatus('No messages available.')
            else
              for (final message in messages.take(10))
                _MessageSummaryRow(message: message),
          ],
        );
      },
    ),
  );

  Widget _newsCard() => _SummaryCard(
    title: 'News',
    route: _newsRoute,
    child: FutureBuilder<List<SchoolNews>>(
      future: _newsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _SummaryStatus('Loading school news...');
        }
        if (snapshot.hasError) {
          return _SummaryRetry(
            message: 'Unable to load school news.',
            onRetry: () => setState(
              () =>
                  _newsFuture = _newsService.getSchoolNews(onlyPublished: true),
            ),
          );
        }
        final news = [...?snapshot.data]
          ..sort((first, second) {
            return (second.date ?? DateTime(1970)).compareTo(
              first.date ?? DateTime(1970),
            );
          });
        if (news.isEmpty) {
          return const _SummaryStatus('No published news.');
        }
        return Column(
          children: [for (final item in news) _NewsSummaryRow(news: item)],
        );
      },
    ),
  );

  Widget _eventsCard() => _SummaryCard(
    title: 'Upcoming Events & Reminders',
    route: _calendarRoute,
    child: FutureBuilder<List<CalendarEvent>>(
      future: _eventsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _SummaryStatus('Loading events...');
        }
        if (snapshot.hasError) {
          return _SummaryRetry(
            message: 'Unable to load events.',
            onRetry: () => setState(
              () => _eventsFuture = _eventService.getCalendarEvents(),
            ),
          );
        }
        final today = DateUtils.dateOnly(DateTime.now());
        final events = [
          ...?snapshot.data,
        ]..sort((first, second) => first.startDate.compareTo(second.startDate));
        final upcoming = events
            .where((event) {
              final endDate = DateUtils.dateOnly(
                event.endDate ?? event.startDate,
              );
              return !endDate.isBefore(today);
            })
            .take(5)
            .toList();
        if (upcoming.isEmpty) {
          return const _SummaryStatus('No upcoming events.');
        }
        return Column(
          children: [
            for (final event in upcoming) _EventSummaryRow(event: event),
          ],
        );
      },
    ),
  );

  Widget _calendarCard() => _SummaryCard(
    title: 'Calendar',
    route: _calendarRoute,
    maxBodyHeight: 340,
    child: FutureBuilder<List<CalendarEvent>>(
      future: _eventsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _SummaryStatus('Loading calendar...');
        }
        if (snapshot.hasError) {
          return _SummaryRetry(
            message: 'Calendar events are unavailable.',
            onRetry: () => setState(
              () => _eventsFuture = _eventService.getCalendarEvents(),
            ),
          );
        }
        return _SummaryCalendar(
          events: snapshot.data ?? const [],
          fullCalendarRoute: _calendarRoute,
        );
      },
    ),
  );
}

class _RoleTab extends StatelessWidget {
  const _RoleTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFE5E9ED) : Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected
                  ? const Color(0xFF9BA7B5)
                  : const Color(0xFFD8DDE4),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: const Color(0xFF303C5C),
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.route,
    required this.child,
    this.maxBodyHeight = 280,
  });

  final String title;
  final String route;
  final Widget child;
  final double maxBodyHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFD9DEE5)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: const Color(0xFFEEEEEE),
            padding: const EdgeInsets.fromLTRB(10, 7, 6, 7),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF222222),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pushNamed(route),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF425779),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: const Size(44, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('View all', style: TextStyle(fontSize: 10)),
                ),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxBodyHeight),
            child: Scrollbar(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                physics: const ClampingScrollPhysics(),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageSummaryRow extends StatelessWidget {
  const _MessageSummaryRow({required this.message});

  final AdminMessage message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE7E9ED))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  message.subject.isEmpty
                      ? 'Untitled message'
                      : message.subject,
                  style: const TextStyle(
                    color: Color(0xFF303847),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (message.createdAt != null)
                Text(
                  DateFormat('d MMM').format(message.createdAt!),
                  style: const TextStyle(
                    color: Color(0xFF7C8798),
                    fontSize: 10,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            message.senderName,
            style: const TextStyle(color: Color(0xFF687386), fontSize: 10),
          ),
          if (message.message.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              message.message,
              style: const TextStyle(
                color: Color(0xFF49566B),
                fontSize: 11,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NewsSummaryRow extends StatelessWidget {
  const _NewsSummaryRow({required this.news});

  final SchoolNews news;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FBFF),
        border: Border.all(color: const Color(0xFFD7E3F2)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            news.title.isEmpty ? 'Untitled news' : news.title,
            style: const TextStyle(
              color: Color(0xFF22324A),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (news.date != null) ...[
            const SizedBox(height: 2),
            Text(
              DateFormat('dd MMM yyyy').format(news.date!),
              style: const TextStyle(color: Color(0xFF7C8798), fontSize: 10),
            ),
          ],
          if (news.news.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              news.news,
              style: const TextStyle(
                color: Color(0xFF355C8A),
                fontSize: 11,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EventSummaryRow extends StatelessWidget {
  const _EventSummaryRow({required this.event});

  final CalendarEvent event;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE7E9ED))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Text(
              DateFormat('d MMM').format(event.startDate),
              style: const TextStyle(
                color: Color(0xFF269B79),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: const TextStyle(
                    color: Color(0xFF303847),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (event.description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    event.category ?? event.description,
                    style: const TextStyle(
                      color: Color(0xFF687386),
                      fontSize: 10,
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStatus extends StatelessWidget {
  const _SummaryStatus(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        message,
        style: const TextStyle(color: Color(0xFF687386), fontSize: 11),
      ),
    );
  }
}

class _SummaryRetry extends StatelessWidget {
  const _SummaryRetry({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _SummaryStatus(message)),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    );
  }
}

enum _SummaryCalendarMode { month, week, day }

class _SummaryCalendar extends StatefulWidget {
  const _SummaryCalendar({
    required this.events,
    required this.fullCalendarRoute,
  });

  final List<CalendarEvent> events;
  final String fullCalendarRoute;

  @override
  State<_SummaryCalendar> createState() => _SummaryCalendarState();
}

class _SummaryCalendarState extends State<_SummaryCalendar> {
  late DateTime _selectedDate;
  _SummaryCalendarMode _mode = _SummaryCalendarMode.month;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateUtils.dateOnly(DateTime.now());
  }

  void _navigate(int direction) {
    setState(() {
      _selectedDate = switch (_mode) {
        _SummaryCalendarMode.month => DateTime(
          _selectedDate.year,
          _selectedDate.month + direction,
          1,
        ),
        _SummaryCalendarMode.week => _selectedDate.add(
          Duration(days: direction * 7),
        ),
        _SummaryCalendarMode.day => _selectedDate.add(
          Duration(days: direction),
        ),
      };
    });
  }

  List<DateTime> _visibleDates() {
    if (_mode == _SummaryCalendarMode.day) return [_selectedDate];
    final first = _mode == _SummaryCalendarMode.month
        ? DateTime(_selectedDate.year, _selectedDate.month)
        : _selectedDate.subtract(Duration(days: _selectedDate.weekday % 7));
    final start = _mode == _SummaryCalendarMode.month
        ? first.subtract(Duration(days: first.weekday % 7))
        : first;
    return List.generate(
      _mode == _SummaryCalendarMode.month ? 42 : 7,
      (index) => DateUtils.dateOnly(start.add(Duration(days: index))),
    );
  }

  List<CalendarEvent> _eventsForDate(DateTime date) {
    final day = DateUtils.dateOnly(date);
    return widget.events.where((event) {
      final start = DateUtils.dateOnly(event.startDate);
      final end = DateUtils.dateOnly(event.endDate ?? event.startDate);
      return !day.isBefore(start) && !day.isAfter(end);
    }).toList();
  }

  String get _rangeTitle {
    if (_mode == _SummaryCalendarMode.day) {
      return DateFormat('EEE, d MMM yyyy').format(_selectedDate);
    }
    if (_mode == _SummaryCalendarMode.week) {
      final dates = _visibleDates();
      return '${DateFormat('d MMM').format(dates.first)} - ${DateFormat('d MMM yyyy').format(dates.last)}';
    }
    return DateFormat('MMMM yyyy').format(_selectedDate);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final mode in _SummaryCalendarMode.values)
              Expanded(
                child: _CalendarModeButton(
                  label: switch (mode) {
                    _SummaryCalendarMode.month => 'Month',
                    _SummaryCalendarMode.week => 'Week',
                    _SummaryCalendarMode.day => 'Day',
                  },
                  selected: _mode == mode,
                  onTap: () => setState(() => _mode = mode),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            IconButton(
              tooltip: 'Previous ${_mode.name}',
              visualDensity: VisualDensity.compact,
              onPressed: () => _navigate(-1),
              icon: const Icon(Icons.chevron_left, size: 20),
            ),
            Expanded(
              child: Text(
                _rangeTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF303C5C),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Next ${_mode.name}',
              visualDensity: VisualDensity.compact,
              onPressed: () => _navigate(1),
              icon: const Icon(Icons.chevron_right, size: 20),
            ),
            TextButton(
              onPressed: () => setState(
                () => _selectedDate = DateUtils.dateOnly(DateTime.now()),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: const Size(40, 30),
              ),
              child: const Text('Today', style: TextStyle(fontSize: 10)),
            ),
          ],
        ),
        if (_mode == _SummaryCalendarMode.day)
          _dayContents()
        else ...[
          Row(
            children: [
              for (final day in const ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
                Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: const TextStyle(
                        color: Color(0xFF687386),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _visibleDates().length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: 32,
            ),
            itemBuilder: (context, index) {
              final date = _visibleDates()[index];
              final inMonth = date.month == _selectedDate.month;
              final selected = DateUtils.isSameDay(date, _selectedDate);
              final hasEvents = _eventsForDate(date).isNotEmpty;
              return InkWell(
                onTap: () => setState(() => _selectedDate = date),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF3D74C5)
                            : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${date.day}',
                        style: TextStyle(
                          color: selected
                              ? Colors.white
                              : inMonth
                              ? const Color(0xFF303847)
                              : const Color(0xFFB4BBC5),
                          fontSize: 10,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (hasEvents)
                      Container(
                        width: 3,
                        height: 3,
                        decoration: const BoxDecoration(
                          color: Color(0xFF269B79),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _dayContents() {
    final events = _eventsForDate(_selectedDate);
    if (events.isEmpty) return const _SummaryStatus('No events on this day.');
    return Column(
      children: [for (final event in events) _EventSummaryRow(event: event)],
    );
  }
}

class _CalendarModeButton extends StatelessWidget {
  const _CalendarModeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? const Color(0xFFE5E9ED) : Colors.white,
          foregroundColor: const Color(0xFF303C5C),
          padding: const EdgeInsets.symmetric(vertical: 5),
          minimumSize: const Size(0, 28),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          side: BorderSide(
            color: selected ? const Color(0xFF9BA7B5) : const Color(0xFFD8DDE4),
          ),
        ),
        child: Text(label, style: const TextStyle(fontSize: 10)),
      ),
    );
  }
}
