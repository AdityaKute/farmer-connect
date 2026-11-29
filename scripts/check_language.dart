import 'dart:convert';
import 'dart:io';

void main() {
  final root = File.fromUri(Platform.script).absolute.parent.parent;
  final sep = Platform.pathSeparator;
  final mobileRoot = '${root.path}${sep}mobile';
  final l10nDir = Directory('$mobileRoot${sep}lib${sep}core${sep}l10n');

  final marathi = _readArb(File('${l10nDir.path}${sep}app_mr.arb'));
  final english = _readArb(File('${l10nDir.path}${sep}app_en.arb'));
  final errors = <String>[];

  final marathiKeys = _messageKeys(marathi);
  final englishKeys = _messageKeys(english);

  for (final key in marathiKeys.difference(englishKeys)) {
    errors.add('app_en.arb is missing "$key"');
  }
  for (final key in englishKeys.difference(marathiKeys)) {
    errors.add('app_mr.arb is missing "$key"');
  }

  final untranslatedFile = File(
    '$mobileRoot${sep}build${sep}untranslated_messages.txt',
  );
  if (untranslatedFile.existsSync()) {
    final content = untranslatedFile.readAsStringSync().trim();
    if (content.isNotEmpty && content != '{}') {
      errors.add('untranslated-messages-file is non-empty: $content');
    }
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

  final uiDirs = [
    Directory('$mobileRoot${sep}lib${sep}features'),
    Directory('$mobileRoot${sep}lib${sep}shared'),
  ];
  final hardTextRegex = RegExp(r"""Text\(\s*'([^']*)'\s*[,)]""");
  final hardLabelRegex = RegExp(r"""label:\s*'([^']*)'""");
  for (final dir in uiDirs) {
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync(recursive: true).whereType<File>()) {
      if (!entity.path.endsWith('.dart')) continue;
      final source = entity.readAsStringSync();
      for (final match in hardTextRegex.allMatches(source)) {
        errors.add('Hard-coded Text(...) in ${entity.path}: ${match.group(0)}');
      }
      for (final match in hardLabelRegex.allMatches(source)) {
        errors.add('Hard-coded label: ... in ${entity.path}: ${match.group(0)}');
      }
    }
  }

  if (errors.isNotEmpty) {
    stderr.writeln(errors.join('\n'));
    exitCode = 1;
    return;
  }

  stdout.writeln(
    'Language check passed: ${marathiKeys.length} matching Marathi/English messages and zero hardcoded UI text.',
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
