import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../features/auth/view/login_page.dart';

class TokenService extends GetxService {
  final _box = GetStorage();

  static const _keyAccess = 'accessToken';
  static const _keyRefresh = 'refreshToken';
  static const _keyRole = 'userRole';

  final _accessToken = ''.obs;
  final _refreshToken = ''.obs;
  final _role = 0.obs; // ← NEW

  String get accessToken => _accessToken.value;
  String get refreshToken => _refreshToken.value;
  int get role => _role.value; // ← NEW

  bool get isLoggedIn => _accessToken.value.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    _accessToken.value = _box.read<String>(_keyAccess) ?? '';
    _refreshToken.value = _box.read<String>(_keyRefresh) ?? '';
    _role.value = _box.read<int>(_keyRole) ?? 0; // ← NEW
  }

  /// Call this after a successful login response.
  void setTokens({
    required String access,
    required String refresh,
    required int role, // ← NEW
  }) {
    _accessToken.value = access;
    _refreshToken.value = refresh;
    _role.value = role; // ← NEW
    _box.write(_keyAccess, access);
    _box.write(_keyRefresh, refresh);
    _box.write(_keyRole, role); // ← NEW
  }

  /// Clears tokens and returns the user to the login screen.
  Future<void> logout() async {
    _accessToken.value = '';
    _refreshToken.value = '';
    _role.value = 0;
    await Future.wait([
      _box.remove(_keyAccess),
      _box.remove(_keyRefresh),
      _box.remove(_keyRole), // ← NEW
    ]);
    Get.offAll(() => LoginPage());
  }
}
