/// WhatsApp Click to Chat accepts digits in international format only.
/// A local Indonesian mobile number (08...) is converted to 628... .
String? whatsappNumber(String input) {
  var value = input.trim().replaceAll(RegExp(r'[\s().-]'), '');
  if (value.startsWith('+')) {
    value = value.substring(1);
  } else if (value.startsWith('08')) {
    value = '62${value.substring(1)}';
  } else if (!value.startsWith('62')) {
    return null;
  }
  return RegExp(r'^[1-9][0-9]{7,14}$').hasMatch(value) ? value : null;
}

const parentReminderMessage = 'Halo Bapak/Ibu Wali Murid. Ada informasi sekolah yang dapat Anda periksa melalui akun Smart Discipline. Silakan masuk ke aplikasi. Terima kasih.';

Uri? parentReminderUri(String input) {
  final number = whatsappNumber(input);
  if (number == null) return null;
  return Uri.https('wa.me', '/$number', {'text': parentReminderMessage});
}
