import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:football_owner/constants/app_constants.dart';
import 'package:football_owner/constants/app_constants.dart' as AppConstants;
import 'package:football_owner/core/services/notification_service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../core/services/token_service.dart';
import '../../home/view/home_page.dart';

class LoginController extends GetxController {
  final phone = ''.obs;
  final password = ''.obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final isSuccess = false.obs;

  final TokenService tokenService = Get.find();

  Future<void> login() async {
    if (phone.value.trim().length != 10) {
      errorMessage.value = 'phone_must_be_10_digits'.tr;
      return;
    }
    if (password.value.isEmpty) {
      errorMessage.value = 'required_field'.tr;
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await http
          .post(
            Uri.parse('${AppConstants.baseUrl}/api/login/manager/'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'phone': phone.value.trim(),
              'password': password.value,
            }),
          )
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () => throw TimeoutException('Connection timeout'),
          );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['access'] != null) {
        isSuccess.value = true;

        // ── Save tokens + role ────────────────────────────────────────────
        final int role = (data['role'] as num?)?.toInt() ?? 0; // ← NEW
        tokenService.setTokens(
          access: data['access'],
          refresh: data['refresh'],
          role: role, // ← NEW
        );
        if (Get.isRegistered<NotificationService>()) {
          // Fire-and-forget: don't block UI waiting for network
          unawaited(Get.find<NotificationService>().registerDeviceAfterLogin());
        }
        Get.offAll(() => const HomePage());
      } else {
        errorMessage.value = _extractApiError(data);
      }
    } on SocketException {
      errorMessage.value = 'no_connection'.tr;
    } on HttpException {
      errorMessage.value = 'connection_failed'.tr;
    } on TimeoutException {
      errorMessage.value = 'connection_timeout'.tr;
    } on FormatException {
      errorMessage.value = 'invalid_response'.tr;
    } catch (e) {
      errorMessage.value = 'error'.tr;
    } finally {
      isLoading.value = false;
    }
  }

  String _extractApiError(Map<String, dynamic> data) {
    if (data['error'] is List) {
      final errors = data['error'] as List;
      if (errors.isNotEmpty && errors.first is String) return errors.first;
    }
    if (data['error'] is String) return data['error'];
    final msg = data['detail'] ?? data['message'] ?? data['errors'];
    if (msg is String) return msg;
    if (msg is List && msg.isNotEmpty) return msg.first.toString();
    return 'invalid_credentials'.tr;
  }
}
