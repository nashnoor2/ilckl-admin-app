import 'package:intl/intl.dart';

/// Timezone utilities targeting `Asia/Kuala_Lumpur` (UTC+8, no DST).
class DateTimeUtils {
  DateTimeUtils._();

  static const Duration _mytOffset = Duration(hours: 8);

  static DateTime toMyt(DateTime dateTime) => dateTime.toUtc().add(_mytOffset);

  static String formatMytDateTime(DateTime? dateTime) {
    if (dateTime == null) return '-';
    final myt = toMyt(dateTime);
    return '${DateFormat('dd MMM yyyy, HH:mm').format(myt)} MYT';
  }

  static String formatMytTime(DateTime? dateTime) {
    if (dateTime == null) return '-';
    final myt = toMyt(dateTime);
    return '${DateFormat('HH:mm').format(myt)} MYT';
  }

  static String formatIsoDate(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    return DateFormat('dd MMM yyyy').format(parsed);
  }

  static String formatShortTimeRange(String? start, String? end) {
    final s = (start ?? '').trim();
    final e = (end ?? '').trim();
    if (s.isEmpty && e.isEmpty) return '';
    String trimSec(String val) =>
        val.length >= 5 && val[2] == ':' ? val.substring(0, 5) : val;
    if (s.isNotEmpty && e.isNotEmpty) return '${trimSec(s)} – ${trimSec(e)}';
    return trimSec(s.isNotEmpty ? s : e);
  }

  static String formatCacheAge(DateTime cachedAt) {
    final myt = toMyt(cachedAt);
    return DateFormat('HH:mm').format(myt);
  }
}
