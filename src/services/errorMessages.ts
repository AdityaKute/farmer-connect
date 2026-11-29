import type { Locale } from '../i18n/index.tsx'

export interface SharedApiErrorPayload {
  code?: string
  message?: string
  error?: string
  fieldErrors?: Record<string, string>
}

export function mapApiErrorMessage(
  code: string | undefined,
  _fallbackMessage: string,
  locale: Locale,
  isOffline = false,
): string {
  const mr = locale === 'mr'
  if (isOffline) {
    return mr
      ? 'इंटरनेट कनेक्शन उपलब्ध नाही. कृपया नेटवर्क तपासा.'
      : 'No internet connection. Please check your network.'
  }
  switch (code) {
    case 'INVALID_OTP':
      return mr
        ? 'चुकीचा ओटीपी. कृपया ६-अंकी ओटीपी तपासा.'
        : 'Invalid OTP code. Please verify and try again.'
    case 'ROLE_REMOVED':
      return mr
        ? 'ही खाते श्रेणी आता समर्थित नाही.'
        : 'This account type is no longer supported.'
    case 'ACCOUNT_SUSPENDED':
      return mr
        ? 'तुमचे खाते निलंबित केले आहे. कृपया प्रशासकाशी संपर्क साधा.'
        : 'Your account has been suspended. Please contact support.'
    case 'RATE_LIMITED':
      return mr
        ? 'बरेच प्रयत्न झाले आहेत. कृपया १ मिनिटानंतर पुन्हा प्रयत्न करा.'
        : 'Too many attempts. Please wait a minute and try again.'
    case 'VALIDATION_ERROR':
      return mr
        ? 'कृपया दिलेली माहिती तपासा आणि पुन्हा प्रयत्न करा.'
        : 'Please verify your input details and try again.'
    case 'NOT_FOUND':
      return mr
        ? 'विनंती केलेली माहिती सापडली नाही.'
        : 'The requested record could not be found.'
    case 'FORBIDDEN':
      return mr
        ? 'या क्रियेसाठी तुम्हाला परवानगी नाही.'
        : 'You do not have permission for this action.'
    case 'WEATHER_NOT_CONFIGURED':
    case 'WEATHER_UPSTREAM_ERROR':
      return mr
        ? 'हवामान सेवा सध्या उपलब्ध नाही.'
        : 'Weather service is not configured or temporarily unavailable.'
    case 'PAYMENT_NOT_CONFIGURED':
    case 'PAYMENT_GATEWAY_ERROR':
    case 'INVALID_SIGNATURE':
      return mr
        ? 'ऑनलाइन पेमेंट गेटवे अद्याप सेट केलेले नाही किंवा उपलब्ध नाही.'
        : 'Payment gateway is not configured or rejected the request.'
    case 'UNAUTHORIZED':
    case 'INVALID_REFRESH_TOKEN':
      return mr
        ? 'तुमचे सत्र संपले आहे. कृपया पुन्हा लॉगिन करा.'
        : 'Your session has expired. Please sign in again.'
    case 'AI_NOT_CONFIGURED':
    case 'AI_UPSTREAM_ERROR':
      return mr
        ? 'शेत AI सेवा अद्याप सर्व्हरवर सुरू केलेली नाही किंवा अनुपलब्ध आहे.'
        : 'Farm AI service is not configured or temporarily unavailable.'
    case 'POLL_CLOSED':
      return mr ? 'हे मतदान आता बंद झाले आहे.' : 'This poll is already closed.'
    case 'ALREADY_VOTED':
      return mr
        ? 'तुम्ही या मतदानात आधीच मत नोंदवले आहे.'
        : 'You have already voted in this poll.'
    case 'INTERNAL_ERROR':
      return mr
        ? 'सर्व्हरवर तांत्रिक अडचण आली आहे. कृपया थोड्या वेळाने पुन्हा प्रयत्न करा.'
        : 'A server error occurred. Please try again shortly.'
    default:
      return mr
        ? 'माहिती लोड करताना अडचण आली. कृपया पुन्हा प्रयत्न करा.'
        : 'Something went wrong. Please try again.'
  }
}
