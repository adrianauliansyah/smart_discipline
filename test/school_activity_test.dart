import 'package:flutter_test/flutter_test.dart';
import 'package:smart_discipline/services/school_activity.dart';

SchoolActivity event(String id, int day, {String category = 'Absensi', String actor = 'Guru A'}) =>
    SchoolActivity(id: id, category: category, actor: actor, target: 'Siswa A', detail: 'Catatan diperbarui', time: DateTime.utc(2026, 12, day));

void main() {
  test('latest first and deterministic tie order', () {
    expect(visibleSchoolActivities([event('b', 2), event('a', 2), event('c', 1)]).map((e) => e.id), ['a', 'b', 'c']);
  });
  test('category filter before limit', () {
    expect(visibleSchoolActivities([event('a', 1), event('b', 2, category: 'Prestasi')], category: 'Absensi', limit: 1).single.id, 'a');
  });
  test('case insensitive actor and target search', () {
    final rows = [event('a', 1), event('b', 2, actor: 'Guru B')];
    expect(visibleSchoolActivities(rows, search: ' GURU a ').single.id, 'a');
    expect(visibleSchoolActivities(rows, search: 'siswa A').length, 2);
  });
  test('maximum results and empty filter', () {
    final rows = List.generate(70, (i) => event('$i', 1));
    expect(visibleSchoolActivities(rows).length, 50);
    expect(visibleSchoolActivities(rows, limit: 0), isEmpty);
    expect(visibleSchoolActivities(rows, search: 'tidak ada'), isEmpty);
  });
  test('WIB format crosses UTC midnight', () {
    expect(schoolActivityTime(DateTime.utc(2026, 12, 22, 18, 5, 9)), '23/12/2026 01:05:09 WIB');
  });
}
