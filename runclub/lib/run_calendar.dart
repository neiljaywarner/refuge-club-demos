import 'dart:convert';

/// Default duration for a Lakeside Run Club group run event.
const defaultRunDuration = Duration(minutes: 60);

/// Pure-Dart calendar payload for a single upcoming group run.
class RunCalendarEvent {
  /// Creates a [RunCalendarEvent].
  const RunCalendarEvent({
    required this.title,
    required this.location,
    required this.description,
    required this.startUtc,
    required this.endUtc,
    required this.uid,
    required this.filename,
  });

  /// Calendar summary, e.g. `Track Tuesday (Lakeside Run Club demo)`.
  final String title;

  /// Meeting place for the run.
  final String location;

  /// Human-readable description clearly marked as a Refuge demo.
  final String description;

  /// Next upcoming start timestamp in UTC.
  final DateTime startUtc;

  /// End timestamp in UTC.
  final DateTime endUtc;

  /// Deterministic RFC 5545 event identifier.
  final String uid;

  /// Safe `.ics` filename for client-side download.
  final String filename;
}

/// Parses an English weekday name (`Monday`..`Sunday`) to [DateTime.monday]..[DateTime.sunday].
int parseWeekday(String day) => switch (day.trim().toLowerCase()) {
  'monday' => DateTime.monday,
  'tuesday' => DateTime.tuesday,
  'wednesday' => DateTime.wednesday,
  'thursday' => DateTime.thursday,
  'friday' => DateTime.friday,
  'saturday' => DateTime.saturday,
  'sunday' => DateTime.sunday,
  _ => throw FormatException('Unsupported weekday "$day".'),
};

/// Parses a 12-hour clock string such as `6:00 AM` or `6:30 PM` into `(hour24, minute)`.
(int hour, int minute) parseTwelveHourTime(String raw) {
  final match = RegExp(
    r'^\s*(\d{1,2}):(\d{2})\s*(AM|PM)\s*$',
    caseSensitive: false,
  ).firstMatch(raw);
  if (match == null) {
    throw FormatException('Unsupported 12-hour time "$raw".');
  }
  final hour12 = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  final period = match.group(3)!.toUpperCase();
  if (hour12 < 1 || hour12 > 12 || minute < 0 || minute > 59) {
    throw FormatException('Out-of-range 12-hour time "$raw".');
  }
  final hour24 = switch ((hour12, period)) {
    (12, 'AM') => 0,
    (12, 'PM') => 12,
    (final h, 'PM') => h + 12,
    (final h, _) => h,
  };
  return (hour24, minute);
}

/// Computes the UTC timestamp of the [nth] Sunday (1-indexed) in [year]-[month] at [hourUtc].
DateTime _nthSundayUtc(int year, int month, int nth, int hourUtc) {
  final firstOfMonth = DateTime.utc(year, month, 1);
  final daysToFirstSunday = (DateTime.sunday - firstOfMonth.weekday) % 7;
  final day = 1 + daysToFirstSunday + (nth - 1) * 7;
  return DateTime.utc(year, month, day, hourUtc);
}

/// Returns `true` when [utc] falls inside US Central Daylight Time (`America/Chicago`, UTC-5).
///
/// Uses current US DST rules: starts the 2nd Sunday of March at 02:00 CST (08:00 UTC)
/// and ends the 1st Sunday of November at 02:00 CDT (07:00 UTC).
bool isChicagoDaylightTime(DateTime utc) {
  final instant = utc.toUtc();
  final dstStart = _nthSundayUtc(instant.year, DateTime.march, 2, 8);
  final dstEnd = _nthSundayUtc(instant.year, DateTime.november, 1, 7);
  return !instant.isBefore(dstStart) && instant.isBefore(dstEnd);
}

/// Converts a wall-clock `America/Chicago` date and time into UTC using US Central DST rules.
DateTime chicagoLocalToUtc({
  required int year,
  required int month,
  required int day,
  required int hour,
  required int minute,
}) {
  final dstStart = _nthSundayUtc(year, DateTime.march, 2, 8);
  final dstEnd = _nthSundayUtc(year, DateTime.november, 1, 7);
  final cdtCandidate = DateTime.utc(year, month, day, hour + 5, minute);
  if (!cdtCandidate.isBefore(dstStart) && cdtCandidate.isBefore(dstEnd)) {
    return cdtCandidate;
  }
  return DateTime.utc(year, month, day, hour + 6, minute);
}

