// Unit tests for the core "AI controls the UI" mapping: backend actions -> AppState.
import 'package:flutter_test/flutter_test.dart';
import 'package:processity_mail/models/assistant.dart';
import 'package:processity_mail/state/action_executor.dart';
import 'package:processity_mail/state/app_state.dart';

void main() {
  late AppState state;
  late ActionExecutor executor;

  setUp(() {
    state = AppState();
    executor = ActionExecutor(state);
  });

  tearDown(() => state.dispose());

  AssistantResponse resp(
    List<Map<String, dynamic>> actions, [
    Map<String, dynamic> data = const {},
  ]) =>
      AssistantResponse.fromJson({
        'session_id': 's',
        'reply': '',
        'actions': actions,
        'data': data,
      });

  test('fill_compose opens compose and fills the fields', () async {
    await executor.apply(resp([
      {'type': 'navigate', 'params': {'view': 'compose'}},
      {
        'type': 'fill_compose',
        'params': {
          'to': 'john@example.com',
          'subject': 'Meeting Tomorrow',
          'body': "Let's meet at 3pm",
        },
      },
    ]));

    expect(state.view, MailView.compose);
    expect(state.toController.text, 'john@example.com');
    expect(state.subjectController.text, 'Meeting Tomorrow');
    expect(state.bodyController.text, "Let's meet at 3pm");
  });

  test('send_email with confirmation flags pendingSend (no auto-send)', () async {
    await executor.apply(resp([
      {'type': 'send_email', 'params': {'requires_confirmation': true, 'mode': 'new'}},
    ]));

    expect(state.pendingSend, isTrue);
  });

  test('show_emails replaces the main list and shows inbox', () async {
    await executor.apply(resp(
      [
        {
          'type': 'show_emails',
          'params': {'scope': 'all', 'filters': {'unread': true}, 'count': 1},
        }
      ],
      {
        'emails': [
          {'id': '1', 'subject': 'Hello', 'from_name': 'Sarah', 'preview': 'hi there'}
        ],
      },
    ));

    expect(state.view, MailView.inbox);
    expect(state.list.length, 1);
    expect(state.list.first.subject, 'Hello');
    expect(state.activeFilters['unread'], true);
  });

  test('open_email opens the detail view with the returned email', () async {
    await executor.apply(resp(
      [
        {'type': 'open_email', 'params': {'id': '42'}}
      ],
      {
        'email': {'id': '42', 'subject': 'Invoice', 'body_text': 'Body here', 'from_email': 'd@x.com'},
      },
    ));

    expect(state.view, MailView.detail);
    expect(state.openEmail?.id, '42');
    expect(state.openEmail?.bodyText, 'Body here');
  });

  test('prefill_reply opens compose in reply mode with the reply target', () async {
    await executor.apply(resp([
      {
        'type': 'prefill_reply',
        'params': {'to': 'sarah@x.com', 'subject': 'Re: Update', 'body': 'Sounds good', 'reply_to_id': 'abc'},
      },
    ]));

    expect(state.view, MailView.compose);
    expect(state.composeMode, ComposeMode.reply);
    expect(state.toController.text, 'sarah@x.com');
    expect(state.bodyController.text, 'Sounds good');
  });
}
