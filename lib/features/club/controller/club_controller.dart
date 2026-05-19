// // import 'dart:convert';
// // import 'package:flutter/material.dart';
// // import 'package:football_owner/constants/app_constants.dart';
// // import 'package:get/get.dart';
// // import 'package:http/http.dart' as http;
// // import '../../../core/services/token_service.dart';
// // import '../model/club_model.dart';
// // import '../model/pricing_model.dart';

// // class ClubController extends GetxController {
// //   final TokenService tokenService = Get.find();

// //   final isLoading = true.obs;
// //   final isUpdating = false.obs;
// //   final error = ''.obs;
// //   final Rxn<ClubModel> club = Rxn<ClubModel>();

// //   // ── Exception Pricing ─────────────────────────────────────────────────────
// //   final weekdayPricings = <WeekdayPricing>[].obs;
// //   final datePricings = <DatePricing>[].obs;
// //   final isLoadingPricing = false.obs;
// //   final isDeletingId = ''.obs; // tracks which item is being deleted

// //   // static const baseUrl = 'https://amjadko.pythonanywhere.com';

// //   @override
// //   void onInit() {
// //     super.onInit();
// //     fetchClub();
// //     fetchWeekdayPricings();
// //     fetchDatePricings();
// //   }

// //   // ── Club ──────────────────────────────────────────────────────────────────

// //   Future<void> fetchClub() async {
// //     try {
// //       isLoading.value = true;
// //       final response = await http.get(
// //         Uri.parse('$baseUrl/api/dashboard/manage/manager-club/'),
// //         headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
// //       );
// //       if (response.statusCode == 200) {
// //         club.value = ClubModel.fromJson(jsonDecode(response.body));
// //       } else {
// //         error.value = response.body;
// //         _snackError('Error', response.body);
// //       }
// //     } catch (e) {
// //       error.value = e.toString();
// //       _snackError('Exception', e.toString());
// //     } finally {
// //       isLoading.value = false;
// //     }
// //   }

// //   Future<void> updateClub({
// //     required String address,
// //     required String openTime,
// //     required String closeTime,
// //     required Map<String, bool> workingDays,
// //     required bool flexibleReservation,
// //     required bool isActive,
// //   }) async {
// //     try {
// //       isUpdating.value = true;
// //       final request = http.MultipartRequest(
// //         'PATCH',
// //         Uri.parse('$baseUrl/api/dashboard/manage/manager-club/'),
// //       );
// //       request.headers['Authorization'] = 'Bearer ${tokenService.accessToken}';
// //       request.fields['address'] = address;
// //       request.fields['open_time'] = openTime;
// //       request.fields['close_time'] = closeTime;
// //       request.fields['working_days'] = jsonEncode(workingDays);
// //       request.fields['flexible_reservation'] = flexibleReservation.toString();
// //       request.fields['is_active'] = isActive.toString();

// //       final streamed = await request.send();
// //       final body = await streamed.stream.bytesToString();

// //       if (streamed.statusCode == 200) {
// //         _snackSuccess('Success', 'Club updated successfully');
// //         fetchClub();
// //       } else {
// //         _snackError('Update Failed', body);
// //       }
// //     } catch (e) {
// //       _snackError('Exception', e.toString());
// //     } finally {
// //       isUpdating.value = false;
// //     }
// //   }

// //   // ── Weekday Pricing ───────────────────────────────────────────────────────

// //   Future<void> fetchWeekdayPricings() async {
// //     try {
// //       isLoadingPricing.value = true;
// //       final response = await http.get(
// //         Uri.parse('$baseUrl/api/dashboard/manage/pricing/weekday/'),
// //         headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
// //       );
// //       if (response.statusCode == 200) {
// //         final List data = jsonDecode(response.body);
// //         weekdayPricings.value =
// //             data.map((j) => WeekdayPricing.fromJson(j)).toList();
// //       } else {
// //         _snackError('Error', response.body);
// //       }
// //     } catch (e) {
// //       _snackError('Exception', e.toString());
// //     } finally {
// //       isLoadingPricing.value = false;
// //     }
// //   }

