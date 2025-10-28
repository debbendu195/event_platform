import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../utils/app_colors/app_colors.dart';
import '../../../../../../utils/app_images/app_images.dart';
import '../../../../../components/custom_image/custom_image.dart';
import '../../../../../components/custom_royel_appbar/custom_royel_appbar.dart';
import '../../controller/dm_language_controller.dart';

class DmLanguageScreen extends StatefulWidget {
  const DmLanguageScreen({super.key});

  @override
  State<DmLanguageScreen> createState() => _DmLanguageScreenState();
}

class _DmLanguageScreenState extends State<DmLanguageScreen> {

  final DmLanguageController langController = Get.put(DmLanguageController());
  String selectedLang = "English";

  final List<String> languages = [
    "English",
    "French",
    "Spanish",
    "Chinese",
  ];

  @override
  void initState() {
    super.initState();

    /// 🔹 Detect previously saved language
    final savedLang = langController.locale.value;
    if (savedLang == 'fr') {
      selectedLang = "French";
    } else if (savedLang == 'es') {
      selectedLang = "Spanish";
    } else if (savedLang == 'ig') {
      selectedLang = "Chinese";
    } else {
      selectedLang = "English";
    }
  }

  /// 🔹 Helper to map dropdown value to locale code
  String getLangCode(String lang) {
    switch (lang) {
      case 'French':
        return 'fr';
      case 'Spanish':
        return 'es';
      case 'Chinese':
        return 'ig';
      default:
        return 'en';
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          CustomImage(
            imageSrc: AppImages.backG,
            width: size.width,
            height: size.height,
            boxFit: BoxFit.cover,
            fit: BoxFit.cover,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomRoyelAppbar(
                leftIcon: true,
                titleName: langController.getText('chooseLanguages'.tr),
              ),
              Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
                child: Column(
                  children: languages.map((lang) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          lang,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Radio<String>(
                          activeColor: AppColors.primary,
                          value: lang,
                          groupValue: selectedLang,
                          onChanged: (value) {
                            setState(() {
                              selectedLang = value!;
                              final langCode = getLangCode(value);
                              langController.changeLanguage(langCode);
                            });
                          },
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
