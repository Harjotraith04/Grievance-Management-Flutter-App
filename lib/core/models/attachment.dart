class Attachment {
  final String id;
  final String ticketId;
  final String url;
  final String filename;
  final String mimeType;
  final DateTime uploadedAt;
  final int? fileSize;

  const Attachment({
    required this.id,
    required this.ticketId,
    required this.url,
    required this.filename,
    required this.mimeType,
    required this.uploadedAt,
    this.fileSize,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      id: json['id'] as String,
      ticketId: json['ticketId'] as String,
      url: json['url'] as String,
      filename: json['filename'] as String,
      mimeType: json['mimeType'] as String,
      uploadedAt: DateTime.parse(json['uploadedAt'] as String),
      fileSize: json['fileSize'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticketId': ticketId,
      'url': url,
      'filename': filename,
      'mimeType': mimeType,
      'uploadedAt': uploadedAt.toIso8601String(),
      'fileSize': fileSize,
    };
  }

  Attachment copyWith({
    String? id,
    String? ticketId,
    String? url,
    String? filename,
    String? mimeType,
    DateTime? uploadedAt,
    int? fileSize,
  }) {
    return Attachment(
      id: id ?? this.id,
      ticketId: ticketId ?? this.ticketId,
      url: url ?? this.url,
      filename: filename ?? this.filename,
      mimeType: mimeType ?? this.mimeType,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      fileSize: fileSize ?? this.fileSize,
    );
  }

  bool get isImage => mimeType.startsWith('image/');
  bool get isDocument =>
      mimeType.startsWith('application/') || mimeType.startsWith('text/');
  bool get isVideo => mimeType.startsWith('video/');
  bool get isAudio => mimeType.startsWith('audio/');

  String get fileExtension {
    final parts = filename.split('.');
    return parts.length > 1 ? parts.last.toLowerCase() : '';
  }

  String get displaySize {
    if (fileSize == null) return '';

    const int kb = 1024;
    const int mb = kb * 1024;
    const int gb = mb * 1024;

    if (fileSize! >= gb) {
      return '${(fileSize! / gb).toStringAsFixed(1)} GB';
    } else if (fileSize! >= mb) {
      return '${(fileSize! / mb).toStringAsFixed(1)} MB';
    } else if (fileSize! >= kb) {
      return '${(fileSize! / kb).toStringAsFixed(1)} KB';
    } else {
      return '$fileSize B';
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Attachment && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Attachment{id: $id, filename: $filename, mimeType: $mimeType}';
  }
}
