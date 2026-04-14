// import 'package:get/get.dart';
// import '../../auth/view/login_page.dart';
// import '../../home/view/home_page.dart';
// import '../../../core/services/token_service.dart';

// class SplashController extends GetxController {
//   /// Called by the splash page after the animation finishes.
//   void goNext() async {
//     await Future.delayed(const Duration(milliseconds: 1800));

//     final tokenService = Get.find<TokenService>();

//     if (tokenService.isLoggedIn) {
//       // Token found on disk → skip login, go straight to the app
//       Get.offAll(() => const HomePage());
//     } else {
//       // No token → user must log in
//       Get.offAll(() => LoginPage());
//     }
//   }
// }

import 'package:football_owner/features/offline/offline_page.dart';
import 'package:get/get.dart';
import '../../auth/view/login_page.dart';
import '../../home/view/home_page.dart';
import '../../../core/services/token_service.dart';
import '../../../core/services/connectivity_service.dart';

class SplashController extends GetxController {
  void goNext() async {
    await Future.delayed(const Duration(milliseconds: 1800));

    final tokenService = Get.find<TokenService>();

    if (!tokenService.isLoggedIn) {
      Get.offAll(() => LoginPage());
      return;
    }

    // Token exists — check real internet before going to HomePage
    final connectivity = Get.find<ConnectivityService>();
    final online = await connectivity.hasInternet();

    if (online) {
      Get.offAll(() => const HomePage());
    } else {
      Get.offAll(() => const OfflinePage());
    }
  }
}
