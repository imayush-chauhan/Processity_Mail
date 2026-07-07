// Web SSE via the browser EventSource (package:web + js_interop).
// The browser auto-reconnects on transient errors; we close the source when the
// Dart stream is cancelled.
import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

Stream<Map<String, dynamic>> subscribeToSse(String url) {
  final source = web.EventSource(url);
  late StreamController<Map<String, dynamic>> controller;

  void handle(web.MessageEvent event) {
    final data = event.data?.dartify();
    if (data is! String) return;
    try {
      final decoded = jsonDecode(data);
      if (decoded is Map<String, dynamic>) controller.add(decoded);
    } catch (_) {
      // ignore malformed frames / comment pings
    }
  }

  final listener = handle.toJS;

  controller = StreamController<Map<String, dynamic>>(
    onListen: () => source.addEventListener('message', listener),
    onCancel: () {
      source.removeEventListener('message', listener);
      source.close();
    },
  );

  return controller.stream;
}
