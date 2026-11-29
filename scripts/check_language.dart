import 'dart:convert';
import 'dart:io';

void main() {
  final root = File.fromUri(Platform.script).absolute.parent.parent;
  final l10nDir = Directory.fromUri(
    Uri.file(
      '${root.path}${Platform.pathSeparator}mobile${Platform.pathSeparator}lib${Platform.pathSeparator}core${Platform.pathSeparator}l10n',
    ),
  );
  final marathi = _readArb(
    File('${l10nDir.path}${Platform.pathSeparator}app_mr.arb'),
  );
  final english = _readArb(
    File('${l10nDir.path}${Platform.pathSeparator}app_en.arb'),
  );
  final errors = <String>[];
  final marathiKeys = _messageKeys(marathi);
  final englishKeys = _messageKeys(english);

  for (final key in marathiKeys.difference(englishKeys)) {
    errors.add('app_en.arb is missing "$key"');
  }
  for (final key in englishKeys.difference(marathiKeys)) {
    errors.add('app_mr.arb is missing "$key"');
  }

  for (final key in marathiKeys.intersection(englishKeys)) {
    final mr = marathi[key];
    final en = english[key];
    if (mr is String && _containsLatin(mr)) {
      errors.add('app_mr.arb "$key" contains non-allowlisted Latin text: $mr');
    }
    if (mr is String && _containsLatinDigits(mr)) {
      errors.add('app_mr.arb "$key" contains Latin digits: $mr');
    }
    if (en is String && RegExp(r'[\u0900-\u097F]').hasMatch(en)) {
      errors.add('app_en.arb "$key" contains Devanagari text: $en');
    }
  }

  if (errors.isNotEmpty) {
    stderr.writeln(errors.join('\n'));
    exitCode = 1;
    return;
  }

  stdout.writeln(
    'Language check passed: ${marathiKeys.length} matching Marathi/English messages.',
  );
}

Map<String, dynamic> _readArb(File file) {
  if (!file.existsSync()) {
    stderr.writeln('Missing localization file: ${file.path}');
    exit(2);
  }
  final decoded = jsonDecode(file.readAsStringSync());
  if (decoded is! Map<String, dynamic>) {
    stderr.writeln('Invalid ARB root object: ${file.path}');
    exit(2);
  }
  return decoded;
}

Set<String> _messageKeys(Map<String, dynamic> arb) =>
    arb.keys.where((key) => key != '@@locale' && !key.startsWith('@')).toSet();

bool _containsLatin(String value) {
  var remaining = value
      .replaceAll(RegExp(r'\{[^}]*\}'), '')
      .replaceAll(RegExp(r'https?://\S+'), '')
      .replaceAll(RegExp(r'[0-9]+([.,][0-9]+)?'), '');
  for (final token in const [
    'Farmer Connect',
    'SMS',
    'OTP',
    'APMC',
    'ID',
    'kg',
    '₹',
    '+91',
  ]) {
    remaining = remaining.replaceAll(token, '');
  }
  return RegExp(r'[A-Za-z]').hasMatch(remaining);
}

bool _containsLatinDigits(String value) {
  final remaining = value
      .replaceAll(RegExp(r'\{[^}]*\}'), '')
      .replaceAll('+91', '');
  return RegExp(r'[0-9]').hasMatch(remaining);
}
