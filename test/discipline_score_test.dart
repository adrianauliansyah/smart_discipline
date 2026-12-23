import 'package:flutter_test/flutter_test.dart';
import 'package:smart_discipline/services/discipline_score.dart';

void main() {
  Map<String,dynamic> report(String status,int points)=>{'status':status,'points':points};
  test('No reports means 100',()=>expect(DisciplineScore([]).score,100));
  test('Only completed reports count',()=>expect(DisciplineScore([report('proses',30),report('batal',60),report('selesai',10)]).score,90));
  test('Same report status recalculated rather than incrementally deducted',(){final rows=[report('selesai',10)];expect(DisciplineScore(rows).score,90);expect(DisciplineScore(rows).score,90);});
  test('Correction and cancellation restore score',(){expect(DisciplineScore([report('selesai',20)]).score,80);expect(DisciplineScore([report('selesai',5)]).score,95);expect(DisciplineScore([report('batal',5)]).score,100);});
  test('Score floor uses full sum and restores correctly after cancellation',(){final result=DisciplineScore([report('selesai',70),report('selesai',60)]);expect(result.score,0);expect(result.completedPoints,130);expect(DisciplineScore([report('batal',70),report('selesai',60)]).score,40);});
}
