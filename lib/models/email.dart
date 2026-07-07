// Email models mirroring the backend's normalized schemas
// (schemas/mail.py: EmailSummary / EmailDetail).

class EmailSummary {
  final String id;
  final String threadId;
  final String fromName;
  final String fromEmail;
  final String to;
  final String subject;
  final String preview;
  final DateTime? date;
  final bool unread;
  final List<String> labels;

  const EmailSummary({
    required this.id,
    required this.threadId,
    required this.fromName,
    required this.fromEmail,
    required this.to,
    required this.subject,
    required this.preview,
    required this.date,
    required this.unread,
    required this.labels,
  });

  factory EmailSummary.fromJson(Map<String, dynamic> json) {
    return EmailSummary(
      id: json['id'] as String? ?? '',
      threadId: json['thread_id'] as String? ?? '',
      fromName: json['from_name'] as String? ?? '',
      fromEmail: json['from_email'] as String? ?? '',
      to: json['to'] as String? ?? '',
      subject: json['subject'] as String? ?? '(no subject)',
      preview: json['preview'] as String? ?? '',
      date: _parseDate(json['date']),
      unread: json['unread'] as bool? ?? false,
      labels: (json['labels'] as List?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }

  /// Best display name for the sender.
  String get senderLabel => fromName.isNotEmpty ? fromName : fromEmail;

  EmailSummary copyWith({bool? unread}) => EmailSummary(
        id: id,
        threadId: threadId,
        fromName: fromName,
        fromEmail: fromEmail,
        to: to,
        subject: subject,
        preview: preview,
        date: date,
        unread: unread ?? this.unread,
        labels: labels,
      );
}

class EmailDetail extends EmailSummary {
  final String cc;
  final String messageIdHeader;
  final String references;
  final String bodyText;
  final String bodyHtml;

  const EmailDetail({
    required super.id,
    required super.threadId,
    required super.fromName,
    required super.fromEmail,
    required super.to,
    required super.subject,
    required super.preview,
    required super.date,
    required super.unread,
    required super.labels,
    required this.cc,
    required this.messageIdHeader,
    required this.references,
    required this.bodyText,
    required this.bodyHtml,
  });

  factory EmailDetail.fromJson(Map<String, dynamic> json) {
    final s = EmailSummary.fromJson(json);
    return EmailDetail(
      id: s.id,
      threadId: s.threadId,
      fromName: s.fromName,
      fromEmail: s.fromEmail,
      to: s.to,
      subject: s.subject,
      preview: s.preview,
      date: s.date,
      unread: s.unread,
      labels: s.labels,
      cc: json['cc'] as String? ?? '',
      messageIdHeader: json['message_id_header'] as String? ?? '',
      references: json['references'] as String? ?? '',
      bodyText: json['body_text'] as String? ?? '',
      bodyHtml: json['body_html'] as String? ?? '',
    );
  }
}

DateTime? _parseDate(dynamic raw) {
  if (raw is! String || raw.isEmpty) return null;
  return DateTime.tryParse(raw);
}
