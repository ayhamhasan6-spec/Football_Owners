// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:football_owner/constants/app_constants.dart';
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import '../../../core/services/token_service.dart';
// import '../model/reports_model.dart';

// class ReportsController extends GetxController {
//   final TokenService tokenService = Get.find();
//   // static const String baseUrl = 'https://amjadko.pythonanywhere.com';

//   // ── Loading states
//   final isLoadingRevenue = false.obs;
//   final isLoadingBookings = false.obs;
//   final isLoadingHourly = false.obs;
//   final isLoadingEquipment = false.obs;

//   bool get isAnyLoading =>
//       isLoadingRevenue.value ||
//       isLoadingBookings.value ||
//       isLoadingHourly.value ||
//       isLoadingEquipment.value;

//   // ── Data
//   final Rxn<RevenueReport> revenue = Rxn();
//   final Rxn<BookingsReport> bookings = Rxn();
//   final Rxn<HourlyReport> hourly = Rxn();
//   final Rxn<EquipmentReport> equipment = Rxn();

//   // ── Date range — default: all time → today
//   final Rx<DateTime> dateFrom = DateTime(2000).obs;
//   final Rx<DateTime> dateTo = DateTime(2028).obs;

//   String get _from => _fmt(dateFrom.value);
//   String get _to => _fmt(dateTo.value);
//   String _fmt(DateTime d) =>
//       '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

//   @override
//   void onInit() {
//     super.onInit();
//     fetchAll();
//   }

//   Future<void> fetchAll() async {
//     await Future.wait([
//       fetchRevenue(),
//       fetchBookings(),
//       fetchHourly(),
//       fetchEquipment(),
//     ]);
//   }

//   Map<String, String> get _headers => {
//     'Authorization': 'Bearer ${tokenService.accessToken}',
//   };

//   Uri _uri(String path) => Uri.parse(
//     '$baseUrl$path',
//   ).replace(queryParameters: {'date_from': _from, 'date_to': _to});

//   // ── 1. Revenue ─────────────────────────────────────────────────────────
//   Future<void> fetchRevenue() async {
//     try {
//       isLoadingRevenue.value = true;
//       final resp = await http.get(
//         _uri('/api/dashboard/manage/dashboard/revenue/'),
//         headers: _headers,
//       );
//       if (resp.statusCode == 200) {
//         revenue.value = RevenueReport.fromJson(jsonDecode(resp.body));
//       } else {
//         _err(resp.body);
//       }
//     } catch (e) {
//       _err(e.toString());
//     } finally {
//       isLoadingRevenue.value = false;
//     }
//   }

//   // ── 2. Bookings ────────────────────────────────────────────────────────
//   Future<void> fetchBookings() async {
//     try {
//       isLoadingBookings.value = true;
//       final resp = await http.get(
//         _uri('/api/dashboard/manage/dashboard/bookings/'),
//         headers: _headers,
//       );
//       if (resp.statusCode == 200) {
//         bookings.value = BookingsReport.fromJson(jsonDecode(resp.body));
//       } else {
//         _err(resp.body);
//       }
//     } catch (e) {
//       _err(e.toString());
//     } finally {
//       isLoadingBookings.value = false;
//     }
//   }

//   // ── 3. Hourly ──────────────────────────────────────────────────────────
//   Future<void> fetchHourly() async {
//     try {
//       isLoadingHourly.value = true;
//       final resp = await http.get(
//         _uri('/api/dashboard/manage/dashboard/hourly/'),
//         headers: _headers,
//       );
//       if (resp.statusCode == 200) {
//         hourly.value = HourlyReport.fromJson(jsonDecode(resp.body));
//       } else {
//         _err(resp.body);
//       }
//     } catch (e) {
//       _err(e.toString());
//     } finally {
//       isLoadingHourly.value = false;
//     }
//   }

//   // ── 4. Equipment ───────────────────────────────────────────────────────
//   Future<void> fetchEquipment() async {
//     try {
//       isLoadingEquipment.value = true;
//       final resp = await http.get(
//         _uri('/api/dashboard/manage/dashboard/equipment/'),
//         headers: _headers,
//       );
//       if (resp.statusCode == 200) {
//         equipment.value = EquipmentReport.fromJson(jsonDecode(resp.body));
//       } else {
//         _err(resp.body);
//       }
//     } catch (e) {
//       _err(e.toString());
//     } finally {
//       isLoadingEquipment.value = false;
//     }
//   }

//   void _err(String msg) {
//     Get.snackbar(
//       'error'.tr,
//       msg,
//       snackPosition: SnackPosition.BOTTOM,
//       backgroundColor: Colors.red.withOpacity(0.85),
//       colorText: Colors.white,
//     );
//   }
// }

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:football_owner/constants/app_constants.dart';
import 'package:football_owner/constants/app_constants.dart' as AppConstants;
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../core/services/token_service.dart';
import '../model/reports_model.dart';

class ReportsController extends GetxController {
  final TokenService tokenService = Get.find();

