import 'package:flutter_test/flutter_test.dart';
import 'package:smart_discipline/services/notification_helpers.dart';

void main() {
  test('normalizes local Indonesian mobile number', () {
    expect(whatsappNumber('0812-3456-7890'), '6281234567890');
  });
  test('normalizes explicitly international number', () {
    expect(whatsappNumber('+62 (812) 3456 7890'), '6281234567890');
    expect(whatsappNumber('+1 202 555 0123'), '12025550123');
  });
  test('accepts Indonesian international digits', () {
    expect(whatsappNumber('6281234567890'), '6281234567890');
  });
  test('rejects empty, malformed, ambiguous and overlong phone numbers', () {
    for (final value in ['', 'abc', '12345', '0812abc', '081234567890?text=x', '6281234567890123456']) {
      expect(whatsappNumber(value), isNull);
      expect(parentReminderUri(value), isNull);
    }
  });
  test('constructs HTTPS reminder with fixed generic message', () {
    final uri = parentReminderUri('081234567890')!;
    expect(uri.scheme, 'https');
    expect(uri.host, 'wa.me');
    expect(uri.path, '/6281234567890');
    expect(uri.queryParameters, {'text': parentReminderMessage});
  });
}
