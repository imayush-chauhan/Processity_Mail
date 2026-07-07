// Non-web fallback: no SSE available, yield nothing.
Stream<Map<String, dynamic>> subscribeToSse(String url) =>
    const Stream<Map<String, dynamic>>.empty();
