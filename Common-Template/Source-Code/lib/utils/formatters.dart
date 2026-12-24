/// Formats a whole-rupee amount with thousands separators, e.g. `₹5,200`.
String formatRupees(int amount) {
  final sign = amount < 0 ? '−' : '';
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return '$sign₹$buffer';
}

/// Formats a transaction amount with a leading `+` or `−`, e.g. `+₹5,200`.
String formatSignedRupees(int amount, {required bool positive}) {
  return '${positive ? '+' : '−'}${formatRupees(amount)}';
}
