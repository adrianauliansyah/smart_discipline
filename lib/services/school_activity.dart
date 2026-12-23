/// A read-only view of a timestamped school record, not an immutable audit log.
class SchoolActivity {
  const SchoolActivity({
    required this.id,
    required this.category,
    required this.actor,
    required this.target,
    required this.detail,
    required this.time,
  });

  final String id, category, actor, target, detail;
  final DateTime time;
}

/// Filters the fetched records, then displays the newest matching entries.
List<SchoolActivity> visibleSchoolActivities(
  Iterable<SchoolActivity> records, {
  String category = '',
  String search = '',
  int limit = 50,
}) {
  if (limit <= 0) return [];
  final term = search.trim().toLowerCase();
  final result = records.where((record) {
    return (category.isEmpty || record.category == category) &&
        '${record.category} ${record.actor} ${record.target} ${record.detail}'
            .toLowerCase()
            .contains(term);
  }).toList()
    ..sort((a, b) {
      final timeOrder = b.time.compareTo(a.time);
      return timeOrder == 0 ? a.id.compareTo(b.id) : timeOrder;
    });
  return result.take(limit).toList();
}

String schoolActivityTime(DateTime time) {
  final wib = time.toUtc().add(const Duration(hours: 7));
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(wib.day)}/${two(wib.month)}/${wib.year} '
      '${two(wib.hour)}:${two(wib.minute)}:${two(wib.second)} WIB';
}