// //   Future<bool> createWeekdayPricing({
// //     required int dayOfWeek,
// //     required String startTime,
// //     required String endTime,
// //     required double percent,
// //   }) async {
// //     try {
// //       isLoadingPricing.value = true;
// //       final response = await http.post(
// //         Uri.parse('$baseUrl/api/dashboard/manage/pricing/weekday/'),
// //         headers: {
// //           'Authorization': 'Bearer ${tokenService.accessToken}',
// //           'Content-Type': 'application/json',
// //         },
// //         body: jsonEncode({
// //           'day_of_week': dayOfWeek,
// //           'start_time': startTime,
// //           'end_time': endTime,
// //           'percent': percent,
// //         }),
// //       );
// //       if (response.statusCode == 201 || response.statusCode == 200) {
// //         weekdayPricings.add(WeekdayPricing.fromJson(jsonDecode(response.body)));
// //         _snackSuccess('Added', 'Weekday exception created');
// //         return true;
// //       } else {
// //         _snackError('Failed', response.body);
// //         return false;
// //       }
// //     } catch (e) {
// //       _snackError('Exception', e.toString());
// //       return false;
// //     } finally {
// //       isLoadingPricing.value = false;
// //     }
// //   }

// //   Future<void> deleteWeekdayPricing(String id) async {
// //     try {
// //       isDeletingId.value = id;
// //       final response = await http.delete(
// //         Uri.parse('$baseUrl/api/dashboard/manage/pricing/weekday/$id/'),
// //         headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
// //       );
// //       if (response.statusCode == 204 || response.statusCode == 200) {
// //         weekdayPricings.removeWhere((p) => p.id == id);
// //         _snackWarn('Deleted', 'Weekday exception removed');
// //       } else {
// //         _snackError('Failed', response.body);
// //       }
// //     } catch (e) {
// //       _snackError('Exception', e.toString());
// //     } finally {
// //       isDeletingId.value = '';
// //     }
// //   }

// //   // ── Date Pricing ──────────────────────────────────────────────────────────

// //   Future<void> fetchDatePricings() async {
// //     try {
// //       isLoadingPricing.value = true;
// //       final response = await http.get(
// //         Uri.parse('$baseUrl/api/dashboard/manage/pricing/date/'),
// //         headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
// //       );
// //       if (response.statusCode == 200) {
// //         final List data = jsonDecode(response.body);
// //         datePricings.value = data.map((j) => DatePricing.fromJson(j)).toList();
// //       } else {
// //         _snackError('Error', response.body);
// //       }
// //     } catch (e) {
// //       _snackError('Exception', e.toString());
// //     } finally {
// //       isLoadingPricing.value = false;
// //     }
// //   }

// //   Future<bool> createDatePricing({
// //     required String date,
// //     required String startTime,
// //     required String endTime,
// //     required double percent,
// //   }) async {
// //     try {
// //       isLoadingPricing.value = true;
// //       final response = await http.post(
// //         Uri.parse('$baseUrl/api/dashboard/manage/pricing/date/'),
// //         headers: {
// //           'Authorization': 'Bearer ${tokenService.accessToken}',
// //           'Content-Type': 'application/json',
// //         },
// //         body: jsonEncode({
// //           'date': date,
// //           'start_time': startTime,
// //           'end_time': endTime,
// //           'percent': percent,
// //         }),
// //       );
// //       if (response.statusCode == 201 || response.statusCode == 200) {
// //         datePricings.add(DatePricing.fromJson(jsonDecode(response.body)));
// //         _snackSuccess('Added', 'Date exception created');
// //         return true;
// //       } else {
// //         _snackError('Failed', response.body);
// //         return false;
// //       }
// //     } catch (e) {
// //       _snackError('Exception', e.toString());
// //       return false;
// //     } finally {
// //       isLoadingPricing.value = false;
// //     }
// //   }

// //   Future<void> deleteDatePricing(String id) async {
// //     try {
// //       isDeletingId.value = id;
// //       final response = await http.delete(
// //         Uri.parse('$baseUrl/api/dashboard/manage/pricing/date/$id/'),
// //         headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
// //       );
// //       if (response.statusCode == 204 || response.statusCode == 200) {
// //         datePricings.removeWhere((p) => p.id == id);
// //         _snackWarn('Deleted', 'Date exception removed');
// //       } else {
// //         _snackError('Failed', response.body);
// //       }
// //     } catch (e) {
// //       _snackError('Exception', e.toString());
// //     } finally {
// //       isDeletingId.value = '';
// //     }
// //   }

