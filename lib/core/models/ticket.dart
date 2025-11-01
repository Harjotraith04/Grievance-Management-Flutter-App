enum TicketStatus {
  open,
  inProgress,
  resolved,
  closed,
  escalated,
}

enum TicketPriority {
  low,
  medium,
  high,
  urgent,
}

enum TicketCategory {
  academic,
  hostel,
  library,
  transport,
  cafeteria,
  infrastructure,
  harassment,
  other,
}

class Ticket {
  final String id;
  final String title;
  final String description;
  final TicketCategory category;
  final TicketPriority priority;
  final TicketStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String reporterId;
  final String? assigneeId;
  final bool isAnonymous;
  final DateTime? slaDueAt;
  final String? location;
  final List<String> attachmentIds;

  const Ticket({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.reporterId,
    this.assigneeId,
    required this.isAnonymous,
    this.slaDueAt,
    this.location,
    this.attachmentIds = const [],
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: TicketCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => TicketCategory.other,
      ),
      priority: TicketPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => TicketPriority.medium,
      ),
      status: TicketStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TicketStatus.open,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      reporterId: json['reporterId'] as String,
      assigneeId: json['assigneeId'] as String?,
      isAnonymous: json['isAnonymous'] as bool? ?? false,
      slaDueAt: json['slaDueAt'] != null 
          ? DateTime.parse(json['slaDueAt'] as String) 
          : null,
      location: json['location'] as String?,
      attachmentIds: (json['attachmentIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category.name,
      'priority': priority.name,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'reporterId': reporterId,
      'assigneeId': assigneeId,
      'isAnonymous': isAnonymous,
      'slaDueAt': slaDueAt?.toIso8601String(),
      'location': location,
      'attachmentIds': attachmentIds,
    };
  }

  Ticket copyWith({
    String? id,
    String? title,
    String? description,
    TicketCategory? category,
    TicketPriority? priority,
    TicketStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? reporterId,
    String? assigneeId,
    bool? isAnonymous,
    DateTime? slaDueAt,
    String? location,
    List<String>? attachmentIds,
  }) {
    return Ticket(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      reporterId: reporterId ?? this.reporterId,
      assigneeId: assigneeId ?? this.assigneeId,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      slaDueAt: slaDueAt ?? this.slaDueAt,
      location: location ?? this.location,
      attachmentIds: attachmentIds ?? this.attachmentIds,
    );
  }

  bool get isOverdue => slaDueAt != null && DateTime.now().isAfter(slaDueAt!);
  
  Duration? get timeRemaining => slaDueAt != null 
      ? slaDueAt!.difference(DateTime.now()) 
      : null;

  String get statusDisplayName {
    switch (status) {
      case TicketStatus.open:
        return 'Open';
      case TicketStatus.inProgress:
        return 'In Progress';
      case TicketStatus.resolved:
        return 'Resolved';
      case TicketStatus.closed:
        return 'Closed';
      case TicketStatus.escalated:
        return 'Escalated';
    }
  }

  String get priorityDisplayName {
    switch (priority) {
      case TicketPriority.low:
        return 'Low';
      case TicketPriority.medium:
        return 'Medium';
      case TicketPriority.high:
        return 'High';
      case TicketPriority.urgent:
        return 'Urgent';
    }
  }

  String get categoryDisplayName {
    switch (category) {
      case TicketCategory.academic:
        return 'Academic';
      case TicketCategory.hostel:
        return 'Hostel';
      case TicketCategory.library:
        return 'Library';
      case TicketCategory.transport:
        return 'Transport';
      case TicketCategory.cafeteria:
        return 'Cafeteria';
      case TicketCategory.infrastructure:
        return 'Infrastructure';
      case TicketCategory.harassment:
        return 'Harassment';
      case TicketCategory.other:
        return 'Other';
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Ticket && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Ticket{id: $id, title: $title, status: $status, priority: $priority}';
  }
}