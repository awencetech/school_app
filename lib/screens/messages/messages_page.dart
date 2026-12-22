import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/admin_message.dart';
import '../../services/admin_message_service.dart';
import '../../services/app_state.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_notifications.dart';
import '../../widgets/admin_bottom_nav.dart';
import '../../widgets/dashboard_bottom_nav.dart';
import '../../widgets/quick_access_app_bar.dart';
import '../../widgets/staff_footer.dart';
import '../../widgets/logout_confirmation_dialog.dart';

class MessageModel {
  MessageModel({
    required this.id,
    required this.title,
    required this.teacherName,
    required this.createdDate,
    required this.createdTime,
    required this.message,
    required this.profileImage,
    required this.isViewed,
    required this.category,
    required this.senderName,
    required this.backendId,
    this.likes = const [],
    this.comments = const [],
    this.groupName = 'All Groups',
    this.recipientLabel = '',
  });

  final String id;
  final String title;
  final String teacherName;
  final String createdDate;
  final String createdTime;
  final String message;
  final String? profileImage;
  final bool isViewed;
  final String category;
  final String senderName;
  final String backendId;
  final List<String> likes;
  final List<MessageComment> comments;
  final String groupName;
  final String recipientLabel;

  MessageModel copyWith({List<String>? likes, List<MessageComment>? comments}) {
    return MessageModel(
      id: id,
      title: title,
      teacherName: teacherName,
      createdDate: createdDate,
      createdTime: createdTime,
      message: message,
      profileImage: profileImage,
      isViewed: isViewed,
      category: category,
      senderName: senderName,
      backendId: backendId,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      groupName: groupName,
      recipientLabel: recipientLabel,
    );
  }
}

