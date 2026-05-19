// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class AppTheme {
//   // ✅ MUST BE A GETTER to react to locale changes
//   static ThemeData get darkTheme {
//     final isArabic = Get.locale?.languageCode == 'ar';

//     return ThemeData(
//       brightness: Brightness.dark,
//       scaffoldBackgroundColor: const Color(0xFF0B0F14),
//       fontFamily: isArabic ? 'Tajawal' : 'Roboto', // Never null!

//       primaryColor: const Color(0xFF00E676),
//       colorScheme: ColorScheme.dark(
//         primary: const Color(0xFF00E676),
//         secondary: const Color(0xFF00D9FF),
//         tertiary: const Color(0xFF00FF88),
//       ),

//       textTheme: TextTheme(
//         headlineLarge: TextStyle(
//           fontFamily: isArabic ? 'Cairo' : null,
//           fontSize: 32,
//           fontWeight: FontWeight.w900,
//           height: isArabic ? 1.15 : 1.0,
//           letterSpacing: isArabic ? 0.5 : -0.5,
//           color: Colors.white,
//         ),
//         titleLarge: TextStyle(
//           fontFamily: isArabic ? 'Tajawal' : 'Roboto',
//           fontSize: 20,
//           fontWeight: FontWeight.w700,
//           height: isArabic ? 1.2 : 1.2,
//           letterSpacing: isArabic ? 0.3 : 1.5,
//           color: Colors.white,
//         ),
//         bodyLarge: TextStyle(
//           fontFamily: isArabic ? 'Tajawal' : 'Roboto',
//           fontSize: 16,
//           fontWeight: FontWeight.w500,
//           height: isArabic ? 1.6 : 1.5, // Critical for Arabic readability
//           letterSpacing: isArabic ? 0.0 : 0.5, // Zero spacing for Arabic
//           color: Colors.white,
//         ),
//         labelLarge: TextStyle(
//           fontFamily: isArabic ? 'Tajawal' : 'Roboto',
//           fontSize: 13,
//           fontWeight: FontWeight.w700,
//           height: 1.3,
//           letterSpacing: isArabic ? 0.8 : 1.5,
//           color: Colors.white70,
//         ),
//       ),

//       inputDecorationTheme: InputDecorationTheme(
//         filled: true,
//         fillColor: Colors.white.withOpacity(0.05),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(14),
//           borderSide: BorderSide.none,
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(14),
//           borderSide: const BorderSide(color: Color(0xFF00E676), width: 2),
//         ),
//         labelStyle: TextStyle(
//           color: Colors.white70,
//           fontFamily: isArabic ? 'Tajawal' : null,
//           fontWeight: FontWeight.w500,
//         ),
//         hintStyle: TextStyle(
//           color: Colors.white.withOpacity(0.3),
//           fontFamily: isArabic ? 'Tajawal' : null,
//         ),
//       ),

//       elevatedButtonTheme: ElevatedButtonThemeData(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: const Color(0xFF00E676),
//           foregroundColor: Colors.black,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(14),
//           ),
//           minimumSize: const Size(double.infinity, 54),
//           textStyle: TextStyle(
//             fontFamily: isArabic ? 'Cairo' : null,
//             fontSize: 16,
//             fontWeight: FontWeight.w900,
//             letterSpacing: isArabic ? 1.0 : 2.0,
//           ),
//         ),
//       ),

//       appBarTheme: AppBarTheme(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         centerTitle: isArabic,
//         titleTextStyle: TextStyle(
//           fontFamily: isArabic ? 'Cairo' : null,
//           fontSize: 16,
//           fontWeight: FontWeight.w900,
//           letterSpacing: isArabic ? 1.0 : 2.0,
//           color: Colors.white,
//         ),
//         iconTheme: const IconThemeData(color: Colors.white),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppTheme {
  static ThemeData get darkTheme {
    final isArabic = Get.locale?.languageCode == 'ar';
    // ✅ Use ONE consistent Arabic font: Cairo
    final arabicFont = 'Cairo';
    final englishFont = 'Roboto'; // Or 'Poppins' if preferred

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0B0F14),
      fontFamily: isArabic ? arabicFont : englishFont,

      // ✅ Standardized brand color
      primaryColor: const Color(0xFF00D863),
      colorScheme: ColorScheme.dark(
        primary: const Color(0xFF00D863),
        secondary: const Color(0xFF00D9FF),
        tertiary: const Color(0xFF00FF88),
      ),

      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontFamily: isArabic ? arabicFont : null,
          fontSize: 32,
          fontWeight: FontWeight.w900,
          height: isArabic ? 1.15 : 1.0,
          // ✅ Zero spacing for Arabic
          letterSpacing: isArabic ? 0.0 : -0.5,
          color: Colors.white,
        ),
        titleLarge: TextStyle(
          fontFamily: isArabic ? arabicFont : englishFont,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: isArabic ? 1.2 : 1.2,
          letterSpacing: isArabic ? 0.0 : 1.5, // ✅ Tight for Arabic
          color: Colors.white,
        ),
        bodyLarge: TextStyle(
          fontFamily: isArabic ? arabicFont : englishFont,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: isArabic ? 1.6 : 1.5,
          letterSpacing: isArabic ? 0.0 : 0.5, // ✅ Zero spacing
          color: Colors.white,
        ),
        labelLarge: TextStyle(
          fontFamily: isArabic ? arabicFont : englishFont,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          height: 1.3,
          letterSpacing: isArabic ? 0.0 : 1.5, // ✅ Critical fix: 0.0 for Arabic
          color: Colors.white70,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          // ✅ Use standardized brand color
          borderSide: const BorderSide(color: Color(0xFF00D863), width: 2),
        ),
        labelStyle: TextStyle(
          color: Colors.white70,
          fontFamily: isArabic ? arabicFont : null,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: TextStyle(
          color: Colors.white.withOpacity(0.3),
          fontFamily: isArabic ? arabicFont : null,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          // ✅ Standardized brand color
          backgroundColor: const Color(0xFF00D863),
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          minimumSize: const Size(double.infinity, 54),
          textStyle: TextStyle(
            fontFamily: isArabic ? arabicFont : null,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            // ✅ Tight spacing for Arabic buttons
            letterSpacing: isArabic ? 0.0 : 2.0,
          ),
        ),
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: isArabic,
        titleTextStyle: TextStyle(
          fontFamily: isArabic ? arabicFont : null,
          fontSize: 16,
          fontWeight: FontWeight.w900,
          letterSpacing: isArabic ? 0.0 : 2.0, // ✅ Zero for Arabic
          color: Colors.white,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
    );
  }
}
