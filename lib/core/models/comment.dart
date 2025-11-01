import 'attachment.dart';

class Comment {
  final String id;
  final String ticketId;
  final String authorId;
  final String text;
  final List<Attachment> attachments;
  final DateTime createdAt;
  final bool isInternal; // Internal notes for admin/officers

  const Comment({
    required this.id,
    required this.ticketId,
    required this.authorId,
    required this.text,
    this.attachments = const [],
    required this.createdAt,
    this.isInternal = false,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] as String,
      ticketId: json['ticketId'] as String,
      authorId: json['authorId'] as String,
      text: json['text'] as String,
      attachments:
          (json['attachments'] as List<dynamic>?)
              ?.map((e) => Attachment.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      isInternal: json['isInternal'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticketId': ticketId,
      'authorId': authorId,
      'text': text,
      'attachments': attachments.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'isInternal': isInternal,
    };
  }

  Comment copyWith({
    String? id,
    String? ticketId,
    String? authorId,
    String? text,
    List<Attachment>? attachments,
    DateTime? createdAt,
    bool? isInternal,
  }) {
    return Comment(
      id: id ?? this.id,
      ticketId: ticketId ?? this.ticketId,
      authorId: authorId ?? this.authorId,
      text: text ?? this.text,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt ?? this.createdAt,
      isInternal: isInternal ?? this.isInternal,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Comment && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Comment{id: $id, authorId: $authorId, text: ${text.length > 50 ? text.substring(0, 50) + '...' : text}}';
  }
}
