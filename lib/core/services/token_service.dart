// import 'package:get/get.dart';

// class TokenService extends GetxService {
//   String? accessToken;
//   String? refreshToken;

//   void saveTokens({required String access, required String refresh}) {
//     accessToken = access;
//     refreshToken = refresh;
//   }

//   void clear() {
//     accessToken = null;
//     refreshToken = null;
//   }

//   bool get isLoggedIn => accessToken != null;
// }

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../features/auth/view/login_page.dart';

class TokenService extends GetxService {
  final _box = GetStorage();

  static const _keyAccess = 'accessToken';
  static const _keyRefresh = 'refreshToken';

  // Reactive so controllers using Obx can react if needed
  final _accessToken = ''.obs;
  final _refreshToken = ''.obs;

  String get accessToken => _accessToken.value;
  String get refreshToken => _refreshToken.value;

  /// True if a token is saved (user is logged in)
  bool get isLoggedIn => _accessToken.value.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    // Restore tokens saved from a previous session
    _accessToken.value = _box.read<String>(_keyAccess) ?? '';
    _refreshToken.value = _box.read<String>(_keyRefresh) ?? '';
  }

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Call this after a successful login response.
  /// Saves tokens to disk so the user stays logged in across restarts.
  void setTokens({required String access, required String refresh}) {
    _accessToken.value = access;
    _refreshToken.value = refresh;
    _box.write(_keyAccess, access);
    _box.write(_keyRefresh, refresh);
  }

  /// Clears tokens and returns the user to the login screen.
  Future<void> logout() async {
    _accessToken.value = '';
    _refreshToken.value = '';
    await Future.wait([_box.remove(_keyAccess), _box.remove(_keyRefresh)]);
    // offAllNamed removes every route so back-button can't return to HomePage
    Get.offAll(() => LoginPage());
  }
}
