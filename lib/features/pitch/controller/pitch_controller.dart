import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:football_owner/constants/app_constants.dart';
import 'package:football_owner/core/services/cache_service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../core/services/token_service.dart';
import '../model/pitch_model.dart';

class PitchController extends GetxController {
  final TokenService tokenService = Get.find();

  // static const String baseUrl = 'https://amjadko.pythonanywhere.com';

  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final error = ''.obs;

  final RxList<PitchModel> pitches = <PitchModel>[].obs;
  final Rxn<PitchModel> pitch = Rxn<PitchModel>();

  /// Fetch all pitches
  Future<void> fetchPitches() async {
    try {
      isLoading.value = true;
      final response = await http.get(
        Uri.parse('$baseUrl/api/dashboard/manage/pitches/'),
        headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        pitches.value = data.map((e) => PitchModel.fromJson(e)).toList();
        final cache = Get.find<CacheService>();
        cache.savePitches(pitches.toList());
      } else {
        error.value = response.body;
        Get.snackbar(
          'error'.tr,
          response.body,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.85),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      error.value = e.toString();
      Get.snackbar(
        'error'.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.85),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch single pitch details
  Future<void> fetchPitch(String id) async {
    try {
      isLoading.value = true;
      final response = await http.get(
        Uri.parse('$baseUrl/api/dashboard/manage/pitches/$id/'),
        headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
      );

      if (response.statusCode == 200) {
        pitch.value = PitchModel.fromJson(jsonDecode(response.body));
      } else {
        Get.snackbar(
          'error'.tr,
          response.body,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.85),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.85),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Create pitch (imageFile optional)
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
    try {
      isSubmitting.value = true;
      final uri = Uri.parse('$baseUrl/api/dashboard/manage/pitches/');
      final request = http.MultipartRequest('POST', uri);
      request.headers['Authorization'] = 'Bearer ${tokenService.accessToken}';

      request.fields['name'] = name;
      request.fields['type'] = type;
      request.fields['size_high'] = sizeHigh;
      request.fields['size_width'] = sizeWidth;
      request.fields['price_first'] = priceFirst;
      request.fields['price_second'] = priceSecond;
      request.fields['time_interval'] = timeInterval;

      if (imageFile != null && imageFile.existsSync()) {
        final file = await http.MultipartFile.fromPath('image', imageFile.path);
        request.files.add(file);
      }

      final streamedResp = await request.send();
      final respBody = await streamedResp.stream.bytesToString();

      if (streamedResp.statusCode == 201 || streamedResp.statusCode == 200) {
        Get.snackbar(
          'success'.tr,
          respBody,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.85),
          colorText: Colors.white,
        );
        await fetchPitches();
        Get.back(); // close form
      } else {
        Get.snackbar(
          'error'.tr,
          respBody,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.85),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'exception'.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.85),
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Update pitch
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
    try {
      isSubmitting.value = true;
      final uri = Uri.parse('$baseUrl/api/dashboard/manage/pitches/$id/');
      final request = http.MultipartRequest('PATCH', uri);
      request.headers['Authorization'] = 'Bearer ${tokenService.accessToken}';

      request.fields['name'] = name;
      request.fields['type'] = type;
      request.fields['size_high'] = sizeHigh;
      request.fields['size_width'] = sizeWidth;
      request.fields['price_first'] = priceFirst;
      request.fields['price_second'] = priceSecond;
      request.fields['time_interval'] = timeInterval;

      if (imageFile != null && imageFile.existsSync()) {
        final file = await http.MultipartFile.fromPath('image', imageFile.path);
        request.files.add(file);
      }

      final streamedResp = await request.send();
      final respBody = await streamedResp.stream.bytesToString();

      if (streamedResp.statusCode == 200) {
        Get.snackbar(
          'success'.tr,
          respBody,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.85),
          colorText: Colors.white,
        );
        await fetchPitches();
        Get.back();
      } else {
        Get.snackbar(
          'error'.tr,
          respBody,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.85),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'exception'.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.85),
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Delete pitch
  Future<void> deletePitch(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/dashboard/manage/pitches/$id/'),
        headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        Get.snackbar(
          'success'.tr,
          'delete_success'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.85),
          colorText: Colors.white,
        );
        await fetchPitches();
        Get.back();
      } else {
        Get.snackbar(
          'error'.tr,
          response.body,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.85),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'exception'.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.85),
        colorText: Colors.white,
      );
    }
  }

  /// Set active / inactive
  Future<void> setActive(String id, bool isActive) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/api/dashboard/manage/pitches/$id/set-active/'),
        headers: {
          'Authorization': 'Bearer ${tokenService.accessToken}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'is_active': isActive}),
      );

      if (response.statusCode == 200) {
        Get.snackbar(
          'success'.tr,
          response.body,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.85),
          colorText: Colors.white,
        );
        await fetchPitches();
      } else {
        Get.snackbar(
          'error'.tr,
          response.body,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.85),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'exception'.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.85),
        colorText: Colors.white,
      );
    }
  }
}
