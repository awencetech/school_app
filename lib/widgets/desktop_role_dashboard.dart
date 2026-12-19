import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/admin_message.dart';
import '../models/group_event.dart';
import '../models/news_item.dart';
import '../models/school_news.dart';
import '../services/admin_message_service.dart';
import '../services/group_event_service.dart';
import '../services/school_config_service.dart';
import '../services/school_news_service.dart';
import 'cards/important_news_marquee.dart';

class DesktopRoleDashboardLayout extends StatelessWidget {
  const DesktopRoleDashboardLayout({
    super.key,
    required this.leftPanel,
    required this.rightPanel,
  });

  final Widget leftPanel;
  final Widget rightPanel;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final leftWidth = constraints.maxWidth * 0.32;
        return ColoredBox(
          color: const Color(0xFFF3F5F8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: leftWidth,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8F9FB),
                    border: Border(right: BorderSide(color: Color(0xFFDCE2EA))),
                  ),
                  child: leftPanel,
                ),
              ),
              Expanded(child: rightPanel),
            ],
          ),
        );
      },
    );
  }
}

class ResponsiveRoleDashboardLayout extends StatelessWidget {
  const ResponsiveRoleDashboardLayout({
    super.key,
    required this.desktop,
    required this.leftPanel,
    required this.rightPanel,
  });

  final bool desktop;
  final Widget leftPanel;
  final Widget rightPanel;

  @override
  Widget build(BuildContext context) {
    if (!desktop) return leftPanel;
    return DesktopRoleDashboardLayout(
      leftPanel: leftPanel,
      rightPanel: rightPanel,
    );
  }
}

class ResponsiveRoleDashboardScrollView extends StatelessWidget {
  const ResponsiveRoleDashboardScrollView({
    super.key,
    required this.desktop,
    required this.padding,
    required this.leftContent,
    required this.rightPanel,
  });

  final bool desktop;
  final EdgeInsetsGeometry padding;
  final Widget leftContent;
  final Widget rightPanel;

  @override
  Widget build(BuildContext context) {
    return ResponsiveRoleDashboardLayout(
      desktop: desktop,
      leftPanel: SingleChildScrollView(padding: padding, child: leftContent),
      rightPanel: rightPanel,
    );
  }
}

class DesktopRoleDashboardNavigationBar extends StatelessWidget {
  const DesktopRoleDashboardNavigationBar({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  final int currentIndex;
  final List<BottomNavigationBarItem> items;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 68,
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF303956),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white.withValues(alpha: 0.78),
        selectedFontSize: 9,
        unselectedFontSize: 9,
        selectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.poppins(),
        elevation: 0,
        iconSize: 19,
        currentIndex: currentIndex,
        onTap: onTap,
        items: items,
      ),
    );
  }
}

class DesktopRoleDashboardFeed extends StatefulWidget {
  const DesktopRoleDashboardFeed({
    super.key,
    required this.role,
    required this.messageRoute,
    required this.calendarRoute,
  });

  final String role;
  final VoidCallback messageRoute;
  final VoidCallback calendarRoute;

  @override
  State<DesktopRoleDashboardFeed> createState() =>
      _DesktopRoleDashboardFeedState();
}

