enum NotificationType {
  ticketUpdate,
  ticketAssigned,
  ticketResolved,
  ticketEscalated,
  commentAdded,
  slaWarning,
  general,
}

class NotificationItem {
  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime createdAt;
  final bool read;

  const NotificationItem({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    this.data = const {},
    required this.createdAt,
    this.read = false,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'] as String,
      userId: json['userId'] as String,
      type: NotificationType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => NotificationType.general,
      ),
      title: json['title'] as String,
      body: json['body'] as String,
      data: json['data'] as Map<String, dynamic>? ?? {},
      createdAt: DateTime.parse(json['createdAt'] as String),
      read: json['read'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'type': type.name,
      'title': title,
      'body': body,
      'data': data,
      'createdAt': createdAt.toIso8601String(),
      'read': read,
    };
  }

  NotificationItem copyWith({
    String? id,
    String? userId,
    NotificationType? type,
    String? title,
    String? body,
    Map<String, dynamic>? data,
    DateTime? createdAt,
    bool? read,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      data: data ?? this.data,
      createdAt: createdAt ?? this.createdAt,
      read: read ?? this.read,
    );
  }

  String? get ticketId => data['ticketId'] as String?;
  String? get commentId => data['commentId'] as String?;

  String get typeDisplayName {
    switch (type) {
      case NotificationType.ticketUpdate:
        return 'Ticket Update';
      case NotificationType.ticketAssigned:
        return 'Ticket Assigned';
      case NotificationType.ticketResolved:
        return 'Ticket Resolved';
      case NotificationType.ticketEscalated:
        return 'Ticket Escalated';
      case NotificationType.commentAdded:
        return 'New Comment';
      case NotificationType.slaWarning:
        return 'SLA Warning';
      case NotificationType.general:
        return 'General';
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationItem &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'NotificationItem{id: $id, type: $type, title: $title, read: $read}';
  }
}