class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key, this.quickAccessTitle, this.messageService});

  final String? quickAccessTitle;
  final AdminMessageService? messageService;

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  List<MessageModel> _allMessages = [];
  List<MessageModel> _messages = [];
  bool _isLoading = true;
  String? _loadError;
  String _selectedFilter = 'All';
  String _selectedSender = 'All';
  String _searchQuery = '';
  final Map<String, TextEditingController> _commentControllers = {};
  final Set<String> _expandedComments = {};
  final Set<String> _commentsLoading = {};
  final Set<String> _commentsPosting = {};
  final Set<String> _commentsLoaded = {};
  final Set<String> _likesLoading = {};
  final Map<String, String> _likeErrors = {};
  final Map<String, String> _commentErrors = {};
  late final AdminMessageService _adminMessageService =
      widget.messageService ?? AdminMessageService();

  @override
  void initState() {
    super.initState();
    _allMessages = const [];
    _loadAdminMessages();
  }

  Future<void> _loadAdminMessages() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
    }
    try {
      final role =
          context.read<AppState>().currentUserRole?.trim().toLowerCase() ?? '';
      if (role != 'student' &&
          role != 'staff' &&
          role != 'teacher' &&
          role != 'admin' &&
          role != 'administrator') {
        if (mounted) setState(() => _isLoading = false);
        return;
      }
      final isStudentQuickAccess = widget.quickAccessTitle == 'Messages';
      final adminMessages = isStudentQuickAccess
          ? await _adminMessageService.getStudentMessages()
          : await _adminMessageService.getMessagesForRole(role);
      if (!mounted) return;
      final liveMessages = adminMessages
          .map(isStudentQuickAccess ? _toStudentMessageModel : _toMessageModel)
          .toList();
      setState(() {
        _allMessages = liveMessages;
        _messages = List.from(liveMessages);
        _isLoading = false;
        _expandedComments.clear();
        _commentsLoaded.clear();
        _likeErrors.clear();
        _commentErrors.clear();
        for (final message in liveMessages) {
          _commentControllers.putIfAbsent(
            message.id,
            TextEditingController.new,
          );
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadError = 'Unable to load messages. Please try again.';
          _allMessages = [];
          _messages = [];
        });
      }
    }
  }

  MessageModel _toMessageModel(AdminMessage message) {
    final date = message.createdAt;
    return MessageModel(
      id: 'admin-${message.id}',
      title: message.subject,
      teacherName:
          'From: ${message.senderName}${message.senderRole.isEmpty ? '' : ' (${_displayRole(message.senderRole)})'}',
      createdDate: date == null
          ? ''
          : '${date.day.toString().padLeft(2, '0')} ${_month(date.month)} ${date.year}',
      createdTime: '',
      message: message.message,
      profileImage: null,
      isViewed: message.read,
      category: message.messageType,
      senderName: message.senderName,
      backendId: message.id,
      likes: message.likes,
      comments: message.comments,
      groupName: message.groupName,
      recipientLabel: message.recipientTypes
          .map((type) => type == 'students' ? 'Students' : 'Staff / Teachers')
          .join(', '),
    );
  }

  MessageModel _toStudentMessageModel(AdminMessage message) {
    final date = message.createdAt;
    return MessageModel(
      id: 'student-${message.id}',
      title: message.subject,
      teacherName:
          'From: ${message.senderName}${message.senderRole.isEmpty ? '' : ' (${_displayRole(message.senderRole)})'}',
      createdDate: date == null
          ? ''
          : '${date.day.toString().padLeft(2, '0')} ${_month(date.month)} ${date.year}',
      createdTime: date == null
          ? ''
          : '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
      message: message.message,
      profileImage: null,
      isViewed: message.read,
      category: message.messageType,
      senderName: message.senderName,
      backendId: message.id,
      likes: message.likes,
      comments: message.comments,
      groupName: message.groupName,
      recipientLabel: message.groupName,
    );
  }

  String _month(int month) => const [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ][month - 1];

  String _displayRole(String role) {
    final normalized = role.trim().toLowerCase();
    if (normalized == 'student' || normalized == 'students') return 'Student';
    if (normalized == 'staff' || normalized == 'teacher') return 'Staff';
    if (normalized == 'admin' || normalized == 'administrator') return 'Admin';
    return role;
  }

  @override
  void dispose() {
    for (final controller in _commentControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _applyFilters() {
    final query = _searchQuery.toLowerCase();
    setState(() {
      _messages = _allMessages.where((message) {
        final matchesFilter =
            _selectedFilter == 'All' ||
            message.category.toLowerCase() == _selectedFilter.toLowerCase();
        final matchesSender =
            _selectedSender == 'All' ||
            message.senderName.toLowerCase() == _selectedSender.toLowerCase();
        final matchesSearch =
            query.isEmpty ||
            message.title.toLowerCase().contains(query) ||
            message.senderName.toLowerCase().contains(query) ||
            message.message.toLowerCase().contains(query) ||
            message.category.toLowerCase().contains(query) ||
            message.recipientLabel.toLowerCase().contains(query) ||
            message.groupName.toLowerCase().contains(query);
        return matchesFilter && matchesSender && matchesSearch;
      }).toList();
    });
  }

  Future<void> _refreshMessages() async {
    await _loadAdminMessages();
  }

  Widget _statusList(Widget child) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Center(child: child),
      ),
    ],
  );

  Future<void> _openSearch() async {
    final result = await showSearch<String>(
      context: context,
      delegate: _MessagesSearchDelegate(_allMessages),
    );
    if (!mounted || result == null || result.isEmpty) return;
    setState(() {
      _searchQuery = result;
      _applyFilters();
    });
  }

  Future<void> _openFilter() async {
    final categories =
        _allMessages
            .map((message) => message.category.trim())
            .where((category) => category.isNotEmpty)
            .toSet()
            .toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    final senders =
        _allMessages
            .map((message) => message.senderName.trim())
            .where((sender) => sender.isNotEmpty)
            .toSet()
            .toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    var selectedCategory = _selectedFilter;
    var selectedSender = _selectedSender;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            int countFor(String category, String sender) {
              return _allMessages.where((message) {
                final categoryMatches =
                    category == 'All' ||
                    message.category.toLowerCase() == category.toLowerCase();
                final senderMatches =
                    sender == 'All' ||
                    message.senderName.toLowerCase() == sender.toLowerCase();
                return categoryMatches && senderMatches;
              }).length;
            }

            final resultCount = countFor(selectedCategory, selectedSender);
            return SafeArea(
              top: false,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 760),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  MediaQuery.viewInsetsOf(context).bottom + 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD8DAE2),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Filter messages',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setSheetState(() {
                              selectedCategory = 'All';
                              selectedSender = 'All';
                            });
                          },
                          child: const Text('Clear all'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Category',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ['All', ...categories].map((category) {
                        final isSelected = selectedCategory == category;
                        return ChoiceChip(
                          label: Text(
                            category == 'All' ? 'All categories' : category,
                          ),
                          selected: isSelected,
                          onSelected: (_) {
                            setSheetState(() => selectedCategory = category);
                          },
                          selectedColor: AppColors.topBar.withValues(
                            alpha: 0.14,
                          ),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? AppColors.topBar
                                : AppColors.secondaryText,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    DropdownButtonFormField<String>(
                      initialValue: selectedSender,
                      decoration: const InputDecoration(
                        labelText: 'Sender',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                      items: ['All', ...senders]
                          .map(
                            (sender) => DropdownMenuItem(
                              value: sender,
                              child: Text(
                                sender == 'All' ? 'All senders' : sender,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => selectedSender = value);
                        }
                      },
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          setState(() {
                            _selectedFilter = selectedCategory;
                            _selectedSender = selectedSender;
                          });
                          _applyFilters();
                          Navigator.of(sheetContext).pop();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.topBar,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          'Show $resultCount ${resultCount == 1 ? 'message' : 'messages'}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openNotifications() async {
    final role =
        context.read<AppState>().currentUserRole?.trim().toLowerCase() ?? '';
    final isStudentQuickAccess = widget.quickAccessTitle == 'Messages';
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _NotificationsPage(
          loadNotifications: () => isStudentQuickAccess
              ? _adminMessageService.getStudentMessages()
              : _adminMessageService.getMessagesForRole(role),
          markRead: _adminMessageService.markMessageRead,
          bottomNavigationBar: _buildBottomNavigationBar(context),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    final routeName = ModalRoute.of(context)?.settings.name;
    if (routeName == AppRoutes.studentDashboardMessages) {
      return ReusableBottomNavigationBar(
        currentIndex: 0,
        onItemSelected: (index) {
          if (index == 0) {
            Navigator.of(context).pushNamedAndRemoveUntil(
              AppRoutes.studentDashboard,
              (route) => false,
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'User'),
          BottomNavigationBarItem(icon: Icon(Icons.info), label: 'Help'),
          BottomNavigationBarItem(icon: Icon(Icons.help), label: 'Support'),
          BottomNavigationBarItem(icon: Icon(Icons.logout), label: 'Logout'),
        ],
      );
    }
    if (routeName == AppRoutes.staffDashboardMessages) {
      return StaffFooter(
        currentIndex: 0,
        onItemSelected: (index) async {
          if (index == 0) {
            Navigator.of(context).pushNamedAndRemoveUntil(
              AppRoutes.staffDashboard,
              (route) => false,
            );
          } else if (index == 4) {
            await confirmAndLogout(context);
          }
        },
      );
    }
    return AdminBottomNavigationBar(
      currentIndex: 0,
      onItemSelected: (index) {
        if (index == 0) {
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil(AppRoutes.adminDashboard, (route) => false);
        }
      },
    );
  }

  MessageModel? _messageByLocalId(String id) {
    for (final message in _allMessages) {
      if (message.id == id) return message;
    }
    return null;
  }

  void _replaceMessage(String id, MessageModel updated) {
    _allMessages = _allMessages
        .map((message) => message.id == id ? updated : message)
        .toList();
    _messages = _messages
        .map((message) => message.id == id ? updated : message)
        .toList();
  }

  Future<void> _toggleLike(MessageModel message) async {
    if (_likesLoading.contains(message.id)) return;
    setState(() {
      _likesLoading.add(message.id);
      _likeErrors.remove(message.id);
    });
    try {
      final response = await _adminMessageService.toggleMessageLike(
        message.backendId,
      );
      final rawLikes = response['likes'];
      final likes = rawLikes is List
          ? rawLikes.map((value) => value.toString()).toSet().toList()
          : message.likes;
      if (!mounted) return;
      setState(() {
        _replaceMessage(message.id, message.copyWith(likes: likes));
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _likeErrors[message.id] = 'Unable to update like. Try again.';
      });
    } finally {
      if (mounted) setState(() => _likesLoading.remove(message.id));
    }
  }

  Future<void> _toggleComments(MessageModel message) async {
    if (_expandedComments.remove(message.id)) {
      setState(() {});
      return;
    }
    setState(() {
      _expandedComments.add(message.id);
    });
    if (_commentsLoaded.contains(message.id)) return;
    await _loadComments(message);
  }

  Future<void> _loadComments(MessageModel message) async {
    if (_commentsLoading.contains(message.id)) return;
    setState(() {
      _commentsLoading.add(message.id);
      _commentErrors.remove(message.id);
    });
    try {
      final comments = await _adminMessageService.getMessageComments(
        message.backendId,
      );
      if (!mounted) return;
      setState(() {
        final current = _messageByLocalId(message.id);
        if (current != null) {
          _replaceMessage(message.id, current.copyWith(comments: comments));
        }
        _commentsLoaded.add(message.id);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _commentErrors[message.id] = 'Unable to load comments. Please retry.';
      });
    } finally {
      if (mounted) setState(() => _commentsLoading.remove(message.id));
    }
  }

  Future<void> _postComment(String id) async {
    final message = _messageByLocalId(id);
    final controller = _commentControllers[id];
    final comment = (controller?.text ?? '').trim();
    if (comment.isEmpty) {
      setState(() => _commentErrors[id] = 'Please write a comment first.');
      return;
    }
    if (message == null || _commentsPosting.contains(id)) return;
    setState(() {
      _commentsPosting.add(id);
      _commentErrors.remove(id);
    });
    try {
      final saved = await _adminMessageService.postMessageComment(
        message.backendId,
        text: comment,
      );
      if (!mounted) return;
      setState(() {
        final current = _messageByLocalId(id);
        if (current != null) {
          _replaceMessage(
            id,
            current.copyWith(comments: [...current.comments, saved]),
          );
        }
        _commentsLoaded.add(id);
        controller?.clear();
      });
      AppNotifications.showSaved(context, message: 'Comment posted.');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _commentErrors[id] = 'Unable to post comment. Please try again.';
      });
    } finally {
      if (mounted) setState(() => _commentsPosting.remove(id));
    }
  }

  Widget _commentSection({
    required MessageModel message,
    required TextEditingController controller,
    required Color primaryColor,
    required Color greyText,
  }) {
    final isLoading = _commentsLoading.contains(message.id);
    final isPosting = _commentsPosting.contains(message.id);
    final error = _commentErrors[message.id];

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isLoading) const LinearProgressIndicator(),
          if (error != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    error,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
                if (!_commentsLoaded.contains(message.id))
                  TextButton(
                    onPressed: isLoading ? null : () => _loadComments(message),
                    child: const Text('Retry'),
                  ),
              ],
            ),
          ] else if (!isLoading && message.comments.isEmpty) ...[
            Text(
              'No comments yet.',
              style: GoogleFonts.poppins(fontSize: 12, color: greyText),
            ),
          ],
          for (final comment in message.comments)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (comment.name.isNotEmpty)
                    Text(
                      comment.name,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                  Text(
                    comment.text,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: const Color(0xFF444444),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 3,
                  enabled: !isPosting,
                  decoration: InputDecoration(
                    hintText: 'Write Comment...',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 12,
                      color: greyText,
                    ),
                    isDense: true,
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: isPosting ? null : () => _postComment(message.id),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF20709C),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(72, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: isPosting
                    ? const SizedBox.square(
                        dimension: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text('Post', style: GoogleFonts.poppins(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _notificationAction() {
    final unreadCount = _allMessages
        .where((message) => !message.isViewed)
        .length;
    return IconButton(
      tooltip: 'Notifications',
      onPressed: _openNotifications,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.notifications_none, color: Color(0xFF20709C)),
          if (unreadCount > 0)
            Positioned(
              right: -5,
              top: -5,
              child: Container(
                constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5B400),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: AppColors.topBar, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Text(
                  unreadCount > 99 ? '99+' : '$unreadCount',
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMessageCard({
    required MessageModel message,
    required TextEditingController controller,
    required String currentUserId,
    required int index,
  }) {
    final isLiked = message.likes.contains(currentUserId);
    final isCommentsExpanded = _expandedComments.contains(message.id);
    final dateLabel = [
      message.createdDate,
      message.createdTime,
    ].where((value) => value.isNotEmpty).join(' • ');

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: AnimatedOpacity(
          duration: Duration(milliseconds: 220 + (index * 45)),
          opacity: 1,
          child: Card(
            margin: const EdgeInsets.fromLTRB(4, 3, 4, 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: const BorderSide(color: Color(0xFFE1E8EF)),
            ),
            elevation: 0,
            shadowColor: Colors.black.withValues(alpha: 0.06),
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: const Color(0xFFEDEFF6),
                        child:
                            message.profileImage == null ||
                                message.profileImage!.isEmpty
                            ? const Icon(
                                Icons.person_outline,
                                color: AppColors.primary,
                              )
                            : ClipOval(
                                child: CachedNetworkImage(
                                  imageUrl: message.profileImage!,
                                  fit: BoxFit.cover,
                                  width: 40,
                                  height: 40,
                                  placeholder: (_, _) => const ColoredBox(
                                    color: Color(0xFFEDEFF6),
                                  ),
                                  errorWidget: (_, _, _) => const Icon(
                                    Icons.person_outline,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF5F8),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                message.category,
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.topBar,
                                ),
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              message.title,
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1C2D43),
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              message.teacherName,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.secondaryText,
                              ),
                            ),
                            if (dateLabel.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.schedule_outlined,
                                    size: 14,
                                    color: AppColors.hintText,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      dateLabel,
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: AppColors.hintText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message.message,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      height: 1.45,
                      color: const Color(0xFF414141),
                    ),
                  ),
                  if (message.recipientLabel.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _MetadataChip(
                          icon: Icons.people_outline,
                          label: message.recipientLabel,
                        ),
                        _MetadataChip(
                          icon: Icons.groups_outlined,
                          label: message.groupName,
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  const Divider(height: 1, color: Color(0xFFE7E9EF)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: _likesLoading.contains(message.id)
                            ? null
                            : () => _toggleLike(message),
                        icon: Icon(
                          isLiked
                              ? Icons.thumb_up_alt
                              : Icons.thumb_up_alt_outlined,
                          size: 18,
                        ),
                        label: Text(isLiked ? 'Liked' : 'Like'),
                        style: TextButton.styleFrom(
                          foregroundColor: isLiked
                              ? const Color(0xFF20709C)
                              : const Color(0xFF687386),
                          visualDensity: VisualDensity.compact,
                          minimumSize: const Size(72, 36),
                        ),
                      ),
                      const SizedBox(width: 6),
                      TextButton.icon(
                        onPressed: () => _toggleComments(message),
                        icon: Icon(
                          isCommentsExpanded
                              ? Icons.comment
                              : Icons.comment_outlined,
                          size: 18,
                        ),
                        label: Text(
                          isCommentsExpanded ? 'Hide comments' : 'Comment',
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: isCommentsExpanded
                              ? const Color(0xFF20709C)
                              : const Color(0xFF687386),
                          visualDensity: VisualDensity.compact,
                          minimumSize: const Size(118, 36),
                        ),
                      ),
                    ],
                  ),
                  if (_likeErrors[message.id] != null)
                    Text(
                      _likeErrors[message.id]!,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 12,
                      ),
                    ),
                  if (isCommentsExpanded)
                    _commentSection(
                      message: message,
                      controller: controller,
                      primaryColor: AppColors.topBar,
                      greyText: AppColors.hintText,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = AppColors.topBar;
    final greyText = const Color(0xFF757575);
    final currentUserId = context.watch<AppState>().currentUserId?.trim() ?? '';

    return Theme(
      data: Theme.of(context),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F8FA),
        appBar: widget.quickAccessTitle != null
            ? QuickAccessAppBar(
                title: widget.quickAccessTitle!,
                actions: [
                  IconButton(
                    tooltip: 'Search messages',
                    onPressed: _openSearch,
                    icon: const Icon(Icons.search, color: Colors.white),
                  ),
                  IconButton(
                    tooltip: 'Filter messages',
                    onPressed: _openFilter,
                    icon: const Icon(Icons.filter_list, color: Colors.white),
                  ),
                  _notificationAction(),
                ],
              )
            : AppBar(
                backgroundColor: const Color(0xFFF7FAFC),
                foregroundColor: const Color(0xFF1C2D43),
                elevation: 0,
                toolbarHeight: 56,
                centerTitle: true,
                bottom: const PreferredSize(
                  preferredSize: Size.fromHeight(1),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFE3EAF0),
                  ),
                ),
                leading: IconButton(
                  onPressed: () => navigateBack(context),
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Color(0xFF1C2D43),
                  ),
                ),
                title: Text(
                  'Messages',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1C2D43),
                  ),
                ),
                actions: [
                  IconButton(
                    tooltip: 'Search messages',
                    onPressed: _openSearch,
                    icon: const Icon(Icons.search, color: Colors.white),
                  ),
                  IconButton(
                    tooltip: 'Filter messages',
                    onPressed: _openFilter,
                    icon: const Icon(Icons.filter_list, color: Colors.white),
                  ),
                  _notificationAction(),
                ],
              ),
        body: RefreshIndicator(
          onRefresh: _refreshMessages,
          color: primaryColor,
          child: _isLoading
              ? _statusList(const CircularProgressIndicator())
              : _loadError != null
              ? _statusList(
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_loadError!, style: TextStyle(color: greyText)),
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: _loadAdminMessages,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _messages.isEmpty
              ? _statusList(
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.mail_outline, size: 56, color: greyText),
                      const SizedBox(height: 12),
                      Text(
                        _allMessages.isEmpty
                            ? 'No messages available'
                            : 'No messages match your search or filters',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: greyText,
                        ),
                      ),
                      if (_allMessages.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _searchQuery = '';
                              _selectedFilter = 'All';
                              _selectedSender = 'All';
                              _applyFilters();
                            });
                          },
                          child: const Text('Clear search and filters'),
                        ),
                      ],
                    ],
                  ),
                )
              : Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          bottom: BorderSide(color: Color(0xFFE3EAF0)),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${_messages.length} ${_messages.length == 1 ? 'notification' : 'notifications'}',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1C2D43),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Filter messages',
                            onPressed: _openFilter,
                            style: IconButton.styleFrom(
                              backgroundColor: const Color(0xFFEAF5F8),
                              foregroundColor: const Color(0xFF20709C),
                              minimumSize: const Size(38, 38),
                            ),
                            icon: const Icon(Icons.filter_list, size: 19),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final message = _messages[index];
                          final controller = _commentControllers[message.id]!;
                          return _buildMessageCard(
                            message: message,
                            controller: controller,
                            currentUserId: currentUserId,
                            index: index,
                          );
                        },
                      ),
                    ),
                  ],
                ),
        ),
        bottomNavigationBar: _buildBottomNavigationBar(context),
      ),
    );
  }
}

