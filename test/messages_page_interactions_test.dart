import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_app/generated/l10n/app_localizations.dart';
import 'package:school_app/models/admin_message.dart';
import 'package:school_app/screens/messages/messages_page.dart';
import 'package:school_app/services/admin_message_service.dart';
import 'package:school_app/services/app_state.dart';

class _MemoryMessageService extends AdminMessageService {
  _MemoryMessageService() : super(baseUrl: 'https://school-app.example');

  final List<String> likes = [];
  final List<MessageComment> comments = [
    MessageComment(
      id: 'existing-comment',
      name: 'Earlier reader',
      text: 'Saved before opening the page',
    ),
  ];
  int likeCalls = 0;
  int inboxReads = 0;
  int commentReads = 0;
  int commentPosts = 0;
  int notificationReads = 0;
  bool failPosting = false;
  bool includeSecondMessage = false;
  int extraNotificationCount = 0;

  AdminMessage _message({
    String id = 'message-1',
    String subject = 'Message title',
    String message = 'Message body',
    String messageType = 'General',
    String senderName = 'Office',
  }) => AdminMessage(
    id: id,
    subject: subject,
    message: message,
    messageType: messageType,
    senderName: senderName,
    createdAt: DateTime(2026, 12, 1),
    likes: List<String>.from(likes),
  );

  @override
  Future<List<AdminMessage>> getStudentMessages() async {
    inboxReads++;
    return [
      _message(),
      if (includeSecondMessage)
        _message(
          id: 'message-2',
          subject: 'Notice for families',
          message: 'Please review the updated schedule.',
          messageType: 'Notice',
          senderName: 'Principal',
        ),
      for (var index = 0; index < extraNotificationCount; index++)
        _message(
          id: 'notification-$index',
          subject: 'Notification $index',
          message: 'Notification content $index',
        ),
    ];
  }

  @override
  Future<Map<String, dynamic>> toggleMessageLike(String id) async {
    expect(id, 'message-1');
    likeCalls++;
    final liked = !likes.contains('student-1');
    if (liked) {
      likes.add('student-1');
    } else {
      likes.remove('student-1');
    }
    return {
      'liked': liked,
      'likeCount': likes.length,
      'likes': [...likes],
    };
  }

  @override
  Future<List<MessageComment>> getMessageComments(String id) async {
    expect(id, 'message-1');
    commentReads++;
    return List<MessageComment>.from(comments);
  }

  @override
  Future<MessageComment> postMessageComment(
    String id, {
    required String text,
  }) async {
    expect(id, 'message-1');
    commentPosts++;
    if (failPosting) throw Exception('request failed');
    final comment = MessageComment(
      id: 'new-comment-$commentPosts',
      name: 'student-1@example.test',
      text: text,
      createdAt: DateTime.now(),
    );
    comments.add(comment);
    return comment;
  }

  @override
  Future<void> markMessageRead(String id) async {
    expect(id, 'message-1');
    notificationReads++;
  }
}

Future<AppState> _createAppState() async {
  SharedPreferences.setMockInitialValues({});
  final appState = AppState();
  await appState.initialization;
  await appState.setAuthenticatedUser(
    userId: 'student-1',
    email: 'student-1@example.test',
    role: 'student',
    token: 'test-token',
  );
  return appState;
}

