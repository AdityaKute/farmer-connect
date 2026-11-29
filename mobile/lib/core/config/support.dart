// Single source of truth for Farmer Connect helpline phone constants.
// ignore: constant_identifier_names
const String SUPPORT_PHONE_E164 = '+919326385515';
// ignore: constant_identifier_names
const String SUPPORT_PHONE_DISPLAY = '+91 93263 85515';

String formatSupportPhoneDisplay({required bool isMarathi}) {
  if (!isMarathi) return SUPPORT_PHONE_DISPLAY;
  return SUPPORT_PHONE_DISPLAY.replaceAllMapped(
    RegExp(r'[0-9]'),
    (m) => String.fromCharCode(0x0966 + int.parse(m.group(0)!)),
  );
}
