// import 'dart:convert';
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import '../../../core/services/token_service.dart';
// import '../../coming_soon/view/coming_soon_page.dart';
// import '../../home/view/home_page.dart';

// class LoginController extends GetxController {
//   final phone = ''.obs;
//   final password = ''.obs;

//   final isLoading = false.obs;
//   final errorMessage = ''.obs;
//   var issucsess = false.obs;

//   final TokenService tokenService = Get.put(TokenService());

//   static const String _baseUrl = 'https://amjadko.pythonanywhere.com';

//   Future<void> login() async {
//     isLoading.value = true;
//     errorMessage.value = '';

//     try {
//       final response = await http.post(
//         Uri.parse('$_baseUrl/api/login/manager/'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'phone': phone.value, 'password': password.value}),
//       );

//       final data = jsonDecode(response.body);

//       if (response.statusCode == 200 && data['access'] != null) {
//         issucsess = true.obs;
//         tokenService.saveTokens(
//           access: data['access'],
//           refresh: data['refresh'],
//         );

//         Get.offAll(() => HomePage());
//       } else {
//         errorMessage.value =
//             data['detail'] ?? data['message'] ?? 'Login failed';
//       }
//     } catch (e) {
//       errorMessage.value = e.toString();
//     } finally {
//       isLoading.value = false;
//     }
//   }
// }

import 'dart:convert';
import 'package:football_owner/constants/app_constants.dart';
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

  // Use Get.find — TokenService is already registered as a service in main.dart
  final TokenService tokenService = Get.find();

  // static const String _baseUrl = 'https://amjadko.pythonanywhere.com';

  Future<void> login() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/login/manager/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': phone.value, 'password': password.value}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['access'] != null) {
        isSuccess.value = true;

        // setTokens() saves to disk so the user stays logged in
        tokenService.setTokens(
          access: data['access'],
          refresh: data['refresh'],
        );

        Get.offAll(() => const HomePage());
      } else {
        errorMessage.value =
            data['detail'] ?? data['message'] ?? 'Login failed';
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
