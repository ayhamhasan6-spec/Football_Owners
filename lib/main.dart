import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:football_owner/core/localization/language_service.dart';
import 'package:football_owner/core/localization/translation_service.dart';
import 'package:football_owner/core/services/cache_service.dart';
import 'package:football_owner/core/services/connectivity_service.dart';
import 'package:football_owner/core/services/notification_service.dart';
import 'package:football_owner/core/services/token_service.dart';
import 'package:football_owner/features/booking/controller/booking_controller.dart';
import 'package:football_owner/features/pitch/controller/pitch_controller.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/view/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── 1. Lock orientation ────────────────────────────────────────────────────
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ── 2. System UI chrome ────────────────────────────────────────────────────
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF050508),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // ── 3. Storage ─────────────────────────────────────────────────────────────
  // Must run BEFORE TokenService is created so GetStorage is ready.
  try {
    await GetStorage.init();
  } catch (e) {
    debugPrint('GetStorage init failed: $e');
  }

  // ── 4. Register TokenService ───────────────────────────────────────────────
  // Register as a permanent singleton BEFORE runApp so every controller
  // (SplashController, LoginController, etc.) can safely call Get.find().
  Get.put(TokenService(), permanent: true);
  Get.put(CacheService(), permanent: true);
  Get.put(ConnectivityService(), permanent: true);
  // Get.put(PitchController(), permanent: true);
  // Get.put(BookingController(), permanent: true);

  // ── 5. Firebase & Notifications ────────────────────────────────────────────
  try {
    await Firebase.initializeApp(); // ← ✅ Critical: Call this BEFORE NotificationService
    print("✅ Firebase initialized");
  } catch (e) {
    print("❌ Firebase init failed: $e");
    // Optional: show user-friendly error or continue without notifications
  }

  Get.put(NotificationService(), permanent: true);

  // ── 5. Date formatting ─────────────────────────────────────────────────────
  await Future.wait([
    initializeDateFormatting('ar', null),
    initializeDateFormatting('en', null),
  ]);

  // ── 6. Production error handler ────────────────────────────────────────────
  if (kReleaseMode) {
    FlutterError.onError = (FlutterErrorDetails details) {
      debugPrint('FlutterError: ${details.exceptionAsString()}');
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      debugPrint('PlatformDispatcher error: $error');
      return true;
    };
  }

  runApp(const OwnerApp());
}

class OwnerApp extends StatelessWidget {
  const OwnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      translations: TranslationService(),
      locale: LanguageService.locale,
      fallbackLocale: TranslationService.fallbackLocale,

      theme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,

      defaultTransition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 280),

      enableLog: kDebugMode,

      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: MediaQuery.of(
              context,
            ).textScaler.clamp(minScaleFactor: 0.85, maxScaleFactor: 1.1),
          ),
          child: child!,
        );
      },

      debugShowCheckedModeBanner: false,
      home: const SplashPage(),
    );
  }
}
