// Assistant models mirroring the backend's /assistant/chat contract
// (schemas/assistant.py: UIAction / ChatResponse).
import 'email.dart';

class UIAction {
  final String type;
  final Map<String, dynamic> params;

  const UIAction({required this.type, required this.params});

  factory UIAction.fromJson(Map<String, dynamic> json) => UIAction(
        type: json['type'] as String? ?? '',
        params: (json['params'] as Map?)?.cast<String, dynamic>() ?? const {},
      );
}

class AssistantResponse {
  final String sessionId;
  final String reply;
  final List<UIAction> actions;
  final Map<String, dynamic> data;

  const AssistantResponse({
    required this.sessionId,
    required this.reply,
    required this.actions,
    required this.data,
  });

  factory AssistantResponse.fromJson(Map<String, dynamic> json) => AssistantResponse(
        sessionId: json['session_id'] as String? ?? '',
        reply: json['reply'] as String? ?? '',
        actions: (json['actions'] as List?)
                ?.map((e) => UIAction.fromJson((e as Map).cast<String, dynamic>()))
                .toList() ??
            const [],
        data: (json['data'] as Map?)?.cast<String, dynamic>() ?? const {},
      );

  /// Emails returned by search/filter tools (data.emails), if any.
  List<EmailSummary> get emails =>
      (data['emails'] as List?)
          ?.map((e) => EmailSummary.fromJson((e as Map).cast<String, dynamic>()))
          .toList() ??
      const [];

  /// A single opened email (data.email), if any.
  EmailDetail? get email {
    final e = data['email'];
    if (e is Map) return EmailDetail.fromJson(e.cast<String, dynamic>());
    return null;
  }
}

enum ChatRole { user, assistant }

/// One bubble in the assistant panel. May carry rich email payloads to render
/// as preview cards instead of plain text.
class ChatMessage {
  final ChatRole role;
  final String text;
  final List<EmailSummary> emails;
  final EmailSummary? openedEmail;

  const ChatMessage({
    required this.role,
    required this.text,
    this.emails = const [],
    this.openedEmail,
  });
}
