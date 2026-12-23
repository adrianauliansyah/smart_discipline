/// Totals count recorded days only. Unknown statuses are never treated as Alfa.
class AttendanceTotals {
  AttendanceTotals(Iterable<Object?> statuses) {
    for (final status in statuses) {
      if (status is String && counts.containsKey(status)) {
        counts[status] = counts[status]! + 1;
      }
    }
  }

  final Map<String, int> counts = {'hadir': 0, 'sakit': 0, 'izin': 0, 'alfa': 0};
  int get total => counts.values.fold(0, (a, b) => a + b);
  double? get percentage => total == 0 ? null : counts['hadir']! / total;
  String get percent => percentage == null
      ? 'Belum ada data'
      : '${(percentage! * 100).toStringAsFixed(1).replaceAll('.', ',')}%';
}
