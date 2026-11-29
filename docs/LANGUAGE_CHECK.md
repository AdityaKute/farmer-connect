# Localization check status

The Flutter localization CI check runs with:

```powershell
dart scripts/check_language.dart
```

It verifies that Marathi and English ARB files have the same message keys, Marathi message values do not contain
non-allowlisted Latin text or Latin digits, and English message values do not contain Devanagari text. The check
passed for all 125 messages after regenerating Flutter localization code with `flutter gen-l10n`.

This is a partial gate for A1. Moving all user-facing Dart literals into ARB files, localizing dynamic numbers/dates,
and selecting language-specific server fields are still outstanding; those behaviors are not validated by this
script yet.
