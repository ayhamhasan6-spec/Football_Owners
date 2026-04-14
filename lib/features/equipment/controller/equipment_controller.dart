import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:football_owner/constants/app_constants.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../core/services/token_service.dart';
import '../model/equipment_model.dart';

class EquipmentController extends GetxController {
  final TokenService tokenService = Get.find();

  // static const String baseUrl = 'https://amjadko.pythonanywhere.com';

  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final error = ''.obs;

  // All available equipment templates (from equipment-list)
  final RxList<EquipmentModel> availableTemplates = <EquipmentModel>[].obs;

  // Club's current equipment inventory
  final RxList<EquipmentModel> clubEquipment = <EquipmentModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchClubEquipment();
  }

  /// Fetch all available equipment templates (to add new ones)
  Future<void> fetchAvailableTemplates() async {
    try {
      isLoading.value = true;
      error.value = '';

      final resp = await http.get(
        Uri.parse('$baseUrl/api/dashboard/manage/equipment-list/'),
        headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
      );

      if (resp.statusCode == 200) {
        final List data = jsonDecode(resp.body);
        availableTemplates.value =
            data.map((e) => EquipmentModel.fromJson(e)).toList();
      } else {
        _showError(resp.body);
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch club's current equipment inventory
  Future<void> fetchClubEquipment() async {
    try {
      isLoading.value = true;
      error.value = '';

      final resp = await http.get(
        Uri.parse('$baseUrl/api/dashboard/manage/equipment/'),
        headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
      );

      if (resp.statusCode == 200) {
        final List data = jsonDecode(resp.body);
        clubEquipment.value =
            data.map((e) => EquipmentModel.fromJson(e)).toList();
      } else {
        _showError(resp.body);
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Add new equipment to club
  Future<bool> addEquipmentToClub({
    required String equipmentId,
    required int quantity,
    required double price,
  }) async {
    try {
      isSubmitting.value = true;

      final resp = await http.post(
        Uri.parse('$baseUrl/api/dashboard/manage/equipment/'),
        headers: {
          'Authorization': 'Bearer ${tokenService.accessToken}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'equipment_id': equipmentId,
          'quantity': quantity,
          'price': price,
        }),
      );

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        HapticFeedback.mediumImpact();
        Get.snackbar(
          'success'.tr,
          'equipment_added_success'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF00FF88).withOpacity(0.9),
          colorText: Colors.white,
          borderRadius: 12,
          margin: const EdgeInsets.all(16),
        );
        await fetchClubEquipment();
        return true;
      } else {
        _showError(resp.body);
        return false;
      }
    } catch (e) {
      _showError(e.toString());
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Update club equipment — API requires form-data for PATCH
  Future<bool> updateClubEquipment({
    required String clubEquipmentId,
    int? quantity,
    double? price,
    bool? isActive,
  }) async {
    try {
      isSubmitting.value = true;

      // PATCH /api/dashboard/manage/equipment/{{club_equipment_id}}/
      // API requires multipart/form-data (not JSON)
      final request = http.MultipartRequest(
        'PATCH',
        Uri.parse('$baseUrl/api/dashboard/manage/equipment/$clubEquipmentId/'),
      );
      request.headers['Authorization'] = 'Bearer ${tokenService.accessToken}';

      if (quantity != null) request.fields['quantity'] = quantity.toString();
      if (price != null) request.fields['price'] = price.toString();
      if (isActive != null) {
        request.fields['is_active'] = isActive.toString();
      }

      final streamed = await request.send();
      final resp = await http.Response.fromStream(streamed);

      if (resp.statusCode == 200) {
        HapticFeedback.mediumImpact();
        Get.snackbar(
          'success'.tr,
          'equipment_updated_success'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF00FF88).withOpacity(0.9),
          colorText: Colors.white,
          borderRadius: 12,
          margin: const EdgeInsets.all(16),
        );
        await fetchClubEquipment();
        return true;
      } else {
        _showError(resp.body);
        return false;
      }
    } catch (e) {
      _showError(e.toString());
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Delete/Soft delete club equipment
  Future<bool> deleteClubEquipment({
    required String clubEquipmentId,
    required int quantity,
  }) async {
    try {
      isSubmitting.value = true;

      final resp = await http.delete(
        Uri.parse('$baseUrl/api/dashboard/manage/equipment/$clubEquipmentId/'),
        headers: {
          'Authorization': 'Bearer ${tokenService.accessToken}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'quantity': quantity}),
      );

      if (resp.statusCode == 200) {
        HapticFeedback.mediumImpact();
        Get.snackbar(
          'success'.tr,
          'equipment_deleted_success'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF00FF88).withOpacity(0.9),
          colorText: Colors.white,
          borderRadius: 12,
          margin: const EdgeInsets.all(16),
        );
        await fetchClubEquipment();
        return true;
      } else {
        _showError(resp.body);
        return false;
      }
    } catch (e) {
      _showError(e.toString());
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  void _showError(String message) {
    HapticFeedback.heavyImpact();
    Get.snackbar(
      'error'.tr,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.withOpacity(0.9),
      colorText: Colors.white,
      borderRadius: 12,
      margin: const EdgeInsets.all(16),
      icon: const Icon(Icons.error_outline, color: Colors.white),
    );
  }
}
