import 'package:flutter/material.dart';
import 'package:football_owner/core/localization/language_service.dart';
import 'package:get/get.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr)),
      body: ListView(
        children: [
          ListTile(
            title: Text('language'.tr),
            trailing: DropdownButton<String>(
              value: Get.locale?.languageCode,
              items: [
                DropdownMenuItem(value: 'en', child: Text('english'.tr)),
                DropdownMenuItem(value: 'ar', child: Text('arabic'.tr)),
              ],
              onChanged: (value) {
                if (value != null) {
                  LanguageService.changeLanguage(value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
