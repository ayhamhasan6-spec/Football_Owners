import 'dart:ui';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class LanguageService {
  static final _box = GetStorage();
  static const _key = 'language';

  static Locale get locale {
    final lang = _box.read(_key) ?? 'ar';
    return Locale(lang);
  }

  static void changeLanguage(String langCode) {
    final locale = Locale(langCode);
    Get.updateLocale(locale);
    _box.write(_key, langCode);
  }
}
