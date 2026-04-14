import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:football_owner/constants/app_constants.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../core/services/token_service.dart';
import '../model/club_model.dart';
import '../model/pricing_model.dart';

class ClubController extends GetxController {
  final TokenService tokenService = Get.find();

  final isLoading = true.obs;
  final isUpdating = false.obs;
  final error = ''.obs;
  final Rxn<ClubModel> club = Rxn<ClubModel>();

  // ── Exception Pricing ─────────────────────────────────────────────────────
  final weekdayPricings = <WeekdayPricing>[].obs;
  final datePricings = <DatePricing>[].obs;
  final isLoadingPricing = false.obs;
  final isDeletingId = ''.obs; // tracks which item is being deleted

  // static const baseUrl = 'https://amjadko.pythonanywhere.com';

  @override
  void onInit() {
    super.onInit();
    fetchClub();
    fetchWeekdayPricings();
    fetchDatePricings();
  }

  // ── Club ──────────────────────────────────────────────────────────────────

  Future<void> fetchClub() async {
    try {
      isLoading.value = true;
      final response = await http.get(
        Uri.parse('$baseUrl/api/dashboard/manage/manager-club/'),
        headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
      );
      if (response.statusCode == 200) {
        club.value = ClubModel.fromJson(jsonDecode(response.body));
      } else {
        error.value = response.body;
        _snackError('Error', response.body);
      }
    } catch (e) {
      error.value = e.toString();
      _snackError('Exception', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateClub({
    required String address,
    required String openTime,
    required String closeTime,
    required Map<String, bool> workingDays,
    required bool flexibleReservation,
    required bool isActive,
  }) async {
    try {
      isUpdating.value = true;
      final request = http.MultipartRequest(
        'PATCH',
        Uri.parse('$baseUrl/api/dashboard/manage/manager-club/'),
      );
      request.headers['Authorization'] = 'Bearer ${tokenService.accessToken}';
      request.fields['address'] = address;
      request.fields['open_time'] = openTime;
      request.fields['close_time'] = closeTime;
      request.fields['working_days'] = jsonEncode(workingDays);
      request.fields['flexible_reservation'] = flexibleReservation.toString();
      request.fields['is_active'] = isActive.toString();

      final streamed = await request.send();
      final body = await streamed.stream.bytesToString();

      if (streamed.statusCode == 200) {
        _snackSuccess('Success', 'Club updated successfully');
        fetchClub();
      } else {
        _snackError('Update Failed', body);
      }
    } catch (e) {
      _snackError('Exception', e.toString());
    } finally {
      isUpdating.value = false;
    }
  }

  // ── Weekday Pricing ───────────────────────────────────────────────────────

  Future<void> fetchWeekdayPricings() async {
    try {
      isLoadingPricing.value = true;
      final response = await http.get(
        Uri.parse('$baseUrl/api/dashboard/manage/pricing/weekday/'),
        headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
      );
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        weekdayPricings.value =
            data.map((j) => WeekdayPricing.fromJson(j)).toList();
      } else {
        _snackError('Error', response.body);
      }
    } catch (e) {
      _snackError('Exception', e.toString());
    } finally {
      isLoadingPricing.value = false;
    }
  }

  Future<bool> createWeekdayPricing({
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    required double percent,
  }) async {
    try {
      isLoadingPricing.value = true;
      final response = await http.post(
        Uri.parse('$baseUrl/api/dashboard/manage/pricing/weekday/'),
        headers: {
          'Authorization': 'Bearer ${tokenService.accessToken}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'day_of_week': dayOfWeek,
          'start_time': startTime,
          'end_time': endTime,
          'percent': percent,
        }),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        weekdayPricings.add(WeekdayPricing.fromJson(jsonDecode(response.body)));
        _snackSuccess('Added', 'Weekday exception created');
        return true;
      } else {
        _snackError('Failed', response.body);
        return false;
      }
    } catch (e) {
      _snackError('Exception', e.toString());
      return false;
    } finally {
      isLoadingPricing.value = false;
    }
  }

  Future<void> deleteWeekdayPricing(String id) async {
    try {
      isDeletingId.value = id;
      final response = await http.delete(
        Uri.parse('$baseUrl/api/dashboard/manage/pricing/weekday/$id/'),
        headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
      );
      if (response.statusCode == 204 || response.statusCode == 200) {
        weekdayPricings.removeWhere((p) => p.id == id);
        _snackWarn('Deleted', 'Weekday exception removed');
      } else {
        _snackError('Failed', response.body);
      }
    } catch (e) {
      _snackError('Exception', e.toString());
    } finally {
      isDeletingId.value = '';
    }
  }

  // ── Date Pricing ──────────────────────────────────────────────────────────

  Future<void> fetchDatePricings() async {
    try {
      isLoadingPricing.value = true;
      final response = await http.get(
        Uri.parse('$baseUrl/api/dashboard/manage/pricing/date/'),
        headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
      );
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        datePricings.value = data.map((j) => DatePricing.fromJson(j)).toList();
      } else {
        _snackError('Error', response.body);
      }
    } catch (e) {
      _snackError('Exception', e.toString());
    } finally {
      isLoadingPricing.value = false;
    }
  }

  Future<bool> createDatePricing({
    required String date,
    required String startTime,
    required String endTime,
    required double percent,
  }) async {
    try {
      isLoadingPricing.value = true;
      final response = await http.post(
        Uri.parse('$baseUrl/api/dashboard/manage/pricing/date/'),
        headers: {
          'Authorization': 'Bearer ${tokenService.accessToken}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'date': date,
          'start_time': startTime,
          'end_time': endTime,
          'percent': percent,
        }),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        datePricings.add(DatePricing.fromJson(jsonDecode(response.body)));
        _snackSuccess('Added', 'Date exception created');
        return true;
      } else {
        _snackError('Failed', response.body);
        return false;
      }
    } catch (e) {
      _snackError('Exception', e.toString());
      return false;
    } finally {
      isLoadingPricing.value = false;
    }
  }

  Future<void> deleteDatePricing(String id) async {
    try {
      isDeletingId.value = id;
      final response = await http.delete(
        Uri.parse('$baseUrl/api/dashboard/manage/pricing/date/$id/'),
        headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
      );
      if (response.statusCode == 204 || response.statusCode == 200) {
        datePricings.removeWhere((p) => p.id == id);
        _snackWarn('Deleted', 'Date exception removed');
      } else {
        _snackError('Failed', response.body);
      }
    } catch (e) {
      _snackError('Exception', e.toString());
    } finally {
      isDeletingId.value = '';
    }
  }

  // ── Snack helpers ─────────────────────────────────────────────────────────

  void _snackSuccess(String title, String msg) => Get.snackbar(
    title,
    msg,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: Colors.green.withOpacity(0.85),
    colorText: Colors.white,
  );

  void _snackWarn(String title, String msg) => Get.snackbar(
    title,
    msg,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: Colors.orange.withOpacity(0.85),
    colorText: Colors.white,
  );

  void _snackError(String title, String msg) => Get.snackbar(
    title,
    msg,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: Colors.red.withOpacity(0.85),
    colorText: Colors.white,
  );
}
