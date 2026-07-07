// The heart of "the AI controls the UI": translate the backend's UIAction list
// into concrete AppState mutations. Data-backed actions (show_emails, open_email)
// read their rows from the AssistantResponse the backend already fetched.
import '../models/assistant.dart';
import 'app_state.dart';

class ActionExecutor {
  ActionExecutor(this.state);

  final AppState state;

  Future<void> apply(AssistantResponse res) async {
    for (final action in res.actions) {
      await _applyOne(action, res);
    }
  }

  Future<void> _applyOne(UIAction action, AssistantResponse res) async {
    final p = action.params;
    switch (action.type) {
      case 'navigate':
        final view = _viewFromName(p['view'] as String?);
        if (view != null) state.setView(view);
        break;

      case 'fill_compose':
        await state.fillComposeVisible(
          {'to': p['to'], 'cc': p['cc'], 'subject': p['subject'], 'body': p['body']},
          mode: ComposeMode.newEmail,
        );
        break;

      case 'prefill_reply':
        await state.fillComposeVisible(
          {'to': p['to'], 'subject': p['subject'], 'body': p['body']},
          mode: ComposeMode.reply,
          replyToId: p['reply_to_id'] as String?,
        );
        break;

      case 'send_email':
        // Human-in-the-loop: never auto-send. Flag the compose form for the user
        // to review and press Send.
        if (p['requires_confirmation'] == true) {
          state.markPendingSend();
        }
        break;

      case 'show_emails':
        state.showEmails(
          res.emails,
          (p['filters'] as Map?)?.cast<String, dynamic>() ?? const {},
          p['scope'] as String? ?? 'all',
        );
        break;

      case 'open_email':
        final email = res.email;
        if (email != null) state.showOpenedEmail(email);
        break;

      default:
        // Unknown action types are ignored (forward-compatible).
        break;
    }
  }

  MailView? _viewFromName(String? name) => switch (name) {
        'inbox' => MailView.inbox,
        'sent' => MailView.sent,
        'compose' => MailView.compose,
        'detail' => MailView.detail,
        _ => null,
      };
}