// //   // ── Snack helpers ─────────────────────────────────────────────────────────

// //   void _snackSuccess(String title, String msg) => Get.snackbar(
// //     title,
// //     msg,
// //     snackPosition: SnackPosition.BOTTOM,
// //     backgroundColor: Colors.green.withOpacity(0.85),
// //     colorText: Colors.white,
// //   );

// //   void _snackWarn(String title, String msg) => Get.snackbar(
// //     title,
// //     msg,
// //     snackPosition: SnackPosition.BOTTOM,
// //     backgroundColor: Colors.orange.withOpacity(0.85),
// //     colorText: Colors.white,
// //   );

// //   void _snackError(String title, String msg) => Get.snackbar(
// //     title,
// //     msg,
// //     snackPosition: SnackPosition.BOTTOM,
// //     backgroundColor: Colors.red.withOpacity(0.85),
// //     colorText: Colors.white,
// //   );
// // }

// import 'dart:convert';
// import 'dart:async';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:football_owner/constants/app_constants.dart';
// import 'package:football_owner/constants/app_constants.dart' as AppConstants;
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import '../../../core/services/token_service.dart';
// import '../model/club_model.dart';
// import '../model/pricing_model.dart';

// class ClubController extends GetxController {
//   final TokenService tokenService = Get.find();

//   final isLoading = true.obs;
//   final isUpdating = false.obs;
//   final error = ''.obs;
//   final Rxn<ClubModel> club = Rxn<ClubModel>();

//   // Exception Pricing
//   final weekdayPricings = <WeekdayPricing>[].obs;
//   final datePricings = <DatePricing>[].obs;
//   final isLoadingPricing = false.obs;
//   final isDeletingId = ''.obs;

//   @override
//   void onInit() {
//     super.onInit();
//     fetchClub();
//     fetchWeekdayPricings();
//     fetchDatePricings();
//   }

//   // ── Club ──────────────────────────────────────────────────────────────────

//   Future<void> fetchClub() async {
//     try {
//       isLoading.value = true;
//       error.value = '';

//       final response = await http
//           .get(
//             Uri.parse(
//               '${AppConstants.baseUrl}/api/dashboard/manage/manager-club/',
//             ),
//             headers: {
//               'Authorization': 'Bearer ${tokenService.accessToken}',
//               'Content-Type': 'application/json',
//             },
//           )
//           .timeout(const Duration(seconds: 15));

