// Server-Sent Events subscription for real-time inbox updates.
// Conditional import: real EventSource on web, a no-op empty stream elsewhere
// (the app ships as web, but this keeps it compiling on every target).
import 'sse_stub.dart' if (dart.library.html) 'sse_web.dart' as impl;

/// Yields decoded JSON events from the backend's /realtime/stream endpoint.
Stream<Map<String, dynamic>> subscribeToSse(String url) => impl.subscribeToSse(url);