class _MetadataChip extends StatelessWidget {
  const _MetadataChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6F9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.hintText),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _MessagesSearchDelegate extends SearchDelegate<String> {
  _MessagesSearchDelegate(this.messages);

  final List<MessageModel> messages;

  @override
  ThemeData appBarTheme(BuildContext context) {
    final theme = Theme.of(context);
    return theme.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.topBar,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: TextStyle(color: Colors.white70),
      ),
      textTheme: theme.textTheme.copyWith(
        titleLarge: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  @override
  String get searchFieldLabel => 'Search title, content, sender or category';

  @override
  List<Widget>? buildActions(BuildContext context) {
    if (query.isEmpty) return null;
    return [
      IconButton(
        tooltip: 'Clear search',
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      tooltip: 'Back to messages',
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, ''),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildMatches();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildMatches();
  }

  Widget _buildMatches() {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return _SearchState(
        icon: Icons.search,
        title: 'Search messages',
        message: 'Enter a title, message, sender or category.',
      );
    }
    final matches = messages.where((message) {
      return message.title.toLowerCase().contains(normalizedQuery) ||
          message.senderName.toLowerCase().contains(normalizedQuery) ||
          message.teacherName.toLowerCase().contains(normalizedQuery) ||
          message.message.toLowerCase().contains(normalizedQuery) ||
          message.category.toLowerCase().contains(normalizedQuery);
    }).toList();

    if (matches.isEmpty) {
      return _SearchState(
        icon: Icons.search_off_outlined,
        title: 'No messages found',
        message: 'Try a different title, sender, category or phrase.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: matches.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final message = matches[index];
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => close(context, query),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.category,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.topBar,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message.title,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    message.teacherName,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    message.message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SearchState extends StatelessWidget {
  const _SearchState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: AppColors.hintText),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.hintText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationsPage extends StatefulWidget {
  const _NotificationsPage({
    required this.loadNotifications,
    required this.markRead,
    required this.bottomNavigationBar,
  });

  final Future<List<AdminMessage>> Function() loadNotifications;
  final Future<void> Function(String id) markRead;
  final Widget bottomNavigationBar;

  @override
  State<_NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<_NotificationsPage> {
  List<AdminMessage> _notifications = const [];
  bool _isLoading = true;
  String? _loadError;
  final Set<String> _markingRead = {};
  final Map<String, String> _readErrors = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final notifications = await widget.loadNotifications();
      if (!mounted) return;
      setState(() {
        _notifications = notifications;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _notifications = const [];
        _isLoading = false;
        _loadError = 'Unable to load notifications. Please try again.';
      });
    }
  }

  Future<void> _markRead(AdminMessage notification) async {
    if (_markingRead.contains(notification.id)) return;
    setState(() {
      _markingRead.add(notification.id);
      _readErrors.remove(notification.id);
    });
    try {
      await widget.markRead(notification.id);
      if (!mounted) return;
      setState(() {
        _notifications = _notifications
            .map(
              (item) =>
                  item.id == notification.id ? item.copyWith(read: true) : item,
            )
            .toList();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _readErrors[notification.id] =
            'Unable to mark this notification as read.';
      });
    } finally {
      if (mounted) {
        setState(() => _markingRead.remove(notification.id));
      }
    }
  }

  String _dateLabel(AdminMessage notification) {
    final date = notification.createdAt;
    if (date == null) return '';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year} • ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((item) => !item.read).length;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: AppColors.topBar,
        foregroundColor: Colors.white,
        title: Text(
          'Notifications',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      bottomNavigationBar: widget.bottomNavigationBar,
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.topBar,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _loadError != null
            ? _NotificationStatus(
                icon: Icons.cloud_off_outlined,
                title: 'Notifications unavailable',
                message: _loadError!,
                action: FilledButton(
                  onPressed: _load,
                  child: const Text('Retry'),
                ),
              )
            : _notifications.isEmpty
            ? const _NotificationStatus(
                icon: Icons.notifications_off_outlined,
                title: 'No notifications',
                message: 'New messages will appear here.',
              )
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  12,
                  14,
                  12,
                  MediaQuery.viewPaddingOf(context).bottom + 24,
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                    child: Text(
                      unreadCount == 0
                          ? 'You are all caught up'
                          : '$unreadCount unread ${unreadCount == 1 ? 'notification' : 'notifications'}',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ),
                  for (final notification in _notifications)
                    Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: notification.read
                              ? const Color(0xFFE7E9EF)
                              : AppColors.topBar.withValues(alpha: 0.22),
                        ),
                      ),
                      elevation: notification.read ? 0 : 1,
                      shadowColor: Colors.black.withValues(alpha: 0.06),
                      color: notification.read
                          ? Colors.white
                          : const Color(0xFFF8F9FF),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: AppColors.topBar.withValues(
                                      alpha: 0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.mail_outline,
                                    color: AppColors.topBar,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        notification.subject,
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'From ${notification.senderName}',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: AppColors.secondaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: notification.read
                                        ? const Color(0xFFF0F1F4)
                                        : const Color(0xFFFFF3CC),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    notification.read ? 'Read' : 'Unread',
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: notification.read
                                          ? AppColors.hintText
                                          : const Color(0xFF755B00),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              notification.message,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                height: 1.45,
                                color: AppColors.secondaryText,
                              ),
                            ),
                            if (_dateLabel(notification).isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                _dateLabel(notification),
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: AppColors.hintText,
                                ),
                              ),
                            ],
                            if (!notification.read) ...[
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed:
                                      _markingRead.contains(notification.id)
                                      ? null
                                      : () => _markRead(notification),
                                  icon: _markingRead.contains(notification.id)
                                      ? const SizedBox.square(
                                          dimension: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.done_all, size: 17),
                                  label: const Text('Mark as read'),
                                ),
                              ),
                            ],
                            if (_readErrors[notification.id] != null)
                              Text(
                                _readErrors[notification.id]!,
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 12,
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

class _NotificationStatus extends StatelessWidget {
  const _NotificationStatus({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.68,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 54, color: AppColors.hintText),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.hintText,
                    ),
                  ),
                  if (action != null) ...[const SizedBox(height: 14), action!],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
