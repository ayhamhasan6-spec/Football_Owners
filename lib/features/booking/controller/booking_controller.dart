import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:football_owner/constants/app_constants.dart' as AppConstants;
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import 'package:football_owner/constants/app_constants.dart';
import 'package:football_owner/core/services/cache_service.dart';
import '../../../core/services/token_service.dart';
import '../model/booking_model.dart';

class BookingController extends GetxController {
  final TokenService tokenService = Get.find();

  final isLoading = false.obs;
  final isCalculating = false.obs;
  final isSubmitting = false.obs;
  final isConvertingStatus = false.obs;
  final error = ''.obs;

  final RxList<BookingModel> bookings = <BookingModel>[].obs;
  final Rxn<BookingModel> booking = Rxn<BookingModel>();

  final RxList<Map<String, dynamic>> availableEquipmentForSlot =
      <Map<String, dynamic>>[].obs;

  final statusTransitions = <String, List<List<dynamic>>>{}.obs;
  final statuses = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchStatuses();
    fetchStatusTransitions();
  }

  String _flattenError(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is num || value is bool) return value.toString();
    if (value is List) {
      final parts =
          value.map(_flattenError).where((e) => e.trim().isNotEmpty).toList();
      return parts.join('\n');
    }
    if (value is Map) {
      final parts = <String>[];
      value.forEach((key, val) {
        final flattened = _flattenError(val);
        if (flattened.trim().isNotEmpty) {
          parts.add('$key: $flattened');
        }
      });
      return parts.join('\n');
    }
    return value.toString();
  }

  String _extractApiError(dynamic response) {
    try {
      if (response is http.Response) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) {
          if (decoded.containsKey('error')) {
            final err = decoded['error'];
            final msg = _flattenError(err);
            if (msg.trim().isNotEmpty) return msg;
          }
          if (decoded.containsKey('detail')) {
            final detail = _flattenError(decoded['detail']);
            if (detail.trim().isNotEmpty) return detail;
          }
        }
      }
    } catch (_) {}
    return 'unknown_error'.tr;
  }

  void _handleAuthError() {
    tokenService.logout();
    Get.offAllNamed('/login');
  }

  void _showError(String message) {
    error.value = message;
    Get.snackbar(
      'error'.tr,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFFF6B6B).withOpacity(0.9),
      colorText: Colors.white,
      borderRadius: 14,
      margin: const EdgeInsets.all(16),
    );
  }

  void _showSuccess(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF00FF88).withOpacity(0.85),
      colorText: Colors.white,
      borderRadius: 12,
      margin: const EdgeInsets.all(16),
    );
  }

  Future<void> fetchStatusTransitions() async {
    try {
      final resp = await http
          .get(
            Uri.parse(
              '${AppConstants.baseUrl}/api/dashboard/booking/show-convert-booking-status/',
            ),
            headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
          )
          .timeout(const Duration(seconds: 15));

      if (resp.statusCode == 401) {
        _handleAuthError();
        return;
      }

      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body);
        if (decoded is Map<String, dynamic>) {
          statusTransitions.value = decoded.map((key, value) {
            if (value is List) {
              return MapEntry(
                key,
                List<List<dynamic>>.from(
                  value.map((item) => List<dynamic>.from(item)),
                ),
              );
            }
            return MapEntry(key, <List<dynamic>>[]);
          });
        }
      } else {
        _showError(_extractApiError(resp));
      }
    } on TimeoutException {
      _showError('request_timeout'.tr);
    } catch (_) {
      _showError('network_error'.tr);
    }
  }

  static const Map<String, String> _statusKeyMap = {
    // Arabic with spaces -> API key (underscores)
    'بانتظار تأكيد النادي': 'بانتظار_تأكيد_النادي',
    'معلق': 'بانتظار_تأكيد_النادي',
    'PENDING_MANAGER': 'بانتظار_تأكيد_النادي',

    'مكتمل': 'مكتمل',
    'مؤكد': 'مكتمل',
    'COMPLETED': 'مكتمل',

    'بانتظار تكملة الدفع': 'بانتظار_تكملة_الدفع',
    'بانتظار الدفع': 'بانتظار_تكملة_الدفع',
    'PENDING_PAY': 'بانتظار_تكملة_الدفع',

    'فترة مغلقة': 'فترة_مغلقة',
    'مغلق': 'فترة_مغلقة',
    'CLOSED': 'فترة_مغلقة',

    // Target statuses (edge-case fallbacks)
    'مرفوض': 'مرفوض',
    'REJECT': 'مرفوض',
    'ملغى': 'ملغى',
    'ملغي': 'ملغى',
    'CANCELED': 'ملغى',
    'مشكلة': 'مشكلة',
    'DISPUTED': 'مشكلة',
    'متغيب': 'متغيب',
    'NO_SHOW': 'متغيب',
    'وقت مقترح جديد': 'وقت_مقترح_جديد',
    'PENDING_PLAYER': 'وقت_مقترح_جديد',
    'انتظار اللاعب': 'وقت_مقترح_جديد',
  };

  List<Map<String, dynamic>> getTransitionsForStatus(String currentStatus) {
    if (currentStatus.isEmpty) return [];

    final trimmed = currentStatus.trim();

    // 1. Exact match (API keys use underscores)
    var transitions = statusTransitions[trimmed];

    // 2. Normalize spaces to underscores
    if (transitions == null || transitions.isEmpty) {
      final normalized = trimmed.replaceAll(' ', '_');
      transitions = statusTransitions[normalized];
    }

    // 3. Fallback to manual mapping
    if (transitions == null || transitions.isEmpty) {
      final normalized = trimmed.replaceAll(' ', '_');
      final mappedKey = _statusKeyMap[trimmed] ?? _statusKeyMap[normalized];
      if (mappedKey != null) {
        transitions = statusTransitions[mappedKey];
      }
    }

    final list = transitions ?? <List<dynamic>>[];
    return list.map((t) {
      return {
        'label': t[0].toString(),
        'value': t[1] is int ? t[1] : int.tryParse(t[1].toString()) ?? 0,
      };
    }).toList();
  }

  Future<bool> convertToPendingPlayer({
    required String bookingId,
    required String newDate,
    required String newStartTime,
    required String newEndTime,
  }) async {
    try {
      isConvertingStatus.value = true;

      final body = {
        'new_date': newDate,
        'new_start_time': newStartTime,
        'new_end_time': newEndTime,
      };

      final resp = await http
          .patch(
            Uri.parse(
              '${AppConstants.baseUrl}/api/dashboard/booking/$bookingId/convert-to-pending-player/',
            ),
            headers: {
              'Authorization': 'Bearer ${tokenService.accessToken}',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      if (resp.statusCode == 401) {
        _handleAuthError();
        return false;
      }

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        HapticFeedback.mediumImpact();
        _showSuccess('success'.tr, 'status_updated'.tr);
        await fetchBookingDetail(bookingId);
        return true;
      } else {
        _showError(_extractApiError(resp));
        return false;
      }
    } on TimeoutException {
      _showError('request_timeout'.tr);
      return false;
    } catch (_) {
      _showError('network_error'.tr);
      return false;
    } finally {
      isConvertingStatus.value = false;
    }
  }

  Future<bool> convertBookingStatus({
    required String bookingId,
    required int status,
  }) async {
    try {
      isConvertingStatus.value = true;

      final body = {'status': status};

      final resp = await http
          .patch(
            Uri.parse(
              '${AppConstants.baseUrl}/api/dashboard/booking/$bookingId/convert-booking/',
            ),
            headers: {
              'Authorization': 'Bearer ${tokenService.accessToken}',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      if (resp.statusCode == 401) {
        _handleAuthError();
        return false;
      }

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        HapticFeedback.mediumImpact();
        _showSuccess('success'.tr, 'status_updated'.tr);
        await fetchBookingDetail(bookingId);
        return true;
      } else {
        _showError(_extractApiError(resp));
        return false;
      }
    } on TimeoutException {
      _showError('request_timeout'.tr);
      return false;
    } catch (_) {
      _showError('network_error'.tr);
      return false;
    } finally {
      isConvertingStatus.value = false;
    }
  }

  Future<void> fetchStatuses() async {
    try {
      final resp = await http
          .get(
            Uri.parse(
              '${AppConstants.baseUrl}/api/dashboard/booking/booking-status/',
            ),
            headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
          )
          .timeout(const Duration(seconds: 15));

      if (resp.statusCode == 401) {
        _handleAuthError();
        return;
      }

      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body);
        if (decoded is Map<String, dynamic>) {
          statuses.value = decoded;
        }
      } else {
        _showError(_extractApiError(resp));
      }
    } on TimeoutException {
      _showError('request_timeout'.tr);
    } catch (_) {
      _showError('network_error'.tr);
    }
  }

  Future<void> fetchByPitchAndDateChar({
    required String pitchId,
    required String date,
  }) async {
    try {
      isLoading.value = true;
      bookings.clear();

      final uri = Uri.parse(
        '${AppConstants.baseUrl}/api/dashboard/booking/by-day-time-pitch-char',
      ).replace(queryParameters: {'pitch_id': pitchId, 'date': date});

      final resp = await http
          .get(
            uri,
            headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
          )
          .timeout(const Duration(seconds: 15));

      if (resp.statusCode == 401) {
        _handleAuthError();
        return;
      }

      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body);
        if (decoded is List) {
          bookings.value =
              decoded.map((e) => BookingModel.fromJson(e)).toList();
          final cache = Get.find<CacheService>();
          cache.saveBookings(pitchId, date, bookings.toList());
        }
      } else {
        _showError(_extractApiError(resp));
      }
    } on TimeoutException {
      _showError('request_timeout'.tr);
    } catch (_) {
      _showError('network_error'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchAvailableEquipmentForSlot({
    required String pitchId,
    required String date,
    required String startTime,
    required String endTime,
  }) async {
    try {
      isLoading.value = true;

      final uri = Uri.parse(
        '${AppConstants.baseUrl}/api/dashboard/booking/availabil-equipment/',
      ).replace(
        queryParameters: {
          'date': date,
          'start_time': startTime,
          'end_time': endTime,
        },
      );

      final resp = await http
          .get(
            uri,
            headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
          )
          .timeout(const Duration(seconds: 15));

      if (resp.statusCode == 401) {
        _handleAuthError();
        return;
      }

      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body);
        if (decoded is List) {
          availableEquipmentForSlot.value = List<Map<String, dynamic>>.from(
            decoded,
          );
        } else {
          availableEquipmentForSlot.clear();
        }
      } else {
        availableEquipmentForSlot.clear();
        _showError(_extractApiError(resp));
      }
    } on TimeoutException {
      _showError('request_timeout'.tr);
    } catch (_) {
      availableEquipmentForSlot.clear();
      _showError('network_error'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchByPitchAndDate({
    required String pitchId,
    required String date,
  }) async {
    try {
      isLoading.value = true;
      bookings.clear();

      final uri = Uri.parse(
        '${AppConstants.baseUrl}/api/dashboard/booking/by-day-time-pitch',
      ).replace(queryParameters: {'pitch_id': pitchId, 'date': date});

      final resp = await http
          .get(
            uri,
            headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
          )
          .timeout(const Duration(seconds: 15));

      if (resp.statusCode == 401) {
        _handleAuthError();
        return;
      }

      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body);
        if (decoded is List) {
          bookings.value =
              decoded.map((e) => BookingModel.fromJson(e)).toList();
          final cache = Get.find<CacheService>();
          cache.saveBookings(pitchId, date, bookings.toList());
        }
      } else {
        _showError(_extractApiError(resp));
      }
    } on TimeoutException {
      _showError('request_timeout'.tr);
    } catch (_) {
      _showError('network_error'.tr);
    } finally {
      isLoading.value = false;
    }
  }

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
        '${AppConstants.baseUrl}/api/dashboard/booking/by-day-time-pitch/',
      ).replace(
        queryParameters: {
          'pitch_id': pitchId,
          'date': date,
          'time_from': timeFrom,
          'time_to': timeTo,
        },
      );

      final resp = await http
          .get(
            uri,
            headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
          )
          .timeout(const Duration(seconds: 15));

      if (resp.statusCode == 401) {
        _handleAuthError();
        return;
      }

      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body);
        if (decoded is List) {
          bookings.value =
              decoded.map((e) => BookingModel.fromJson(e)).toList();
        }
      } else {
        _showError(_extractApiError(resp));
      }
    } on TimeoutException {
      _showError('request_timeout'.tr);
    } catch (_) {
      _showError('network_error'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchBookingDetail(String id) async {
    try {
      isLoading.value = true;
      final resp = await http
          .get(
            Uri.parse('${AppConstants.baseUrl}/api/dashboard/booking/$id'),
            headers: {'Authorization': 'Bearer ${tokenService.accessToken}'},
          )
          .timeout(const Duration(seconds: 15));

      if (resp.statusCode == 401) {
        _handleAuthError();
        return;
      }

      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body);
        if (decoded is Map<String, dynamic>) {
          booking.value = BookingModel.fromJson(decoded);
        }
      } else {
        _showError(_extractApiError(resp));
      }
    } on TimeoutException {
      _showError('request_timeout'.tr);
    } catch (_) {
      _showError('network_error'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  Future<double?> calculatePrice({
    required String pitchId,
    required String date,
    required String startTime,
    required String endTime,
    List<Map<String, dynamic>>? equipments,
  }) async {
    try {
      isCalculating.value = true;

      final Map<String, dynamic> body = {
        'pitch': pitchId,
        'date': date,
        'start_time': startTime,
        'end_time': endTime,
      };

      if (equipments != null && equipments.isNotEmpty) {
        body['equipments'] = equipments;
      }

      print('📡 Price API Request: $body');

      final resp = await http
          .post(
            Uri.parse(
              '${AppConstants.baseUrl}/api/dashboard/booking/calculate-price/',
            ),
            headers: {
              'Authorization': 'Bearer ${tokenService.accessToken}',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      print('📡 Price API Status: ${resp.statusCode}');
      print('📡 Price API Body: ${resp.body}');

      if (resp.statusCode == 401) {
        _handleAuthError();
        return null;
      }

      if (resp.statusCode == 200) {
        try {
          final decoded = jsonDecode(resp.body);

          if (decoded is Map) {
            final rawPrice = decoded['price'] ?? decoded['pitch_price'];

            if (rawPrice != null) {
              final price =
                  (rawPrice is num)
                      ? rawPrice.toDouble()
                      : double.tryParse(rawPrice.toString());

              if (price != null) {
                print('📡 Parsed price: $price');
                return price;
              }
            }

            print('❌ Price API: price/pitch_price missing or unparseable');
            _showError('invalid_price_response'.tr);
            return null;
          }

          print('❌ Price API: decoded is not a Map');
          return null;
        } catch (e, stack) {
          print('❌ JSON decode error: $e\n$stack');
          _showError('failed_to_parse_price'.tr);
          return null;
        }
      } else {
        print('❌ Price API error ${resp.statusCode}: ${resp.body}');
        _showError(_extractApiError(resp));
        return null;
      }
    } on TimeoutException {
      _showError('request_timeout'.tr);
      return null;
    } catch (e, stack) {
      print('❌ Price API exception: $e\n$stack');
      _showError('network_error'.tr);
      return null;
    } finally {
      isCalculating.value = false;
    }
  }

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

      final Map<String, dynamic> body = {
        'pitch': pitchId,
        'date': date,
        'start_time': startTime,
        'end_time': endTime,
        'status': bookingStatus,
        'note_owner': noteOwner ?? '',
      };

      if (username != null) body['username'] = username;
      if (phone != null) body['phone'] = phone;
      if (paymentStatus != null) body['payment_status'] = paymentStatus;
      if (deposit != null) body['deposit'] = deposit;
      if (equipments != null && equipments.isNotEmpty) {
        body['equipments'] = equipments;
      }

      final resp = await http
          .post(
            Uri.parse('${AppConstants.baseUrl}/api/dashboard/booking/'),
            headers: {
              'Authorization': 'Bearer ${tokenService.accessToken}',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      if (resp.statusCode == 401) {
        _handleAuthError();
        return;
      }

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        HapticFeedback.mediumImpact();
        _showSuccess('success'.tr, 'booking_created_successfully'.tr);
      } else {
        _showError(_extractApiError(resp));
      }
    } on TimeoutException {
      _showError('request_timeout'.tr);
    } catch (_) {
      _showError('network_error'.tr);
    } finally {
      isSubmitting.value = false;
    }
  }

  // ─── NEW: Closed Booking ─────────────────────────────────────────────────
  Future<void> createClosedBooking({
    required String pitchId,
    required String date,
    required String startTime,
    required String endTime,
    String? noteOwner,
  }) async {
    try {
      isSubmitting.value = true;

      final Map<String, dynamic> body = {
        'pitch': pitchId,
        'date': date,
        'start_time': startTime,
        'end_time': endTime,
        'note_owner': noteOwner ?? '',
      };

      final resp = await http
          .post(
            Uri.parse(
              '${AppConstants.baseUrl}/api/dashboard/booking/closed-booking/',
            ),
            headers: {
              'Authorization': 'Bearer ${tokenService.accessToken}',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      if (resp.statusCode == 401) {
        _handleAuthError();
        return;
      }

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        HapticFeedback.mediumImpact();
        _showSuccess('success'.tr, 'closed_booking_created'.tr);
      } else {
        _showError(_extractApiError(resp));
      }
    } on TimeoutException {
      _showError('request_timeout'.tr);
    } catch (_) {
      _showError('network_error'.tr);
    } finally {
      isSubmitting.value = false;
    }
  }
}