  // ── Loading states
  final isLoadingRevenue = false.obs;
  final isLoadingBookings = false.obs;
  final isLoadingHourly = false.obs;
  final isLoadingEquipment = false.obs;

  bool get isAnyLoading =>
      isLoadingRevenue.value ||
      isLoadingBookings.value ||
      isLoadingHourly.value ||
      isLoadingEquipment.value;

  // ── Data
  final Rxn<RevenueReport> revenue = Rxn();
  final Rxn<BookingsReport> bookings = Rxn();
  final Rxn<HourlyReport> hourly = Rxn();
  final Rxn<EquipmentReport> equipment = Rxn();

  // ── Date range — default: all time → today
  final Rx<DateTime> dateFrom = DateTime(2000).obs;
  final Rx<DateTime> dateTo = DateTime(2028).obs;

  String get _from => _fmt(dateFrom.value);
  String get _to => _fmt(dateTo.value);
  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // @override
  // void onInit() {
  //   super.onInit();
  //   fetchAll();
  // }

  @override
  void onInit() {
    super.onInit();
    final tokenService = Get.find<TokenService>();
    if (tokenService.role != 2) return; // ← add this line
    fetchAll();
  }

  Future<void> fetchAll() async {
    await Future.wait([
      fetchRevenue(),
      fetchBookings(),
      fetchHourly(),
      fetchEquipment(),
    ]);
  }

  Map<String, String> get _headers => {
    'Authorization': 'Bearer ${tokenService.accessToken}',
    'Content-Type': 'application/json',
  };

  Uri _uri(String path) => Uri.parse(
    '${AppConstants.baseUrl}$path',
  ).replace(queryParameters: {'date_from': _from, 'date_to': _to});

  // ✅ Extract error from API response (handles array format)
  String _extractApiError(dynamic data) {
    if (data is Map<String, dynamic>) {
      if (data['error'] is List) {
        final errors = data['error'] as List;
        if (errors.isNotEmpty && errors.first is String) return errors.first;
      }
      if (data['error'] is String) return data['error'];
      if (data['detail'] is String) return data['detail'];
      if (data['message'] is String) return data['message'];
    }
    return 'error'.tr;
  }

  // ── 1. Revenue ─────────────────────────────────────────────────────────
  Future<void> fetchRevenue() async {
    try {
      isLoadingRevenue.value = true;
      final resp = await http
          .get(
            _uri('/api/dashboard/manage/dashboard/revenue/'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 15));

      if (resp.statusCode == 200) {
        revenue.value = RevenueReport.fromJson(jsonDecode(resp.body));
      } else if (resp.statusCode == 401) {
        Get.offAllNamed('/login');
      } else {
        final data = jsonDecode(resp.body);
        _err(_extractApiError(data));
      }
    } catch (e) {
      _err('network_error'.tr);
    } finally {
      isLoadingRevenue.value = false;
    }
  }

  // ── 2. Bookings ────────────────────────────────────────────────────────
  Future<void> fetchBookings() async {
    try {
      isLoadingBookings.value = true;
      final resp = await http
          .get(
            _uri('/api/dashboard/manage/dashboard/bookings/'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 15));

      if (resp.statusCode == 200) {
        bookings.value = BookingsReport.fromJson(jsonDecode(resp.body));
      } else if (resp.statusCode == 401) {
        Get.offAllNamed('/login');
      } else {
        final data = jsonDecode(resp.body);
        _err(_extractApiError(data));
      }
    } catch (e) {
      _err('network_error'.tr);
    } finally {
      isLoadingBookings.value = false;
    }
  }

  // ── 3. Hourly ──────────────────────────────────────────────────────────
  Future<void> fetchHourly() async {
    try {
      isLoadingHourly.value = true;
      final resp = await http
          .get(
            _uri('/api/dashboard/manage/dashboard/hourly/'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 15));

      if (resp.statusCode == 200) {
        hourly.value = HourlyReport.fromJson(jsonDecode(resp.body));
      } else if (resp.statusCode == 401) {
        Get.offAllNamed('/login');
      } else {
        final data = jsonDecode(resp.body);
        _err(_extractApiError(data));
      }
    } catch (e) {
      _err('network_error'.tr);
    } finally {
      isLoadingHourly.value = false;
    }
  }

  // ── 4. Equipment ───────────────────────────────────────────────────────
  Future<void> fetchEquipment() async {
    try {
      isLoadingEquipment.value = true;
      final resp = await http
          .get(
            _uri('/api/dashboard/manage/dashboard/equipment/'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 15));

      if (resp.statusCode == 200) {
        equipment.value = EquipmentReport.fromJson(jsonDecode(resp.body));
      } else if (resp.statusCode == 401) {
        Get.offAllNamed('/login');
      } else {
        final data = jsonDecode(resp.body);
        _err(_extractApiError(data));
      }
    } catch (e) {
      _err('network_error'.tr);
    } finally {
      isLoadingEquipment.value = false;
    }
  }

  void _err(String msg) {
    Get.snackbar(
      'error'.tr,
      msg,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.withOpacity(0.85),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 4),
    );
  }
}
