import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:football_owner/constants/app_constants.dart';
import 'package:football_owner/core/services/cache_service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../core/services/token_service.dart';
import '../model/booking_model.dart';

class BookingController extends GetxController {
  final TokenService tokenService = Get.find();

  // static const String baseUrl = 'https://amjadko.pythonanywhere.com';

  final isLoading = false.obs;
  final isCalculating = false.obs;
  final isSubmitting = false.obs;
  final error = ''.obs;

  final RxList<BookingModel> bookings = <BookingModel>[].obs;
  final Rxn<BookingModel> booking = Rxn<BookingModel>();

  // Available equipment for specific time slot (from availabil-equipment endpoint)
  final RxList<Map<String, dynamic>> availableEquipmentForSlot =
      <Map<String, dynamic>>[].obs;

  // statuses map (will be fetched once)
  final statuses = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchStatuses();
  }

  Future<void> fetchStatuses() async {
    try {
      final resp = await http.get(
        Uri.parse('$baseUrl/api/dashboard/booking/booking-status/'),
        headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
      );
      if (resp.statusCode == 200) {
        statuses.value = jsonDecode(resp.body);
      } else {
        Get.snackbar(
          'error'.tr,
          resp.body,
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
    }
  }

  /// Fetch available equipment for a specific time slot
  Future<void> fetchAvailableEquipmentForSlot({
    required String pitchId,
    required String date,
    required String startTime,
    required String endTime,
  }) async {
    try {
      isLoading.value = true;

      final uri = Uri.parse(
        '$baseUrl/api/dashboard/booking/availabil-equipment/',
      ).replace(
        queryParameters: {
          'pitch': pitchId,
          'date': date,
          'start_time': startTime,
          'end_time': endTime,
        },
      );

      final resp = await http.get(
        uri,
        headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
      );

      if (resp.statusCode == 200) {
        final List data = jsonDecode(resp.body);
        availableEquipmentForSlot.value = List<Map<String, dynamic>>.from(data);
      } else {
        availableEquipmentForSlot.clear();
      }
    } catch (e) {
      availableEquipmentForSlot.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// 1. list bookings by pitch + date
  Future<void> fetchByPitchAndDate({
    required String pitchId,
    required String date,
  }) async {
    try {
      isLoading.value = true;
      bookings.clear();

      final uri = Uri.parse(
        '$baseUrl/api/dashboard/booking/by-day-time-pitch',
      ).replace(queryParameters: {'pitch_id': pitchId, 'date': date});

      final resp = await http.get(
        uri,
        headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
      );

      if (resp.statusCode == 200) {
        final List data = jsonDecode(resp.body);
        bookings.value = data.map((e) => BookingModel.fromJson(e)).toList();
        final cache = Get.find<CacheService>();
        cache.saveBookings(pitchId, date, bookings.toList());
      } else {
        Get.snackbar(
          'error'.tr,
          resp.body,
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

  /// 2. list bookings by pitch + date + time range
  Future<void> fetchByPitchDateAndTime({
    required String pitchId,
    required String date,
    required String timeFrom,
    required String timeTo,
  }) async {
    try {
      isLoading.value = true;
      bookings.clear();

      final uri = Uri.parse(
        '$baseUrl/api/dashboard/booking/by-day-time-pitch/',
      ).replace(
        queryParameters: {
          'pitch_id': pitchId,
          'date': date,
          'time_from': timeFrom,
          'time_to': timeTo,
        },
      );

      final resp = await http.get(
        uri,
        headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
      );

      if (resp.statusCode == 200) {
        final List data = jsonDecode(resp.body);
        bookings.value = data.map((e) => BookingModel.fromJson(e)).toList();
      } else {
        Get.snackbar(
          'error'.tr,
          resp.body,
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

  /// 3. booking detail
  Future<void> fetchBookingDetail(String id) async {
    try {
      isLoading.value = true;
      final resp = await http.get(
        Uri.parse('$baseUrl/api/dashboard/booking/$id'),
        headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
      );
      if (resp.statusCode == 200) {
        booking.value = BookingModel.fromJson(jsonDecode(resp.body));
      } else {
        Get.snackbar(
          'error'.tr,
          resp.body,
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

  /// calculate price with equipment
  Future<double?> calculatePrice({
    required String pitchId,
    required String date,
    required String startTime,
    required String endTime,
    List<Map<String, dynamic>>? equipments,
  }) async {
    try {
      isCalculating.value = true;

      // ✅ FIX: explicitly typed as Map<String, dynamic> so List values are allowed
      final Map<String, dynamic> body = {
        'pitch': pitchId,
        'date': date,
        'start_time': startTime,
        'end_time': endTime,
      };

      if (equipments != null && equipments.isNotEmpty) {
        body['equipments'] = equipments;
      }

      final resp = await http.post(
        Uri.parse('$baseUrl/api/dashboard/booking/calculate-price/'),
        headers: {
          'Authorization': 'Bearer ${tokenService.accessToken}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      if (resp.statusCode == 200) {
        final Map m = jsonDecode(resp.body);
        final price =
            (m['price'] is num)
                ? (m['price'] as num).toDouble()
                : double.tryParse(m['price'].toString());
        return price;
      } else {
        Get.snackbar(
          'error'.tr,
          resp.body,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.85),
          colorText: Colors.white,
        );
        return null;
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.85),
        colorText: Colors.white,
      );
      return null;
    } finally {
      isCalculating.value = false;
    }
  }

  /// create booking with equipment
  Future<void> createBooking({
    required String pitchId,
    required String date,
    required String startTime,
    required String endTime,
    String? username,
    String? phone,
    String? noteOwner,
    required int? paymentStatus,

    required int bookingStatus,
    double? deposit,
    List<Map<String, dynamic>>? equipments,
  }) async {
    try {
      isSubmitting.value = true;

      // ✅ FIX: explicitly typed as Map<String, dynamic> so List/int/double values are allowed
      final Map<String, dynamic> body = {
        "pitch": pitchId,
        "date": date,
        "start_time": startTime,
        "end_time": endTime,
        "status": bookingStatus,
        "payment_status": paymentStatus,
        "note_owner": noteOwner ?? "",
      };

      if (username != null) body["username"] = username;
      if (phone != null) body["phone"] = phone;
      if (deposit != null) body["deposit"] = deposit;
      if (equipments != null && equipments.isNotEmpty) {
        body["equipments"] = equipments;
      }
      if (paymentStatus != null) body["payment_status"] = paymentStatus;
      if (deposit != null) body["deposit"] = deposit;

      final resp = await http.post(
        Uri.parse("$baseUrl/api/dashboard/booking/"),
        headers: {
          "Authorization": "Bearer ${tokenService.accessToken}",
          "Content-Type": "application/json",
        },
        body: jsonEncode(body),
      );

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        print(resp.body);
        HapticFeedback.mediumImpact();
        Get.snackbar(
          "success".tr,
          "booking_created_successfully".tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF00FF88).withOpacity(0.85),
          colorText: Colors.white,
          borderRadius: 12,
          margin: const EdgeInsets.all(16),
        );
      } else {
        Get.snackbar(
          "error".tr,
          resp.body.toString(),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.85),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar("error".tr, e.toString());
    } finally {
      isSubmitting.value = false;
    }
  }
}
