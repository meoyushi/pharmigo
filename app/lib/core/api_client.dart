import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'config.dart';

/// Called when the API answers 401 (login missing or expired).
/// The auth controller sets this so the app signs out and returns to /login.
void Function()? onUnauthorized;

final apiClient = Dio(
  BaseOptions(
    baseUrl: Config.apiBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
  ),
)..interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (!Config.demoMode) {
          final token = await FirebaseAuth.instance.currentUser?.getIdToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }
        handler.next(options);
      },
      onError: (error, handler) {
        // 401 = not logged in / token expired → sign out.
        // 403 = logged in but not allowed → let the screen show `detail`.
        if (error.response?.statusCode == 401) onUnauthorized?.call();
        handler.next(error);
      },
    ),
  );

/// Reads FastAPI's `{"detail": "..."}` error body, with a fallback message.
String apiErrorMessage(Object error, {String fallback = 'Something went wrong.'}) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map && data['detail'] != null) return data['detail'].toString();
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'No internet connection. Check your network and try again.';
    }
  }
  return fallback;
}
