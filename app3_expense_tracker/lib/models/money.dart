/// All arithmetic stays in integer kobo, including for very large amounts.
final _hundred = BigInt.from(100);
final _amount = RegExp(
  r'^(?:[0-9]+|[0-9]{1,3}(?:,[0-9]{3})+)(?:\.[0-9]{1,2})?$',
);

BigInt? parseKobo(String raw) {
  final trimmed = raw.trim();
  final input = trimmed.startsWith('.') ? '0$trimmed' : trimmed;
  if (!_amount.hasMatch(input)) return null;
  final parts = input.replaceAll(',', '').split('.');
  final fraction = parts.length == 2 ? parts.last.padRight(2, '0') : '00';
  final kobo = BigInt.parse(parts.first + fraction, radix: 10);
  return kobo > BigInt.zero ? kobo : null;
}

String groupDigits(String digits) {
  final result = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) result.write(',');
    result.write(digits[i]);
  }
  return result.toString();
}

String naira(BigInt kobo) {
  final magnitude = kobo.abs();
  final whole = groupDigits((magnitude ~/ _hundred).toString());
  final fraction = (magnitude % _hundred).toString().padLeft(2, '0');
  final sign = kobo.isNegative ? '−' : '';
  return '$sign₦$whole.$fraction';
}
