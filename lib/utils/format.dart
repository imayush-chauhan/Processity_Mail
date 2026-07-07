import 'package:intl/intl.dart';

/// Compact, context-aware timestamp for list rows and headers.
String formatDate(DateTime? date) {
  if (date == null) return '';
  final local = date.toLocal();
  final now = DateTime.now();
  final sameDay = local.year == now.year && local.month == now.month && local.day == now.day;
  if (sameDay) return DateFormat.jm().format(local); // 3:04 PM
  if (local.year == now.year) return DateFormat.MMMd().format(local); // Jul 6
  return DateFormat.yMMMd().format(local); // Jul 6, 2025
}