class _DesktopRoleDashboardFeedState extends State<DesktopRoleDashboardFeed> {
  late Future<List<AdminMessage>> _messagesFuture;
  late Future<List<CalendarEvent>> _eventsFuture;
  late Future<List<SchoolNews>> _newsFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _messagesFuture = AdminMessageService().getMessagesForRole(widget.role);
    _eventsFuture = GroupEventService().getCalendarEvents();
    _newsFuture = SchoolNewsService().getSchoolNews(onlyPublished: true);
  }

  void _retry() => setState(_loadData);

  @override
  Widget build(BuildContext context) {
    final config = context.watch<SchoolConfigService>();
    final announcements = config.runningItems
        .map((item) => NewsItem(title: item, description: ''))
        .toList();

    return ColoredBox(
      color: const Color(0xFFF3F5F8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 860;
          final cardColumns = compact
              ? Column(
                  children: [
                    _messagesCard(),
                    const SizedBox(height: 12),
                    _newsCard(),
                    const SizedBox(height: 12),
                    _eventsCard(),
                    const SizedBox(height: 12),
                    _calendarCard(),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          _messagesCard(),
                          const SizedBox(height: 14),
                          _eventsCard(),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        children: [
                          _newsCard(),
                          const SizedBox(height: 14),
                          _calendarCard(),
                        ],
                      ),
                    ),
                  ],
                );

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dashboard',
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF202B42),
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Messages, school news and upcoming events',
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF727D8E),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _retry,
                      tooltip: 'Refresh dashboard',
                      icon: const Icon(
                        Icons.refresh,
                        color: Color(0xFF51617A),
                        size: 20,
                      ),
                    ),
                  ],
                ),
                if (announcements.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ImportantNewsMarquee(
                    items: announcements,
                    height: 40,
                    horizontalPadding: 10,
                  ),
                ],
                const SizedBox(height: 14),
                cardColumns,
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _messagesCard() {
    return _DashboardSectionCard(
      title: 'Messages & notifications',
      icon: Icons.mark_email_unread_outlined,
      onOpen: widget.messageRoute,
      child: FutureBuilder<List<AdminMessage>>(
        future: _messagesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _LoadingContent();
          }
          if (snapshot.hasError) {
            return _ErrorContent(onRetry: _retry);
          }
          final messages = [...?snapshot.data]
            ..sort((a, b) {
              final aDate =
                  a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
              final bDate =
                  b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
              return bDate.compareTo(aDate);
            });
          if (messages.isEmpty) {
            return const _EmptyContent(message: 'No messages to show.');
          }
          return Column(
            children: [
              for (final message in messages.take(4))
                _DashboardFeedRow(
                  icon: message.read
                      ? Icons.mark_email_read_outlined
                      : Icons.mark_email_unread_outlined,
                  color: message.read
                      ? const Color(0xFF7C8A9B)
                      : const Color(0xFF3976C5),
                  title: message.subject,
                  subtitle: message.senderName,
                  date: message.createdAt,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _newsCard() {
    return _DashboardSectionCard(
      title: 'News',
      icon: Icons.newspaper_outlined,
      child: FutureBuilder<List<SchoolNews>>(
        future: _newsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _LoadingContent();
          }
          if (snapshot.hasError) {
            return _ErrorContent(onRetry: _retry);
          }
          final news = [...?snapshot.data]
            ..sort((a, b) {
              final aDate = a.date ?? DateTime.fromMillisecondsSinceEpoch(0);
              final bDate = b.date ?? DateTime.fromMillisecondsSinceEpoch(0);
              return bDate.compareTo(aDate);
            });
          if (news.isEmpty) {
            return const _EmptyContent(message: 'No published news.');
          }
          return Column(
            children: [
              for (final item in news.take(4))
                _DashboardFeedRow(
                  icon: Icons.article_outlined,
                  color: const Color(0xFFB36B2E),
                  title: item.title,
                  subtitle: item.news,
                  date: item.date,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _eventsCard() {
    return _DashboardSectionCard(
      title: 'Upcoming events',
      icon: Icons.event_note_outlined,
      onOpen: widget.calendarRoute,
      child: FutureBuilder<List<CalendarEvent>>(
        future: _eventsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _LoadingContent();
          }
          if (snapshot.hasError) {
            return _ErrorContent(onRetry: _retry);
          }
          final today = DateUtils.dateOnly(DateTime.now());
          final events = [...?snapshot.data]
            ..sort((a, b) => a.startDate.compareTo(b.startDate));
          final upcoming = events
              .where(
                (event) => !DateUtils.dateOnly(event.startDate).isBefore(today),
              )
              .take(4)
              .toList();
          if (upcoming.isEmpty) {
            return const _EmptyContent(message: 'No upcoming events.');
          }
          return Column(
            children: [
              for (final event in upcoming)
                _DashboardFeedRow(
                  icon: Icons.event_available_outlined,
                  color: const Color(0xFF269B79),
                  title: event.title,
                  subtitle: event.category ?? event.description,
                  date: event.startDate,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _calendarCard() {
    return _DashboardSectionCard(
      title: 'Calendar',
      icon: Icons.calendar_month_outlined,
      onOpen: widget.calendarRoute,
      child: FutureBuilder<List<CalendarEvent>>(
        future: _eventsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _LoadingContent();
          }
          if (snapshot.hasError) {
            return _ErrorContent(onRetry: _retry);
          }
          return _DashboardMonthCalendar(events: snapshot.data ?? const []);
        },
      ),
    );
  }
}

class _DashboardMonthCalendar extends StatelessWidget {
  const _DashboardMonthCalendar({required this.events});

  final List<CalendarEvent> events;

  @override
  Widget build(BuildContext context) {
    final month = DateTime.now();
    final firstWeekday = DateTime(month.year, month.month).weekday - 1;
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final rowCount = ((firstWeekday + daysInMonth + 6) ~/ 7);
    final weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            DateFormat('MMMM yyyy').format(month),
            style: GoogleFonts.poppins(
              color: const Color(0xFF29364C),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Row(
          children: [
            for (final weekday in weekdays)
              Expanded(
                child: Center(
                  child: Text(
                    weekday,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF788394),
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: rowCount * 7,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1.5,
          ),
          itemBuilder: (context, index) {
            final day = index - firstWeekday + 1;
            if (day < 1 || day > daysInMonth) {
              return const SizedBox.shrink();
            }
            final date = DateTime(month.year, month.month, day);
            final hasEvent = events.any(
              (event) => DateUtils.isSameDay(event.startDate, date),
            );
            final isToday = DateUtils.isSameDay(date, DateTime.now());
            return Center(
              child: Container(
                width: 23,
                height: 23,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: hasEvent
                      ? const Color(0xFF4F83CC)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                  border: isToday && !hasEvent
                      ? Border.all(color: const Color(0xFF4F83CC))
                      : null,
                ),
                child: Text(
                  '$day',
                  style: GoogleFonts.poppins(
                    color: hasEvent ? Colors.white : const Color(0xFF3F4857),
                    fontSize: 9,
                    fontWeight: isToday || hasEvent
                        ? FontWeight.w700
                        : FontWeight.w400,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _DashboardSectionCard extends StatelessWidget {
  const _DashboardSectionCard({
    required this.title,
    required this.icon,
    required this.child,
    this.onOpen,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE1E6ED)),
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0B18243B),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 9, 8, 9),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
              border: Border(bottom: BorderSide(color: Color(0xFFE9EDF2))),
            ),
            child: Row(
              children: [
                Icon(icon, size: 17, color: const Color(0xFF385780)),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF29364C),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (onOpen != null)
                  IconButton(
                    onPressed: onOpen,
                    tooltip: 'Open $title',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.arrow_forward,
                      size: 16,
                      color: Color(0xFF718096),
                    ),
                  ),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 280),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardFeedRow extends StatelessWidget {
  const _DashboardFeedRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.date,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.trim().isEmpty ? 'Untitled' : title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF29364C),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle.trim().isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF788394),
                      fontSize: 9,
                    ),
                  ),
              ],
            ),
          ),
          if (date != null) ...[
            const SizedBox(width: 6),
            Text(
              DateFormat('d MMM').format(date!),
              style: GoogleFonts.poppins(
                color: const Color(0xFF788394),
                fontSize: 9,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LoadingContent extends StatelessWidget {
  const _LoadingContent();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(14),
      child: Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

class _ErrorContent extends StatelessWidget {
  const _ErrorContent({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Unable to load this section.',
              style: TextStyle(fontSize: 11, color: Color(0xFF8D3A3A)),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _EmptyContent extends StatelessWidget {
  const _EmptyContent({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Text(
        message,
        style: GoogleFonts.poppins(
          color: const Color(0xFF7B8797),
          fontSize: 10,
        ),
      ),
    );
  }
}
