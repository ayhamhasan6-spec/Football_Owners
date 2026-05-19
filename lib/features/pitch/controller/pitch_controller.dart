import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:football_owner/constants/app_constants.dart';
import 'package:football_owner/constants/app_constants.dart' as AppConstants;
import 'package:football_owner/core/services/cache_service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../core/services/token_service.dart';
import '../model/pitch_model.dart';

class PitchController extends GetxController {
  final TokenService tokenService = Get.find();

  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final error = ''.obs;

  // ✅ NEW: Pitch types for dropdown
  final RxList<String> pitchTypes = <String>[].obs;
  final isLoadingTypes = false.obs;

  final RxList<PitchModel> pitches = <PitchModel>[].obs;
  final Rxn<PitchModel> pitch = Rxn<PitchModel>();

  // ── Fetch pitch types for dropdown ────────────────────────────────────────
  Future<void> fetchPitchTypes() async {
    try {
      isLoadingTypes.value = true;
      final response = await http
          .get(
            Uri.parse(
              '${AppConstants.baseUrl}/api/dashboard/manage/get-pitch-types',
            ),
            headers: {
              'Authorization': 'Bearer ${tokenService.accessToken}',
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        // Parse [{"name": "عشب طبيعي"}, ...] → ["عشب طبيعي", ...]
        pitchTypes.value =
            data
                .map(
                  (e) => (e['name'] ?? e['name_ar'] ?? e.toString()).toString(),
                )
                .toList();
      } else if (response.statusCode == 401) {
        Get.offAllNamed('/login');
      }
    } catch (e) {
      // Fallback to default Arabic types if API fails
      pitchTypes.value = ['عشب طبيعي', 'عشب صناعي', 'زفت', 'أرضي'];
    } finally {
      isLoadingTypes.value = false;
    }
  }

  // ── Fetch all pitches ─────────────────────────────────────────────────────
  Future<void> fetchPitches() async {
    try {
      isLoading.value = true;
      error.value = '';

      final response = await http
          .get(
            Uri.parse('${AppConstants.baseUrl}/api/dashboard/manage/pitches/'),
            headers: {
              'Authorization': 'Bearer ${tokenService.accessToken}',
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        pitches.value = data.map((e) => PitchModel.fromJson(e)).toList();
        final cache = Get.find<CacheService>();
        cache.savePitches(pitches.toList());
      } else if (response.statusCode == 401) {
        Get.offAllNamed('/login');
        error.value = 'session_expired'.tr;
        _showError('error'.tr, error.value);
      } else {
        final data = jsonDecode(response.body);
        error.value = _extractApiError(data);
        _showError('error'.tr, error.value);
      }
    } on SocketException {
      error.value = 'no_connection'.tr;
      _showError('error'.tr, 'no_connection'.tr);
    } on TimeoutException {
      error.value = 'connection_timeout'.tr;
      _showError('error'.tr, 'connection_timeout'.tr);
    } on HttpException {
      error.value = 'connection_failed'.tr;
      _showError('error'.tr, 'connection_failed'.tr);
    } catch (e) {
      error.value = 'error'.tr;
      _showError('error'.tr, 'error'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Fetch single pitch ────────────────────────────────────────────────────
  Future<void> fetchPitch(String id) async {
    try {
      isLoading.value = true;
      final response = await http
          .get(
            Uri.parse(
              '${AppConstants.baseUrl}/api/dashboard/manage/pitches/$id/',
            ),
            headers: {
              'Authorization': 'Bearer ${tokenService.accessToken}',
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        pitch.value = PitchModel.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 401) {
        Get.offAllNamed('/login');
        _showError('error'.tr, 'session_expired'.tr);
      } else {
        final data = jsonDecode(response.body);
        _showError('error'.tr, _extractApiError(data));
      }
    } on SocketException {
      _showError('error'.tr, 'no_connection'.tr);
    } on TimeoutException {
      _showError('error'.tr, 'connection_timeout'.tr);
    } catch (e) {
      _showError('error'.tr, 'error'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Create pitch ──────────────────────────────────────────────────────────
  Future<void> createPitch({
    required String name,
    File? imageFile,
    required String type,
    required String sizeHigh,
    required String sizeWidth,
    required String priceFirst,
    required String priceSecond,
    required String timeInterval,
  }) async {
    if (name.trim().isEmpty) {
      error.value = 'required_field'.tr;
      _showError('error'.tr, error.value);
      return;
    }
    if (imageFile == null || !imageFile.existsSync()) {
      error.value = 'image_required'.tr;
      _showError('error'.tr, error.value);
      return;
    }

    final formattedTime = _ensureTimeFormat(timeInterval);

    try {
      isSubmitting.value = true;
      error.value = '';

      final uri = Uri.parse(
        '${AppConstants.baseUrl}/api/dashboard/manage/pitches/',
      );
      final request = http.MultipartRequest('POST', uri);
      request.headers['Authorization'] = 'Bearer ${tokenService.accessToken}';

      request.fields['name'] = name;
      request.fields['type'] = type; // ✅ Now comes from dropdown selection
      request.fields['size_high'] = sizeHigh;
      request.fields['size_width'] = sizeWidth;
      request.fields['price_first'] = priceFirst;
      request.fields['price_second'] = priceSecond;
      request.fields['time_interval'] = formattedTime;

      final file = await http.MultipartFile.fromPath('image', imageFile.path);
      request.files.add(file);

      final streamedResp = await request.send().timeout(
        const Duration(seconds: 30),
      );
      final respBody = await streamedResp.stream.bytesToString();

      if (streamedResp.statusCode == 201 || streamedResp.statusCode == 200) {
        final cache = Get.find<CacheService>();
        cache.savePitches([]);

        _showSuccess('success'.tr, 'pitch_created'.tr);
        await fetchPitches();
        Get.back();
      } else if (streamedResp.statusCode == 401) {
        Get.offAllNamed('/login');
        _showError('error'.tr, 'session_expired'.tr);
      } else {
        final data = jsonDecode(respBody);
        error.value = _extractApiError(data);
        _showError('error'.tr, error.value);
      }
    } on SocketException {
      error.value = 'no_connection'.tr;
      _showError('error'.tr, error.value);
    } on TimeoutException {
      error.value = 'connection_timeout'.tr;
      _showError('error'.tr, error.value);
    } catch (e) {
      error.value = 'error'.tr;
      _showError('error'.tr, error.value);
    } finally {
      isSubmitting.value = false;
    }
  }

  // ── Update pitch ──────────────────────────────────────────────────────────
  Future<void> updatePitch({
    required String id,
    required String name,
    File? imageFile,
    required String type,
    required String sizeHigh,
    required String sizeWidth,
    required String priceFirst,
    required String priceSecond,
    required String timeInterval,
  }) async {
    if (name.trim().isEmpty) {
      error.value = 'required_field'.tr;
      _showError('error'.tr, error.value);
      return;
    }

    final formattedTime = _ensureTimeFormat(timeInterval);

    try {
      isSubmitting.value = true;
      error.value = '';

      final uri = Uri.parse(
        '${AppConstants.baseUrl}/api/dashboard/manage/pitches/$id/',
      );
      final request = http.MultipartRequest('PATCH', uri);
      request.headers['Authorization'] = 'Bearer ${tokenService.accessToken}';

      request.fields['name'] = name;
      request.fields['type'] = type;
      request.fields['size_high'] = sizeHigh;
      request.fields['size_width'] = sizeWidth;
      request.fields['price_first'] = priceFirst;
      request.fields['price_second'] = priceSecond;
      request.fields['time_interval'] = formattedTime;

      if (imageFile != null && imageFile.existsSync()) {
        final file = await http.MultipartFile.fromPath('image', imageFile.path);
        request.files.add(file);
      }

      final streamedResp = await request.send().timeout(
        const Duration(seconds: 30),
      );
      final respBody = await streamedResp.stream.bytesToString();

      if (streamedResp.statusCode == 200) {
        final cache = Get.find<CacheService>();
        cache.savePitches([]);

        _showSuccess('success'.tr, 'pitch_updated'.tr);
        await fetchPitches();
        Get.back();
      } else if (streamedResp.statusCode == 401) {
        Get.offAllNamed('/login');
        _showError('error'.tr, 'session_expired'.tr);
      } else {
        final data = jsonDecode(respBody);
        error.value = _extractApiError(data);
        _showError('error'.tr, error.value);
      }
    } on SocketException {
      error.value = 'no_connection'.tr;
      _showError('error'.tr, error.value);
    } on TimeoutException {
      error.value = 'connection_timeout'.tr;
      _showError('error'.tr, error.value);
    } catch (e) {
      error.value = 'error'.tr;
      _showError('error'.tr, error.value);
    } finally {
      isSubmitting.value = false;
    }
  }

  // ── Delete pitch ──────────────────────────────────────────────────────────
  // Future<void> deletePitch(String id) async {
  //   try {
  //     final response = await http
  //         .delete(
  //           Uri.parse(
  //             '${AppConstants.baseUrl}/api/dashboard/manage/pitches/$id/',
  //           ),
  //           headers: {
  //             'Authorization': 'Bearer ${tokenService.accessToken}',
  //             'Content-Type': 'application/json',
  //           },
  //         )
  //         .timeout(const Duration(seconds: 15));
  //     print(response);
  //     if (response.statusCode == 204 || response.statusCode == 200) {
  //       final cache = Get.find<CacheService>();
  //       cache.savePitches([]);

  //       _showWarn('delete'.tr, 'delete_success'.tr);
  //       await fetchPitches();
  //     } else if (response.statusCode == 401) {
  //       Get.offAllNamed('/login');
  //       _showError('error'.tr, 'session_expired'.tr);
  //     } else {
  //       final data = jsonDecode(response.body);
  //       _showError('error'.tr, _extractApiError(data));
  //     }
  //   } on SocketException {
  //     _showError('error'.tr, 'no_connection'.tr);
  //   } on TimeoutException {
  //     _showError('error'.tr, 'connection_timeout'.tr);
  //   } catch (e) {
  //     _showError('error'.tr, 'error'.tr);
  //   }
  // }

  // ── Delete pitch ──────────────────────────────────────────────────────────
  // ── Delete pitch ──────────────────────────────────────────────────────────
  Future<void> deletePitch(String id) async {
    try {
      isLoading.value = true;

      final response = await http
          .delete(
            Uri.parse(
              '${AppConstants.baseUrl}/api/dashboard/manage/pitches/$id/',
            ),
            headers: {
              'Authorization': 'Bearer ${tokenService.accessToken}',
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 15));

      print('🗑️ Delete Response: ${response.statusCode} - ${response.body}');

      // ✅ SUCCESS: 200 or 204
      if (response.statusCode == 204 || response.statusCode == 200) {
        final cache = Get.find<CacheService>();
        cache.savePitches([]);

        // Show success message
        _showWarn('delete'.tr, 'delete_success'.tr);

        // Refresh list
        await fetchPitches();

        // ✅ Return a flag so the UI knows to navigate back AFTER snackbar shows
        return;
      }
      // ✅ UNAUTHORIZED: 401
      else if (response.statusCode == 401) {
        Get.offAllNamed('/login');
        return;
      }
      // ✅ ERROR: Any other status → show API error message
      else {
        String errorMsg = 'delete_failed'.tr;

        try {
          if (response.body.isNotEmpty) {
            final data = jsonDecode(response.body);
            errorMsg = _extractApiError(
              data,
            ); // Always has "error" key per your API
          }
        } catch (e) {
          print('⚠️ JSON parse error: $e');
          if (response.body.isNotEmpty) {
            errorMsg = response.body;
          }
        }

        // Show the exact error from backend (Arabic included)
        _showError('error'.tr, errorMsg);
        return;
      }
    } on SocketException {
      _showError('error'.tr, 'no_connection'.tr);
    } on TimeoutException {
      _showError('error'.tr, 'connection_timeout'.tr);
    } catch (e) {
      print('❌ Unexpected delete error: $e');
      _showError('error'.tr, 'error'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Set active/inactive ───────────────────────────────────────────────────
  Future<void> setActive(String id, bool isActive) async {
    try {
      final response = await http
          .patch(
            Uri.parse(
              '${AppConstants.baseUrl}/api/dashboard/manage/pitches/$id/set-active/',
            ),
            headers: {
              'Authorization': 'Bearer ${tokenService.accessToken}',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'is_active': isActive}),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        _showSuccess(
          'success'.tr,
          isActive ? 'pitch_activated'.tr : 'pitch_deactivated'.tr,
        );
        await fetchPitches();
      } else if (response.statusCode == 401) {
        Get.offAllNamed('/login');
        _showError('error'.tr, 'session_expired'.tr);
      } else {
        final data = jsonDecode(response.body);
        _showError('error'.tr, _extractApiError(data));
      }
    } on SocketException {
      _showError('error'.tr, 'no_connection'.tr);
    } on TimeoutException {
      _showError('error'.tr, 'connection_timeout'.tr);
    } catch (e) {
      _showError('error'.tr, 'error'.tr);
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _ensureTimeFormat(String time) {
    if (time.split(':').length == 3) return time;
    if (time.split(':').length == 2) return '$time:00';
    return '00:00:00';
  }

  String _extractApiError(dynamic data) {
    if (data is Map<String, dynamic>) {
      if (data['error'] is List) {
        final errors = data['error'] as List;
        if (errors.isNotEmpty && errors.first is String) return errors.first;
      }
      if (data['error'] is String) return data['error'];

      for (final entry in data.entries) {
        if (entry.value is List && entry.value.isNotEmpty) {
          final first = entry.value.first;
          if (first is String) return first;
        }
        if (entry.value is String) return entry.value;
      }

      if (data['detail'] is String) return data['detail'];
      if (data['message'] is String) return data['message'];
    }
    return 'error'.tr;
  }

  void _showSuccess(String title, String msg) => Get.snackbar(
    title,
    msg,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: const Color(0xFF00FF88).withOpacity(0.9),
    colorText: const Color(0xFF050508),
    duration: const Duration(seconds: 3),
    margin: const EdgeInsets.all(16),
    borderRadius: 12,
  );

  void _showWarn(String title, String msg) => Get.snackbar(
    title,
    msg,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: const Color(0xFFFF9F43).withOpacity(0.9),
    colorText: const Color(0xFF050508),
    duration: const Duration(seconds: 3),
    margin: const EdgeInsets.all(16),
    borderRadius: 12,
  );

  void _showError(String title, String msg) => Get.snackbar(
    title,
    msg,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: const Color(0xFFFF6B6B).withOpacity(0.9),
    colorText: Colors.white,
    duration: const Duration(seconds: 4),
    margin: const EdgeInsets.all(16),
    borderRadius: 12,
  );
}
