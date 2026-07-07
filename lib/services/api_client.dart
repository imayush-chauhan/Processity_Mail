// Typed HTTP wrappers over the FastAPI backend. No credentials/cookies are sent
// (the backend holds the Gmail token), so plain requests satisfy the "*" CORS policy.
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/assistant.dart';
import '../models/email.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);
  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _base = baseUrl ?? kBackendBaseUrl;

  final http.Client _client;
  final String _base;

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final params = <String, String>{};
    query?.forEach((k, v) {
      if (v != null) params[k] = '$v';
    });
    return Uri.parse('$_base$path').replace(queryParameters: params.isEmpty ? null : params);
  }

  Map<String, dynamic> _decode(http.Response r) {
    if (r.statusCode < 200 || r.statusCode >= 300) {
      String detail = r.body;
      try {
        detail = (jsonDecode(r.body) as Map)['detail']?.toString() ?? r.body;
      } catch (_) {}
      throw ApiException(r.statusCode, detail);
    }
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  // ---- Auth ----
  Future<bool> authStatus() async {
    final r = await _client.get(_uri('/auth/status'));
    return _decode(r)['connected'] as bool? ?? false;
  }

  String get loginUrl => '$_base/auth/google/login';

  // ---- Mail ----
  Future<List<EmailSummary>> inbox({int limit = 25}) =>
      _list('/mail/inbox', {'limit': limit});

  Future<List<EmailSummary>> sent({int limit = 25}) =>
      _list('/mail/sent', {'limit': limit});

  Future<List<EmailSummary>> search(Map<String, dynamic> filters, {int limit = 25}) =>
      _list('/mail/search', {...filters, 'limit': limit});

  Future<List<EmailSummary>> _list(String path, Map<String, dynamic> query) async {
    final r = await _client.get(_uri(path, query));
    final data = _decode(r);
    return (data['messages'] as List? ?? [])
        .map((e) => EmailSummary.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<EmailDetail> detail(String id) async {
    final r = await _client.get(_uri('/mail/$id'));
    return EmailDetail.fromJson(_decode(r));
  }

  Future<void> send({
    required String to,
    required String subject,
    required String body,
    String? cc,
    String? bcc,
  }) async {
    final r = await _client.post(
      _uri('/mail/send'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'to': to, 'subject': subject, 'body': body, 'cc': cc, 'bcc': bcc}),
    );
    _decode(r);
  }

  Future<void> reply({required String id, required String body}) async {
    final r = await _client.post(
      _uri('/mail/$id/reply'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'body': body}),
    );
    _decode(r);
  }

  // ---- Assistant ----
  Future<AssistantResponse> chat({
    required String message,
    Map<String, dynamic>? uiContext,
    String? sessionId,
  }) async {
    final r = await _client.post(
      _uri('/assistant/chat'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'message': message,
        'ui_context': uiContext,
        'session_id': sessionId,
      }),
    );
    return AssistantResponse.fromJson(_decode(r));
  }

  String get sseUrl => '$_base/realtime/stream';
}
