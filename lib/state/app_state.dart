// Single source of truth for the whole app (kept intentionally simple).
// Holds mail lists, the open email, compose form state, assistant chat, filters,
// connection + theme, and the SSE subscription. The UI reads this via Provider;
// the assistant drives it through ActionExecutor.
import 'dart:async';

import 'package:flutter/material.dart';

import '../models/assistant.dart';
import '../models/email.dart';
import '../services/api_client.dart';
import '../services/sse_client.dart';
import 'action_executor.dart';

enum MailView { inbox, sent, compose, detail }

enum ComposeMode { newEmail, reply }

class AppState extends ChangeNotifier {
  AppState({ApiClient? api}) : _api = api ?? ApiClient() {
    _executor = ActionExecutor(this);
  }

  final ApiClient _api;
  ApiClient get api => _api;
  late final ActionExecutor _executor;

  // ---- Connection ----
  bool _checkingAuth = true;
  bool _connected = false;
  bool get checkingAuth => _checkingAuth;
  bool get connected => _connected;

  // ---- Navigation / lists ----
  MailView _view = MailView.inbox;
  MailView get view => _view;

  List<EmailSummary> _list = [];
  List<EmailSummary> get list => _list;
  String _listTitle = 'Inbox';
  String get listTitle => _listTitle;
  bool _listLoading = false;
  bool get listLoading => _listLoading;
  Map<String, dynamic> _activeFilters = {};
  Map<String, dynamic> get activeFilters => _activeFilters;

  // ---- Open email ----
  EmailDetail? _openEmail;
  EmailDetail? get openEmail => _openEmail;
  bool _detailLoading = false;
  bool get detailLoading => _detailLoading;

  // ---- Compose (controllers shared by UI + assistant fill) ----
  final toController = TextEditingController();
  final subjectController = TextEditingController();
  final bodyController = TextEditingController();
  final ccController = TextEditingController();
  ComposeMode _composeMode = ComposeMode.newEmail;
  ComposeMode get composeMode => _composeMode;
  String? _replyToId;
  bool _pendingSend = false; // assistant prepared a send awaiting user confirmation (HITL)
  bool get pendingSend => _pendingSend;
  bool _sending = false;
  bool get sending => _sending;

  // ---- Assistant ----
  final List<ChatMessage> chat = [];
  String? _sessionId;
  bool _assistantBusy = false;
  bool get assistantBusy => _assistantBusy;

  // ---- Theme ----
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  // ---- Transient UI messages (SnackBars) ----
  void Function(String message)? onNotify;
  void notify(String m) => onNotify?.call(m);

  StreamSubscription<Map<String, dynamic>>? _sseSub;

  // ================= lifecycle =================

  Future<void> init() async {
    _checkingAuth = true;
    notifyListeners();
    try {
      _connected = await _api.authStatus();
    } catch (_) {
      _connected = false;
    }
    _checkingAuth = false;
    notifyListeners();
    if (_connected) {
      await loadInbox();
      _subscribeRealtime();
    }
  }

  Future<void> refreshConnection() => init();

  void _subscribeRealtime() {
    _sseSub?.cancel();
    _sseSub = subscribeToSse(_api.sseUrl).listen(_onRealtimeEvent);
  }

  void _onRealtimeEvent(Map<String, dynamic> event) {
    if (event['type'] != 'new_email') return;
    final raw = event['email'];
    if (raw is! Map) return;
    final email = EmailSummary.fromJson(raw.cast<String, dynamic>());
    // Only live-prepend when the user is looking at an unfiltered inbox.
    if (_view == MailView.inbox && _listTitle == 'Inbox' && _activeFilters.isEmpty) {
      _list = [email, ..._list];
      notifyListeners();
    }
    notify('New mail from ${email.senderLabel}');
  }

  // ================= navigation / data =================

  void setView(MailView v) {
    _view = v;
    notifyListeners();
  }

  Future<void> loadInbox() async {
    await _loadList(() => _api.inbox(), 'Inbox', MailView.inbox, clearFilters: true);
  }

  Future<void> loadSent() async {
    await _loadList(() => _api.sent(), 'Sent', MailView.sent, clearFilters: true);
  }

  Future<void> applyFilters(Map<String, dynamic> filters) async {
    _activeFilters = Map.of(filters)..removeWhere((_, v) => v == null || v == '');
    await _loadList(
      () => _api.search(_activeFilters),
      _activeFilters.isEmpty ? 'Inbox' : 'Filtered',
      MailView.inbox,
      clearFilters: false,
    );
  }

  Future<void> _loadList(
    Future<List<EmailSummary>> Function() fetch,
    String title,
    MailView targetView, {
    required bool clearFilters,
  }) async {
    if (clearFilters) _activeFilters = {};
    _listLoading = true;
    _view = targetView;
    _listTitle = title;
    notifyListeners();
    try {
      _list = await fetch();
    } on ApiException catch (e) {
      notify(e.message);
    } catch (e) {
      notify('Failed to load mail: $e');
    } finally {
      _listLoading = false;
      notifyListeners();
    }
  }

  Future<void> openEmailById(String id) async {
    _detailLoading = true;
    _view = MailView.detail;
    notifyListeners();
    try {
      _openEmail = await _api.detail(id);
      _markReadLocally(id);
    } on ApiException catch (e) {
      notify(e.message);
    } catch (e) {
      notify('Failed to open email: $e');
    } finally {
      _detailLoading = false;
      notifyListeners();
    }
  }

  /// Used by the assistant (open_email) which already carries the full detail.
  void showOpenedEmail(EmailDetail email) {
    _openEmail = email;
    _markReadLocally(email.id);
    _view = MailView.detail;
    notifyListeners();
  }

