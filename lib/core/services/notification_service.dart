// lib/core/services/notification_service.dart
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:football_owner/constants/app_constants.dart' as AppConstants;
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../constants/app_constants.dart'; // ← Your BaseURL should be here
import 'token_service.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // Optional: handle background logic here (silent pushes, local DB updates)
  print("📩 Background message: ${message.messageId}");
}

class NotificationService extends GetxService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final TokenService _tokenService = Get.find<TokenService>();

  // Use your existing BaseURL constant
  String get _registerDeviceUrl => '${AppConstants.baseUrl}/api/users/devices/';

  @override
  void onInit() {
    super.onInit();
    _initializeFCM();
  }

  Future<void> _initializeFCM() async {
    try {
      // 1️⃣ Ensure Firebase is initialized (safe to call multiple times)
      await Firebase.initializeApp();

      // 2️⃣ Set background handler BEFORE other FCM setup
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

      // 3️⃣ Request permissions (iOS + Android 13+)
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (settings.authorizationStatus != AuthorizationStatus.authorized) {
        print("⚠️ Notification permission not granted");
        return;
      }

      // 4️⃣ Get initial token & register if user is logged in
      final token = await _messaging.getToken();
      if (token != null && _tokenService.isLoggedIn) {
        await _registerDevice(token);
      }

      // 5️⃣ Listen for token refreshes
      _messaging.onTokenRefresh.listen((newToken) {
        print("🔄 FCM token refreshed");
        if (_tokenService.isLoggedIn) _registerDevice(newToken);
      });

      // 6️⃣ Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print("📱 Foreground: ${message.notification?.title}");
        // Optional: show custom in-app banner using Get.snackbar
        _showForegroundNotification(message);
      });

      // 7️⃣ Handle app opened from terminated state
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) _handleNavigation(initialMessage);

      // 8️⃣ Handle app opened from background
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNavigation);
    } catch (e) {
      print("❌ FCM initialization error: $e");
    }
  }

  /// Call this after successful login to register device
  Future<void> registerDeviceAfterLogin() async {
    final token = await _messaging.getToken();
    if (token != null) await _registerDevice(token);
  }

  Future<void> _registerDevice(String fcmToken) async {
    if (!_tokenService.isLoggedIn) return;

    try {
      final response = await http.post(
        Uri.parse(_registerDeviceUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization':
              'Bearer ${_tokenService.accessToken}', // ✅ Use existing auth
        },
        body: jsonEncode({'fcm_token': fcmToken}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("✅ Device registered: ${jsonDecode(response.body)['detail']}");
      } else {
        final error = jsonDecode(response.body);
        print("❌ Registration failed: $error");
        // Optional: handle duplicate token case gracefully
      }
    } catch (e) {
      print("🌐 Network error registering device: $e");
    }
  }

  void _showForegroundNotification(RemoteMessage message) {
    final title = message.notification?.title ?? 'Notification';
    final body = message.notification?.body ?? '';

    Get.snackbar(
      title,
      body,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.grey[900],
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
      icon: const Icon(Icons.notifications_active, color: Colors.amber),
    );
  }

  void _handleNavigation(RemoteMessage message) {
    final data = message.data;
    print("📍 Navigate with payload: $data");

    // Example: navigate based on 'type' in payload
    // if (data['type'] == 'booking') {
    //   Get.toNamed('/booking/${data['booking_id']}');
    // }
  }

  /// Call this on logout to optionally deregister device
  Future<void> unregisterDevice() async {
    // Optional: call backend to remove token if your API supports it
    // await http.delete(...);
    await _messaging.deleteToken();
    print("🗑️ FCM token deleted");
  }
}
