import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:football_owner/constants/app_constants.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ConnectivityService extends GetxService {
  // Ping the actual server — proves real internet, not just WiFi with no route
  //static const _pingUrl = 'https://amjadko.pythonanywhere.com';

  Future<bool> hasInternet() async {
    try {
      final results = await Connectivity().checkConnectivity();
      // connectivity_plus v6 returns a List<ConnectivityResult>
      if (results.isEmpty ||
          results.every((r) => r == ConnectivityResult.none)) {
        return false;
      }
      // Confirm with a live HTTP ping to the real server
      final resp = await http
          .head(Uri.parse(baseUrl))
          .timeout(const Duration(seconds: 5));
      return resp.statusCode < 500;
    } catch (_) {
      return false;
    }
  }
}
