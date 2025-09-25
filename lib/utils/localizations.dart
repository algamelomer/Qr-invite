import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class AppTranslations extends Translations {
  Map<String, Map<String, String>> translations = {};

  Future<void> loadTranslations() async {
    translations['en_US'] = await loadJsonFile("en");
    translations['ar_AR'] = await loadJsonFile("ar");
    Get.addTranslations({"en_US": translations['en_US']!});
    Get.addTranslations({"ar_AR": translations['ar_AR']!});
  }

  Future<Map<String, String>> loadJsonFile(String languageCode) async {
    final result =
        await rootBundle.loadString('assets/translations/$languageCode.json');
    return Map<String, String>.from(json.decode(result));
  }

  @override
  Map<String, Map<String, String>> get keys => translations;
}
