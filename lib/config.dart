/// Backend base URL. Override at build/run time with:
///   flutter run -d chrome --dart-define=BACKEND_URL=http://localhost:10000
const String kBackendBaseUrl = String.fromEnvironment(
  'BACKEND_URL',
  defaultValue: 'http://localhost:10000',
);