/// Computes the next strictly future occurrence of a weekly `America/Chicago` slot in UTC.
DateTime nextChicagoOccurrenceUtc({
  required int weekday,
  required int hour,
  required int minute,
  required DateTime nowUtc,
}) {
  final anchorUtc = nowUtc.toUtc();
  final offsetHours = isChicagoDaylightTime(anchorUtc) ? -5 : -6;
  final chicagoNow = anchorUtc.add(Duration(hours: offsetHours));
  final daysAhead = (weekday - chicagoNow.weekday + 7) % 7;
  final candidateDate = DateTime.utc(
    chicagoNow.year,
    chicagoNow.month,
    chicagoNow.day + daysAhead,
  );
  final candidateUtc = chicagoLocalToUtc(
    year: candidateDate.year,
    month: candidateDate.month,
    day: candidateDate.day,
    hour: hour,
    minute: minute,
  );
  if (candidateUtc.isAfter(anchorUtc)) return candidateUtc;
  final nextWeekDate = DateTime.utc(
    candidateDate.year,
    candidateDate.month,
    candidateDate.day + 7,
  );
  return chicagoLocalToUtc(
    year: nextWeekDate.year,
    month: nextWeekDate.month,
    day: nextWeekDate.day,
    hour: hour,
    minute: minute,
  );
}

/// Builds a [RunCalendarEvent] for a group run card starting at its next `America/Chicago` slot.
RunCalendarEvent buildRunCalendarEvent({
  required String day,
  required String time,
  required String title,
  required String place,
  required String distance,
  required DateTime nowUtc,
  Duration duration = defaultRunDuration,
}) {
  final weekday = parseWeekday(day);
  final (hour, minute) = parseTwelveHourTime(time);
  final startUtc = nextChicagoOccurrenceUtc(
    weekday: weekday,
    hour: hour,
    minute: minute,
    nowUtc: nowUtc,
  );
  final endUtc = startUtc.add(duration);
  final slug = _slugify(title);
  final stamp = formatIcsUtc(startUtc);
  return RunCalendarEvent(
    title: '$title (Lakeside Run Club demo)',
    location: place,
    description:
        '$distance group run ($day $time CT). '
        'This is a Refuge demo with made-up data for Lakeside Run Club.',
    startUtc: startUtc,
    endUtc: endUtc,
    uid: '$slug-$stamp@runclub.demo.refugesite.com',
    filename: 'lakeside-$slug.ics',
  );
}

/// Formats a [DateTime] as an RFC 5545 / Google Calendar UTC timestamp (`YYYYMMDDTHHMMSSZ`).
String formatIcsUtc(DateTime utc) {
  final value = utc.toUtc();
  String two(int n) => n.toString().padLeft(2, '0');
  final four = value.year.toString().padLeft(4, '0');
  return '$four${two(value.month)}${two(value.day)}'
      'T${two(value.hour)}${two(value.minute)}${two(value.second)}Z';
}

/// Escapes RFC 5545 `TEXT` values (backslashes, semicolons, commas, and newlines).
String escapeIcsText(String value) => value
    .replaceAll('\r\n', '\n')
    .replaceAll('\r', '\n')
    .replaceAll('\\', r'\\')
    .replaceAll(';', r'\;')
    .replaceAll(',', r'\,')
    .replaceAll('\n', r'\n');

/// Folds a single iCalendar content line to at most 75 UTF-8 octets per RFC 5545 Section 3.1.
String foldIcsLine(String line) {
  if (utf8.encode(line).length <= 75) return line;
  final out = StringBuffer();
  var chunkBytes = 0;
  var limit = 75;
  for (final rune in line.runes) {
    final char = String.fromCharCode(rune);
    final charBytes = utf8.encode(char).length;
    if (chunkBytes + charBytes > limit) {
      out.write('\r\n ');
      chunkBytes = 0;
      limit = 74;
    }
    out.write(char);
    chunkBytes += charBytes;
  }
  return out.toString();
}

/// Generates an RFC 5545 `.ics` file for [event] using CRLF line endings.
String buildRunIcs(RunCalendarEvent event, {required DateTime dtStampUtc}) {
  final lines = [
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//Refuge//Lakeside Run Club Demo//EN',
    'CALSCALE:GREGORIAN',
    'METHOD:PUBLISH',
    'BEGIN:VEVENT',
    'UID:${event.uid}',
    'DTSTAMP:${formatIcsUtc(dtStampUtc)}',
    'DTSTART:${formatIcsUtc(event.startUtc)}',
    'DTEND:${formatIcsUtc(event.endUtc)}',
    'SUMMARY:${escapeIcsText(event.title)}',
    'LOCATION:${escapeIcsText(event.location)}',
    'DESCRIPTION:${escapeIcsText(event.description)}',
    'END:VEVENT',
    'END:VCALENDAR',
  ];
  return '${lines.map(foldIcsLine).join('\r\n')}\r\n';
}

/// Builds a Google Calendar template URL for [event] pinned to `America/Chicago`.
Uri buildGoogleCalendarUrl(RunCalendarEvent event) =>
    Uri.https('calendar.google.com', '/calendar/render', {
      'action': 'TEMPLATE',
      'text': event.title,
      'dates': '${formatIcsUtc(event.startUtc)}/${formatIcsUtc(event.endUtc)}',
      'details': event.description,
      'location': event.location,
      'ctz': 'America/Chicago',
    });

String _slugify(String raw) {
  final slug = raw
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return slug.isEmpty ? 'group-run' : slug;
}
