import 'dart:io';
import 'package:dio/dio.dart';

/// Typed API error matching the shared Rust backend envelope `{code, message, fieldErrors}`.
class ApiError implements Exception {
  const ApiError({
    required this.code,
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
    this.reason,
    this.isOffline = false,
  });

  final String code;
  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;
  final String? reason;
  final bool isOffline;

  factory ApiError.fromDioException(DioException err) {
    final res = err.response;
    if (res == null) {
      final offline = err.type == DioExceptionType.connectionError ||
          err.type == DioExceptionType.connectionTimeout ||
          err.type == DioExceptionType.receiveTimeout ||
          err.error is SocketException;
      return ApiError(
        code: offline ? 'OFFLINE' : 'NETWORK_ERROR',
        message: offline
            ? 'No internet connection'
            : (err.message ?? 'Network request failed'),
        isOffline: offline,
      );
    }

    final data = res.data;
    if (data is Map<String, dynamic>) {
      final rawFields = data['fieldErrors'];
      final fieldMap = <String, String>{};
      if (rawFields is Map) {
        for (final entry in rawFields.entries) {
          fieldMap[entry.key.toString()] = entry.value.toString();
        }
      }
      final rawReason = data['reason'];
      return ApiError(
        code: (data['code'] ?? 'HTTP_${res.statusCode ?? 500}').toString(),
        message:
            (data['message'] ?? data['error'] ?? 'Request failed').toString(),
        statusCode: res.statusCode,
        fieldErrors: fieldMap,
        reason: rawReason is String && rawReason.trim().isNotEmpty
            ? rawReason.trim()
            : null,
      );
    }

    return ApiError(
      code: 'HTTP_${res.statusCode ?? 500}',
      message: res.statusMessage ?? 'Request failed',
      statusCode: res.statusCode,
    );
  }

  /// Resolves localized Marathi / English copy from shared error codes.
  /// Unknown codes return a translated generic message without leaking raw server strings.
  String localizedMessage({required bool isMarathi}) {
    if (isOffline) {
      return isMarathi
          ? 'इंटरनेट कनेक्शन उपलब्ध नाही. कृपया नेटवर्क तपासा.'
          : 'No internet connection. Please check your network.';
    }
    return switch (code) {
      'INVALID_OTP' => isMarathi
          ? 'चुकीचा ओटीपी. कृपया ६-अंकी ओटीपी तपासा.'
          : 'Invalid OTP code. Please verify and try again.',
      'ROLE_REMOVED' => isMarathi
          ? 'ही खाते श्रेणी आता समर्थित नाही.'
          : 'This account type is no longer supported.',
      'ACCOUNT_SUSPENDED' => isMarathi
          ? 'तुमचे खाते निलंबित केले आहे. कृपया सहाय्यक केंद्राशी संपर्क साधा.'
          : 'Your account has been suspended. Please contact support.',
      'RATE_LIMITED' => isMarathi
          ? 'बरेच प्रयत्न झाले आहेत. कृपया १ मिनिटानंतर पुन्हा प्रयत्न करा.'
          : 'Too many attempts. Please wait a minute and try again.',
      'WEB_ONLY_ADMIN' => isMarathi
          ? 'प्रशासन सेवा केवळ वेब पोर्टलवर उपलब्ध आहेत.'
          : 'Admin tools are available only on the Farmer Connect web portal.',
      'UNAUTHORIZED' || 'INVALID_REFRESH_TOKEN' => isMarathi
          ? 'तुमचे सत्र संपले आहे. कृपया पुन्हा लॉगिन करा.'
          : 'Your session has expired. Please sign in again.',
      'FORBIDDEN' => isMarathi
          ? 'या क्रियेसाठी तुम्हाला परवानगी नाही.'
          : 'You do not have permission for this action.',
      'NOT_FOUND' => isMarathi
          ? 'विनंती केलेली माहिती सापडली नाही.'
          : 'The requested record could not be found.',
      'WEATHER_NOT_CONFIGURED' || 'WEATHER_UPSTREAM_ERROR' => isMarathi
          ? 'हवामान सेवा सध्या उपलब्ध नाही.'
          : 'Weather service is not configured or temporarily unavailable.',
      'AI_NOT_CONFIGURED' || 'AI_UPSTREAM_ERROR' => isMarathi
          ? 'शेत AI सेवा अद्याप सर्व्हरवर सुरू केलेली नाही.'
          : 'Farm AI service is not configured or temporarily unavailable.',
      'PAYMENT_NOT_CONFIGURED' ||
      'PAYMENT_GATEWAY_ERROR' ||
      'INVALID_SIGNATURE' =>
        isMarathi
            ? 'ऑनलाइन पेमेंट गेटवे अद्याप सेट केलेले नाही किंवा उपलब्ध नाही.'
            : 'Payment gateway is not configured or rejected the request.',
      'POLL_CLOSED' => isMarathi
          ? 'हे मतदान आता बंद झाले आहे.'
          : 'This poll is already closed.',
      'ALREADY_VOTED' => isMarathi
          ? 'तुम्ही या मतदानात आधीच मत दिले आहे.'
          : 'You have already voted in this poll.',
      'VALIDATION_ERROR' => isMarathi
          ? 'कृपया माहिती अचूक तपासून पुन्हा प्रयत्न करा.'
          : 'Please verify your input details and try again.',
      'INTERNAL_ERROR' => isMarathi
          ? 'सर्व्हरवर तांत्रिक अडचण आली आहे. कृपया थोड्या वेळाने पुन्हा प्रयत्न करा.'
          : 'A server error occurred. Please try again shortly.',
      _ => isMarathi
          ? 'माहिती लोड करताना अडचण आली. कृपया पुन्हा प्रयत्न करा.'
          : 'Something went wrong. Please try again.',
    };
  }

  @override
  String toString() => 'ApiError($code): $message';
}
