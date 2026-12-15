import 'package:intl/intl.dart';

final _rupees = NumberFormat.decimalPattern('en_IN');

/// Formats integer paise as rupees with Indian grouping: 125000 → ₹1,250.00.
/// Money is always int paise in this app — never double.
String formatPaise(int paise) {
  final sign = paise < 0 ? '-' : '';
  final abs = paise.abs();
  final fraction = (abs % 100).toString().padLeft(2, '0');
  return '$sign₹${_rupees.format(abs ~/ 100)}.$fraction';
}

/// Parses what a person types in a ₹ field ("45", "45.5", "45.50") to paise.
/// Returns null for anything else (letters, 3 decimals, empty).
int? parseRupeesToPaise(String value) {
  final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(value.trim());
  if (match == null) return null;
  final rupees = int.parse(match.group(1)!);
  final fraction = int.parse((match.group(2) ?? '').padRight(2, '0'));
  return rupees * 100 + fraction;
}
