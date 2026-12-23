// Score is derived from confirmed reports; students.score remains the immutable baseline.
class DisciplineScore {
  DisciplineScore(Iterable<Map<String, dynamic>> reports)
      : completedPoints = reports.fold<int>(0, (total, report) {
          final points = report['points'];
          return total + (report['status'] == 'selesai' && points is int && points >= 1 && points <= 100 ? points : 0);
        });
  final int completedPoints;
  int get score => completedPoints >= 100 ? 0 : 100 - completedPoints;
}
