class MessageComment {
  const MessageComment({
    required this.id,
    required this.name,
    required this.text,
    this.createdAt,
  });

  final String id;
  final String name;
  final String text;
  final DateTime? createdAt;

  factory MessageComment.fromJson(Map<String, dynamic> json) {
    return MessageComment(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? json['userName'] ?? json['studentName'] ?? '')
          .toString(),
      text: (json['text'] ?? json['comment'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
    );
  }
}

class AdminMessage {
  const AdminMessage({
    required this.id,
    required this.subject,
    required this.message,
    required this.messageType,
    required this.senderName,
    this.senderRole = '',
    required this.createdAt,
    this.read = false,
    this.groupName = 'All Groups',
    this.recipientTypes = const [],
    this.targetType = 'all',
    this.targetClassId,
    this.likes = const [],
    this.comments = const [],
  });

  final String id;
  final String subject;
  final String message;
  final String messageType;
  final String senderName;
  final String senderRole;
  final DateTime? createdAt;
  final bool read;
  final String groupName;
  final List<String> recipientTypes;
  final String targetType;
  final String? targetClassId;
  final List<String> likes;
  final List<MessageComment> comments;

  AdminMessage copyWith({bool? read}) {
    return AdminMessage(
      id: id,
      subject: subject,
      message: message,
      messageType: messageType,
      senderName: senderName,
      senderRole: senderRole,
      createdAt: createdAt,
      read: read ?? this.read,
      groupName: groupName,
      recipientTypes: recipientTypes,
      targetType: targetType,
      targetClassId: targetClassId,
      likes: likes,
      comments: comments,
    );
  }

  factory AdminMessage.fromJson(Map<String, dynamic> json) {
    return AdminMessage(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      subject: (json['subject'] ?? json['title'] ?? '').toString(),
      message: (json['message'] ?? json['content'] ?? '').toString(),
      messageType: (json['messageType'] ?? json['category'] ?? 'General')
          .toString(),
      senderName: (json['senderName'] ?? 'Admin').toString(),
      senderRole: (json['senderRole'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
      read: json['read'] == true || json['isViewed'] == true,
      groupName: (json['groupName'] ?? 'All Groups').toString(),
      recipientTypes: (json['recipientTypes'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      targetType: (json['targetType'] ?? 'all').toString(),
      targetClassId: json['targetClassId']?.toString(),
      likes: ((json['likes'] ?? json['likedBy']) as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      comments: (json['comments'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map(
            (item) => MessageComment.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
    );
  }
}