Widget _app(AppState appState, _MemoryMessageService service) {
  return ChangeNotifierProvider<AppState>.value(
    value: appState,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MessagesPage(quickAccessTitle: 'Messages', messageService: service),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('Like toggles to Unlike and New/Remind actions are absent', (
    tester,
  ) async {
    final appState = await _createAppState();
    addTearDown(appState.dispose);
    final service = _MemoryMessageService();

    await tester.pumpWidget(_app(appState, service));
    await tester.pumpAndSettle();

    expect(appState.currentUserRole, 'student');
    expect(service.inboxReads, 1);
    expect(
      find.text('Unable to load messages. Please try again.'),
      findsNothing,
    );
    expect(find.text('No messages available'), findsNothing);
    expect(find.text('New'), findsNothing);
    expect(find.text('Remind'), findsNothing);
    await tester.tap(find.text('Like'));
    await tester.pumpAndSettle();
    expect(find.text('Liked'), findsOneWidget);

    await tester.tap(find.text('Liked'));
    await tester.pumpAndSettle();
    expect(find.text('Like'), findsOneWidget);
    expect(service.likeCalls, 2);
    expect(service.likes, isEmpty);
  });

  testWidgets('Comment expands, loads saved comments, and posts persistently', (
    tester,
  ) async {
    final appState = await _createAppState();
    addTearDown(appState.dispose);
    final service = _MemoryMessageService();

    await tester.pumpWidget(_app(appState, service));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.text('Comment'));
    await tester.pumpAndSettle();
    expect(find.text('Earlier reader'), findsOneWidget);
    expect(find.text('Saved before opening the page'), findsOneWidget);
    expect(service.commentReads, 1);

    await tester.enterText(find.byType(TextField), 'A new saved comment');
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();
    expect(find.text('A new saved comment'), findsOneWidget);
    expect(service.commentPosts, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(_app(appState, service));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comment'));
    await tester.pumpAndSettle();
    expect(find.text('A new saved comment'), findsOneWidget);
  });

  testWidgets('empty comments are rejected and failed posts show no success', (
    tester,
  ) async {
    final appState = await _createAppState();
    addTearDown(appState.dispose);
    final service = _MemoryMessageService()..failPosting = true;

    await tester.pumpWidget(_app(appState, service));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();
    expect(find.text('Please write a comment first.'), findsOneWidget);
    expect(service.commentPosts, 0);

    await tester.enterText(find.byType(TextField), 'Will fail');
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();
    expect(
      find.text('Unable to post comment. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Comment posted.'), findsNothing);
  });

  testWidgets('search updates from loaded title and content', (tester) async {
    final appState = await _createAppState();
    addTearDown(appState.dispose);
    final service = _MemoryMessageService()..includeSecondMessage = true;

    await tester.pumpWidget(_app(appState, service));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Search messages'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Notice for families');
    await tester.pumpAndSettle();
    expect(find.text('Notice for families'), findsNWidgets(2));
    await tester.tap(find.text('Notice for families').first);
    await tester.pumpAndSettle();
    expect(find.text('Please review the updated schedule.'), findsOneWidget);

    await tester.tap(find.byTooltip('Search messages'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'updated schedule');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notice for families').first);
    await tester.pumpAndSettle();
    expect(find.text('Please review the updated schedule.'), findsOneWidget);
  });

  testWidgets('filter uses actual categories and senders', (tester) async {
    final appState = await _createAppState();
    addTearDown(appState.dispose);
    final service = _MemoryMessageService()..includeSecondMessage = true;

    await tester.pumpWidget(_app(appState, service));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Filter messages'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Notice'));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Principal').last);
    await tester.pumpAndSettle();
    expect(find.text('Show 1 message'), findsOneWidget);
    await tester.tap(find.text('Show 1 message'));
    await tester.pumpAndSettle();

    expect(find.text('Notice for families'), findsOneWidget);
    expect(find.text('Message title'), findsNothing);
  });

  testWidgets('notifications load from inbox and mark read through service', (
    tester,
  ) async {
    final appState = await _createAppState();
    addTearDown(appState.dispose);
    final service = _MemoryMessageService();

    await tester.pumpWidget(_app(appState, service));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Message title'), findsOneWidget);
    expect(find.text('Unread'), findsOneWidget);
    await tester.tap(find.text('Mark as read'));
    await tester.pumpAndSettle();

    expect(service.notificationReads, 1);
    expect(find.text('Read'), findsOneWidget);
    expect(find.text('Mark as read'), findsNothing);
  });

  for (final width in [360.0, 390.0]) {
    testWidgets('notifications footer and scrolling fit $width px width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 600);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final appState = await _createAppState();
      addTearDown(appState.dispose);
      final service = _MemoryMessageService()..extraNotificationCount = 8;

      await tester.pumpWidget(_app(appState, service));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Notifications'));
      await tester.pumpAndSettle();

      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -1200));
      await tester.pumpAndSettle();
      expect(find.text('Notification 7'), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
