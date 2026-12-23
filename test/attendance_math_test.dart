import 'package:flutter_test/flutter_test.dart';
import 'package:smart_discipline/services/attendance_math.dart';

void main() {
  test('No recorded days is not zero percent or perfect attendance', () {
    final result = AttendanceTotals([]);
    expect(result.total, 0);
    expect(result.percentage, isNull);
    expect(result.percent, 'Belum ada data');
  });
  test('Hadir divided by all four recorded statuses', () {
    final result = AttendanceTotals(['hadir', 'hadir', 'sakit', 'izin', 'alfa']);
    expect(result.total, 5);
    expect(result.counts, {'hadir': 2, 'sakit': 1, 'izin': 1, 'alfa': 1});
    expect(result.percentage, closeTo(0.4, 0.0001));
    expect(result.percent, '40,0%');
  });
  test('All hadir is 100 percent, no hadir with valid records is zero', () {
    expect(AttendanceTotals(['hadir']).percentage, 1);
    expect(AttendanceTotals(['sakit', 'izin', 'alfa']).percentage, 0);
  });
  test('Unknown statuses are not counted or converted to Alfa', () {
    final result = AttendanceTotals(['hadir', 'belum', null]);
    expect(result.total, 1);
    expect(result.counts['alfa'], 0);
  });
}
