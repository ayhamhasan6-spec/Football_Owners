import 'dart:ui';

import 'package:get/get.dart';
import 'ar.dart';
import 'en.dart';

class TranslationService extends Translations {
  static const fallbackLocale = Locale('ar');

  @override
  Map<String, Map<String, String>> get keys => {'en': en, 'ar': ar};
}