  void _markReadLocally(String id) {
    _list = _list.map((e) => e.id == id ? e.copyWith(unread: false) : e).toList();
  }

  void showEmails(List<EmailSummary> emails, Map<String, dynamic> filters, String scope) {
    _list = emails;
    _activeFilters = Map.of(filters)..removeWhere((_, v) => v == null || v == '');
    _listTitle = scope == 'SENT' ? 'Sent' : (_activeFilters.isEmpty ? 'Results' : 'Filtered');
    _view = MailView.inbox;
    notifyListeners();
  }

  // ================= compose =================

  void startNewCompose() {
    _composeMode = ComposeMode.newEmail;
    _replyToId = null;
    _pendingSend = false;
    toController.clear();
    subjectController.clear();
    bodyController.clear();
    ccController.clear();
    _view = MailView.compose;
    notifyListeners();
  }

  void startReplyToOpen() {
    final email = _openEmail;
    if (email == null) {
      notify('Open an email first to reply.');
      return;
    }
    _composeMode = ComposeMode.reply;
    _replyToId = email.id;
    _pendingSend = false;
    toController.text = email.fromEmail;
    subjectController.text =
        email.subject.toLowerCase().startsWith('re:') ? email.subject : 'Re: ${email.subject}';
    bodyController.clear();
    ccController.clear();
    _view = MailView.compose;
    notifyListeners();
  }

  void startForwardOpen() {
    final email = _openEmail;
    if (email == null) return;
    _composeMode = ComposeMode.newEmail;
    _replyToId = null;
    _pendingSend = false;
    toController.clear();
    subjectController.text =
        email.subject.toLowerCase().startsWith('fwd:') ? email.subject : 'Fwd: ${email.subject}';
    bodyController.text = '\n\n---------- Forwarded message ----------\n'
        'From: ${email.senderLabel} <${email.fromEmail}>\n'
        'Subject: ${email.subject}\n\n${email.bodyText}';
    ccController.clear();
    _view = MailView.compose;
    notifyListeners();
  }

  /// Assistant-driven visible fill: switch to compose then populate field-by-field
  /// so the user watches it happen.
  Future<void> fillComposeVisible(
    Map<String, dynamic> fields, {
    required ComposeMode mode,
    String? replyToId,
  }) async {
    _composeMode = mode;
    _replyToId = replyToId;
    _view = MailView.compose;
    if (mode == ComposeMode.newEmail) {
      toController.clear();
      subjectController.clear();
      bodyController.clear();
      ccController.clear();
    }
    notifyListeners();

    Future<void> typeInto(TextEditingController c, String? value) async {
      if (value == null || value.isEmpty) return;
      await Future.delayed(const Duration(milliseconds: 260));
      c.text = value;
      notifyListeners();
    }

    await typeInto(toController, fields['to'] as String?);
    await typeInto(ccController, fields['cc'] as String?);
    await typeInto(subjectController, fields['subject'] as String?);
    await typeInto(bodyController, fields['body'] as String?);
  }

  void markPendingSend() {
    _pendingSend = true;
    notifyListeners();
  }

  Future<void> sendCompose() async {
    if (_sending) return;
    final to = toController.text.trim();
    final body = bodyController.text;
    if (_composeMode == ComposeMode.newEmail && to.isEmpty) {
      notify('Add a recipient before sending.');
      return;
    }
    _sending = true;
    notifyListeners();
    try {
      if (_composeMode == ComposeMode.reply && _replyToId != null) {
        await _api.reply(id: _replyToId!, body: body);
      } else {
        await _api.send(
          to: to,
          subject: subjectController.text.trim(),
          body: body,
          cc: ccController.text.trim().isEmpty ? null : ccController.text.trim(),
        );
      }
      _pendingSend = false;
      notify('Email sent');
      await loadInbox();
    } on ApiException catch (e) {
      notify(e.message);
    } catch (e) {
      notify('Failed to send: $e');
    } finally {
      _sending = false;
      notifyListeners();
    }
  }

  // ================= assistant =================

  Map<String, dynamic> uiContext() => {
        'current_view': _view.name,
        'open_email_id': _openEmail?.id,
        'active_filters': _activeFilters.isEmpty ? null : _activeFilters,
      };

  Future<void> sendAssistantMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _assistantBusy) return;
    chat.add(ChatMessage(role: ChatRole.user, text: trimmed));
    _assistantBusy = true;
    notifyListeners();
    try {
      final res = await _api.chat(
        message: trimmed,
        uiContext: uiContext(),
        sessionId: _sessionId,
      );
      _sessionId = res.sessionId;
      chat.add(ChatMessage(
        role: ChatRole.assistant,
        text: res.reply,
        emails: res.emails,
        openedEmail: res.email,
      ));
      notifyListeners();
      await _executor.apply(res);
    } on ApiException catch (e) {
      chat.add(ChatMessage(role: ChatRole.assistant, text: '⚠️ ${e.message}'));
    } catch (e) {
      chat.add(ChatMessage(role: ChatRole.assistant, text: '⚠️ Something went wrong: $e'));
    } finally {
      _assistantBusy = false;
      notifyListeners();
    }
  }

  // ================= theme =================

  void toggleTheme() {
    _themeMode = switch (_themeMode) {
      ThemeMode.system => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.light,
      ThemeMode.light => ThemeMode.system,
    };
    notifyListeners();
  }

  @override
  void dispose() {
    _sseSub?.cancel();
    toController.dispose();
    subjectController.dispose();
    bodyController.dispose();
    ccController.dispose();
    super.dispose();
  }
}