//       if (response.statusCode == 200) {
//         club.value = ClubModel.fromJson(jsonDecode(response.body));
//       } else {
//         final data = jsonDecode(response.body);
//         error.value = _extractApiError(data);
//         _snackError('error'.tr, error.value);
//       }
//     } on SocketException {
//       error.value = 'no_connection'.tr;
//       _snackError('error'.tr, 'no_connection'.tr);
//     } on TimeoutException {
//       error.value = 'connection_timeout'.tr;
//       _snackError('error'.tr, 'connection_timeout'.tr);
//     } on HttpException {
//       error.value = 'connection_failed'.tr;
//       _snackError('error'.tr, 'connection_failed'.tr);
//     } catch (e) {
//       error.value = 'error'.tr;
//       _snackError('error'.tr, 'error'.tr);
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Future<void> updateClub({
//     required String address,
//     required String openTime,
//     required String closeTime,
//     required Map<String, bool> workingDays,
//     required bool flexibleReservation,
//     required bool isActive,
//   }) async {
//     // Validation
//     if (address.trim().isEmpty) {
//       _snackError('error'.tr, 'address'.tr + ' ' + 'required_field'.tr);
//       return;
//     }

//     try {
//       isUpdating.value = true;
//       error.value = '';

//       final request = http.MultipartRequest(
//         'PATCH',
//         Uri.parse('${AppConstants.baseUrl}/api/dashboard/manage/manager-club/'),
//       );
//       request.headers['Authorization'] = 'Bearer ${tokenService.accessToken}';
//       request.fields['address'] = address;
//       request.fields['open_time'] = openTime;
//       request.fields['close_time'] = closeTime;
//       request.fields['working_days'] = jsonEncode(workingDays);
//       request.fields['flexible_reservation'] = flexibleReservation.toString();
//       request.fields['is_active'] = isActive.toString();

//       final streamed = await request.send().timeout(
//         const Duration(seconds: 30),
//       );
//       final body = await streamed.stream.bytesToString();

//       if (streamed.statusCode == 200) {
//         _snackSuccess('success'.tr, 'club_updated'.tr);
//         await fetchClub(); // Refresh data
//       } else {
//         final data = jsonDecode(body);
//         final errMsg = _extractApiError(data);
//         _snackError('error'.tr, errMsg);
//       }
//     } on SocketException {
//       _snackError('error'.tr, 'no_connection'.tr);
//     } on TimeoutException {
//       _snackError('error'.tr, 'connection_timeout'.tr);
//     } catch (e) {
//       _snackError('error'.tr, 'error'.tr);
//     } finally {
//       isUpdating.value = false;
//     }
//   }

//   // ── Weekday Pricing ───────────────────────────────────────────────────────

//   Future<void> fetchWeekdayPricings() async {
//     try {
//       isLoadingPricing.value = true;
//       final response = await http
//           .get(
//             Uri.parse(
//               '${AppConstants.baseUrl}/api/dashboard/manage/pricing/weekday/',
//             ),
//             headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
//           )
//           .timeout(const Duration(seconds: 15));

//       if (response.statusCode == 200) {
//         final List data = jsonDecode(response.body);
//         weekdayPricings.value =
//             data.map((j) => WeekdayPricing.fromJson(j)).toList();
//       }
//     } catch (_) {
//       // Silent fail - pricing is optional
//     } finally {
//       isLoadingPricing.value = false;
//     }
//   }

//   Future<bool> createWeekdayPricing({
//     required int dayOfWeek,
//     required String startTime,
//     required String endTime,
//     required double percent,
//   }) async {
//     try {
//       isLoadingPricing.value = true;
//       final response = await http
//           .post(
//             Uri.parse(
//               '${AppConstants.baseUrl}/api/dashboard/manage/pricing/weekday/',
//             ),
//             headers: {
//               'Authorization': 'Bearer ${tokenService.accessToken}',
//               'Content-Type': 'application/json',
//             },
//             body: jsonEncode({
//               'day_of_week': dayOfWeek,
//               'start_time': startTime,
//               'end_time': endTime,
//               'percent': percent,
//             }),
//           )
//           .timeout(const Duration(seconds: 15));

//       if (response.statusCode == 201 || response.statusCode == 200) {
//         weekdayPricings.add(WeekdayPricing.fromJson(jsonDecode(response.body)));
//         _snackSuccess('success'.tr, 'add_exception'.tr);
//         return true;
//       } else {
//         final data = jsonDecode(response.body);
//         _snackError('error'.tr, _extractApiError(data));
//         return false;
//       }
//     } catch (e) {
//       _snackError('error'.tr, 'error'.tr);
//       return false;
//     } finally {
//       isLoadingPricing.value = false;
//     }
//   }

//   Future<void> deleteWeekdayPricing(String id) async {
//     try {
//       isDeletingId.value = id;
//       final response = await http
//           .delete(
//             Uri.parse(
//               '${AppConstants.baseUrl}/api/dashboard/manage/pricing/weekday/$id/',
//             ),
//             headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
//           )
//           .timeout(const Duration(seconds: 15));

//       if (response.statusCode == 204 || response.statusCode == 200) {
//         weekdayPricings.removeWhere((p) => p.id == id);
//         _snackWarn('delete'.tr, 'delete_success'.tr);
//       } else {
//         final data = jsonDecode(response.body);
//         _snackError('error'.tr, _extractApiError(data));
//       }
//     } catch (e) {
//       _snackError('error'.tr, 'error'.tr);
//     } finally {
//       isDeletingId.value = '';
//     }
//   }

//   // ── Date Pricing ──────────────────────────────────────────────────────────

//   Future<void> fetchDatePricings() async {
//     try {
//       isLoadingPricing.value = true;
//       final response = await http
//           .get(
//             Uri.parse(
//               '${AppConstants.baseUrl}/api/dashboard/manage/pricing/date/',
//             ),
//             headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
//           )
//           .timeout(const Duration(seconds: 15));

//       if (response.statusCode == 200) {
//         final List data = jsonDecode(response.body);
//         datePricings.value = data.map((j) => DatePricing.fromJson(j)).toList();
//       }
//     } catch (_) {
//       // Silent fail
//     } finally {
//       isLoadingPricing.value = false;
//     }
//   }

//   Future<bool> createDatePricing({
//     required String date,
//     required String startTime,
//     required String endTime,
//     required double percent,
//   }) async {
//     try {
//       isLoadingPricing.value = true;
//       final response = await http
//           .post(
//             Uri.parse(
//               '${AppConstants.baseUrl}/api/dashboard/manage/pricing/date/',
//             ),
//             headers: {
//               'Authorization': 'Bearer ${tokenService.accessToken}',
//               'Content-Type': 'application/json',
//             },
//             body: jsonEncode({
//               'date': date,
//               'start_time': startTime,
//               'end_time': endTime,
//               'percent': percent,
//             }),
//           )
//           .timeout(const Duration(seconds: 15));

//       if (response.statusCode == 201 || response.statusCode == 200) {
//         datePricings.add(DatePricing.fromJson(jsonDecode(response.body)));
//         _snackSuccess('success'.tr, 'add_exception'.tr);
//         return true;
//       } else {
//         final data = jsonDecode(response.body);
//         _snackError('error'.tr, _extractApiError(data));
//         return false;
//       }
//     } catch (e) {
//       _snackError('error'.tr, 'error'.tr);
//       return false;
//     } finally {
//       isLoadingPricing.value = false;
//     }
//   }

//   Future<void> deleteDatePricing(String id) async {
//     try {
//       isDeletingId.value = id;
//       final response = await http
//           .delete(
//             Uri.parse(
//               '${AppConstants.baseUrl}/api/dashboard/manage/pricing/date/$id/',
//             ),
//             headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
//           )
//           .timeout(const Duration(seconds: 15));

//       if (response.statusCode == 204 || response.statusCode == 200) {
//         datePricings.removeWhere((p) => p.id == id);
//         _snackWarn('delete'.tr, 'delete_success'.tr);
//       } else {
//         final data = jsonDecode(response.body);
//         _snackError('error'.tr, _extractApiError(data));
//       }
//     } catch (e) {
//       _snackError('error'.tr, 'error'.tr);
//     } finally {
//       isDeletingId.value = '';
//     }
//   }

//   // ── Helpers ───────────────────────────────────────────────────────────────

//   // ✅ Extract error from API response (handles array format: {"error": ["msg"]})
//   String _extractApiError(Map<String, dynamic> data) {
//     if (data['error'] is List) {
//       final errors = data['error'] as List;
//       if (errors.isNotEmpty && errors.first is String) {
//         return errors.first; // Return exact Arabic message from backend
//       }
//     }
//     if (data['error'] is String) return data['error'];
//     if (data['detail'] is String) return data['detail'];
//     if (data['message'] is String) return data['message'];
//     return 'error'.tr;
//   }

//   void _snackSuccess(String title, String msg) => Get.snackbar(
//     title,
//     msg,
//     snackPosition: SnackPosition.BOTTOM,
//     backgroundColor: const Color(0xFF00FF88).withOpacity(0.9),
//     colorText: const Color(0xFF050508),
//     duration: const Duration(seconds: 3),
//     margin: const EdgeInsets.all(16),
//     borderRadius: 12,
//   );

//   void _snackWarn(String title, String msg) => Get.snackbar(
//     title,
//     msg,
//     snackPosition: SnackPosition.BOTTOM,
//     backgroundColor: const Color(0xFFFF9F43).withOpacity(0.9),
//     colorText: const Color(0xFF050508),
//     duration: const Duration(seconds: 3),
//     margin: const EdgeInsets.all(16),
//     borderRadius: 12,
//   );

//   void _snackError(String title, String msg) => Get.snackbar(
//     title,
//     msg,
//     snackPosition: SnackPosition.BOTTOM,
//     backgroundColor: const Color(0xFFFF6B6B).withOpacity(0.9),
//     colorText: Colors.white,
//     duration: const Duration(seconds: 4),
//     margin: const EdgeInsets.all(16),
//     borderRadius: 12,
//   );
// }

import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:football_owner/constants/app_constants.dart';
import 'package:football_owner/constants/app_constants.dart' as AppConstants;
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

  // Exception Pricing
  final weekdayPricings = <WeekdayPricing>[].obs;
  final datePricings = <DatePricing>[].obs;
  final isLoadingPricing = false.obs;
  final isDeletingId = ''.obs;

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
      error.value = '';

      final response = await http
          .get(
            Uri.parse(
              '${AppConstants.baseUrl}/api/dashboard/manage/manager-club/',
            ),
            headers: {
              'Authorization': 'Bearer ${tokenService.accessToken}',
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        club.value = ClubModel.fromJson(jsonDecode(response.body));
      } else {
        final data = jsonDecode(response.body);
        error.value = _extractApiError(data);
        _snackError('error'.tr, error.value);
      }
    } on SocketException {
      error.value = 'no_connection'.tr;
      _snackError('error'.tr, 'no_connection'.tr);
    } on TimeoutException {
      error.value = 'connection_timeout'.tr;
      _snackError('error'.tr, 'connection_timeout'.tr);
    } on HttpException {
      error.value = 'connection_failed'.tr;
      _snackError('error'.tr, 'connection_failed'.tr);
    } catch (e) {
      error.value = 'error'.tr;
      _snackError('error'.tr, 'error'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateClub({
    required String address,
    required String description, // ← NEW PARAMETER
    required String openTime,
    required String closeTime,
    required Map<String, bool> workingDays,
    required bool flexibleReservation,
    required bool isActive,
  }) async {
    // Validation
    if (address.trim().isEmpty) {
      _snackError('error'.tr, 'address'.tr + ' ' + 'required_field'.tr);
      return;
    }

    try {
      isUpdating.value = true;
      error.value = '';

      final request = http.MultipartRequest(
        'PATCH',
        Uri.parse('${AppConstants.baseUrl}/api/dashboard/manage/manager-club/'),
      );
      request.headers['Authorization'] = 'Bearer ${tokenService.accessToken}';

      request.fields['address'] = address;
      request.fields['description'] = description; // ← NEW FIELD
      request.fields['open_time'] = openTime;
      request.fields['close_time'] = closeTime;
      request.fields['working_days'] = jsonEncode(workingDays);
      request.fields['flexible_reservation'] = flexibleReservation.toString();
      request.fields['is_active'] = isActive.toString();

      final streamed = await request.send().timeout(
        const Duration(seconds: 30),
      );
      final body = await streamed.stream.bytesToString();

      if (streamed.statusCode == 200) {
        _snackSuccess('success'.tr, 'club_updated'.tr);
        await fetchClub(); // Refresh data
      } else {
        final data = jsonDecode(body);
        final errMsg = _extractApiError(data);
        _snackError('error'.tr, errMsg);
      }
    } on SocketException {
      _snackError('error'.tr, 'no_connection'.tr);
    } on TimeoutException {
      _snackError('error'.tr, 'connection_timeout'.tr);
    } catch (e) {
      _snackError('error'.tr, 'error'.tr);
    } finally {
      isUpdating.value = false;
    }
  }

  // ── Weekday Pricing ───────────────────────────────────────────────────────

  Future<void> fetchWeekdayPricings() async {
    try {
      isLoadingPricing.value = true;
      final response = await http
          .get(
            Uri.parse(
              '${AppConstants.baseUrl}/api/dashboard/manage/pricing/weekday/',
            ),
            headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        weekdayPricings.value =
            data.map((j) => WeekdayPricing.fromJson(j)).toList();
      }
    } catch (_) {
      // Silent fail - pricing is optional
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
      final response = await http
          .post(
            Uri.parse(
              '${AppConstants.baseUrl}/api/dashboard/manage/pricing/weekday/',
            ),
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
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 201 || response.statusCode == 200) {
        weekdayPricings.add(WeekdayPricing.fromJson(jsonDecode(response.body)));
        _snackSuccess('success'.tr, 'add_exception'.tr);
        return true;
      } else {
        final data = jsonDecode(response.body);
        _snackError('error'.tr, _extractApiError(data));
        return false;
      }
    } catch (e) {
      _snackError('error'.tr, 'error'.tr);
      return false;
    } finally {
      isLoadingPricing.value = false;
    }
  }

  Future<void> deleteWeekdayPricing(String id) async {
    try {
      isDeletingId.value = id;
      final response = await http
          .delete(
            Uri.parse(
              '${AppConstants.baseUrl}/api/dashboard/manage/pricing/weekday/$id/',
            ),
            headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 204 || response.statusCode == 200) {
        weekdayPricings.removeWhere((p) => p.id == id);
        _snackWarn('delete'.tr, 'delete_success'.tr);
      } else {
        final data = jsonDecode(response.body);
        _snackError('error'.tr, _extractApiError(data));
      }
    } catch (e) {
      _snackError('error'.tr, 'error'.tr);
    } finally {
      isDeletingId.value = '';
    }
  }

  // ── Date Pricing ──────────────────────────────────────────────────────────

  Future<void> fetchDatePricings() async {
    try {
      isLoadingPricing.value = true;
      final response = await http
          .get(
            Uri.parse(
              '${AppConstants.baseUrl}/api/dashboard/manage/pricing/date/',
            ),
            headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        datePricings.value = data.map((j) => DatePricing.fromJson(j)).toList();
      }
    } catch (_) {
      // Silent fail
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
      final response = await http
          .post(
            Uri.parse(
              '${AppConstants.baseUrl}/api/dashboard/manage/pricing/date/',
            ),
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
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 201 || response.statusCode == 200) {
        datePricings.add(DatePricing.fromJson(jsonDecode(response.body)));
        _snackSuccess('success'.tr, 'add_exception'.tr);
        return true;
      } else {
        final data = jsonDecode(response.body);
        _snackError('error'.tr, _extractApiError(data));
        return false;
      }
    } catch (e) {
      _snackError('error'.tr, 'error'.tr);
      return false;
    } finally {
      isLoadingPricing.value = false;
    }
  }

  Future<void> deleteDatePricing(String id) async {
    try {
      isDeletingId.value = id;
      final response = await http
          .delete(
            Uri.parse(
              '${AppConstants.baseUrl}/api/dashboard/manage/pricing/date/$id/',
            ),
            headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 204 || response.statusCode == 200) {
        datePricings.removeWhere((p) => p.id == id);
        _snackWarn('delete'.tr, 'delete_success'.tr);
      } else {
        final data = jsonDecode(response.body);
        _snackError('error'.tr, _extractApiError(data));
      }
    } catch (e) {
      _snackError('error'.tr, 'error'.tr);
    } finally {
      isDeletingId.value = '';
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _extractApiError(Map<String, dynamic> data) {
    if (data['error'] is List) {
      final errors = data['error'] as List;
      if (errors.isNotEmpty && errors.first is String) {
        return errors.first;
      }
    }
    if (data['error'] is String) return data['error'];
    if (data['detail'] is String) return data['detail'];
    if (data['message'] is String) return data['message'];
    return 'error'.tr;
  }

  void _snackSuccess(String title, String msg) => Get.snackbar(
    title,
    msg,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: const Color(0xFF00FF88).withOpacity(0.9),
    colorText: const Color(0xFF050508),
    duration: const Duration(seconds: 3),
    margin: const EdgeInsets.all(16),
    borderRadius: 12,
  );

  void _snackWarn(String title, String msg) => Get.snackbar(
    title,
    msg,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: const Color(0xFFFF9F43).withOpacity(0.9),
    colorText: const Color(0xFF050508),
    duration: const Duration(seconds: 3),
    margin: const EdgeInsets.all(16),
    borderRadius: 12,
  );

  void _snackError(String title, String msg) => Get.snackbar(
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
