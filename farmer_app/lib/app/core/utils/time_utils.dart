import 'package:intl/intl.dart';

class TimeUtils {
  /// Converts an ISO-8601 string, unix timestamp, or existing string representation
  /// into a clean, human-friendly relative or clock timestamp.
  /// E.g.:
  /// - Under 1 min: 'Just now'
  /// - Under 1 hour: '5m'
  /// - Same day: '10:45 AM'
  /// - Yesterday: 'Yesterday'
  /// - Within 7 days: 'Tue'
  /// - Older: '14 Sep' or '14/09/25'
  static String formatChatTimestamp(dynamic input) {
    if (input == null) return '';
    final str = input.toString().trim();
    if (str.isEmpty) return '';

    // If it's already a clean clock representation like '10:45 AM', return it
    if (RegExp(r'^\d{1,2}:\d{2}\s?(AM|PM)$', caseSensitive: false).hasMatch(str)) {
      return str;
    }

    DateTime? dt;

    // Try parsing as ISO-8601 or standard DateTime
    dt = DateTime.tryParse(str);

    // If not, check if it's milliseconds / seconds since epoch
    if (dt == null) {
      final numVal = int.tryParse(str);
      if (numVal != null) {
        if (str.length > 10) {
          dt = DateTime.fromMillisecondsSinceEpoch(numVal);
        } else {
          dt = DateTime.fromMillisecondsSinceEpoch(numVal * 1000);
        }
      }
    }

    if (dt == null) {
      if (str.toLowerCase() == 'just now' || str.toLowerCase() == 'now') {
        return 'Just now';
      }
      if (str.toLowerCase() == 'followed') {
        return '';
      }
      return str;
    }

    final now = DateTime.now();
    final localDt = dt.toLocal();
    final difference = now.difference(localDt);

    if (difference.isNegative || difference.inSeconds < 45) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    }

    final isToday = localDt.year == now.year &&
        localDt.month == now.month &&
        localDt.day == now.day;
    if (isToday) {
      return DateFormat('h:mm a').format(localDt);
    }

    final yesterday = now.subtract(const Duration(days: 1));
    final isYesterday = localDt.year == yesterday.year &&
        localDt.month == yesterday.month &&
        localDt.day == yesterday.day;
    if (isYesterday) {
      return 'Yesterday';
    }

    if (difference.inDays < 7) {
      return DateFormat('EEE').format(localDt);
    }

    if (localDt.year == now.year) {
      return DateFormat('d MMM').format(localDt);
    }

    return DateFormat('dd/MM/yy').format(localDt);
  }

  /// Formats in-chat message timestamps to clean clock time (e.g., '10:45 AM' or '23:11')
  static String formatMessageBubbleTime(dynamic input) {
    if (input == null) return '';
    final str = input.toString().trim();
    if (str.isEmpty) return '';

    // If it's already a clean clock representation like '10:45 AM' or '21:18', return it
    if (RegExp(r'^\d{1,2}:\d{2}(\s?(AM|PM))?$', caseSensitive: false).hasMatch(str)) {
      return str;
    }

    DateTime? dt = DateTime.tryParse(str);
    if (dt == null) {
      final numVal = int.tryParse(str);
      if (numVal != null) {
        if (str.length > 10) {
          dt = DateTime.fromMillisecondsSinceEpoch(numVal);
        } else {
          dt = DateTime.fromMillisecondsSinceEpoch(numVal * 1000);
        }
      }
    }

    if (dt != null) {
      return DateFormat('h:mm a').format(dt.toLocal());
    }

    if (str.toLowerCase() == 'just now' || str.toLowerCase() == 'now') {
      return DateFormat('h:mm a').format(DateTime.now());
    }

    return str;
  }

  /// Parses any timestamp representation (ISO-8601, milliseconds epoch, seconds epoch) to DateTime.
  static DateTime? parseToDateTime(dynamic input) {
    if (input == null) return null;
    if (input is DateTime) return input;
    final str = input.toString().trim();
    if (str.isEmpty) return null;

    DateTime? dt = DateTime.tryParse(str);
    if (dt != null) return dt.toLocal();

    final numVal = int.tryParse(str);
    if (numVal != null) {
      if (str.length > 10) {
        return DateTime.fromMillisecondsSinceEpoch(numVal).toLocal();
      } else {
        return DateTime.fromMillisecondsSinceEpoch(numVal * 1000).toLocal();
      }
    }
    return null;
  }

  /// Returns WhatsApp-style date separator string:
  /// - Today -> 'Today'
  /// - Yesterday -> 'Yesterday'
  /// - Within past 7 days -> Day name (e.g. 'Monday', 'Tuesday')
  /// - Older than 7 days -> Date formatted (e.g. '14 September 2026' or '14 Sep 2026')
  static String formatDateSeparator(dynamic input) {
    final dt = parseToDateTime(input);
    if (dt == null) return '';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final msgDay = DateTime(dt.year, dt.month, dt.day);

    final differenceInDays = today.difference(msgDay).inDays;

    if (differenceInDays == 0) {
      return 'Today';
    } else if (differenceInDays == 1) {
      return 'Yesterday';
    } else if (differenceInDays > 1 && differenceInDays < 7) {
      return DateFormat('EEEE').format(dt); // e.g. Monday, Tuesday
    } else if (msgDay.year == today.year) {
      return DateFormat('d MMMM').format(dt); // e.g. 11 September
    } else {
      return DateFormat('d MMMM yyyy').format(dt); // e.g. 11 September 2025
    }
  }
}

