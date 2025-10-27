import 'package:event_platform/utils/app_const/app_const.dart';
import 'package:event_platform/view/multi_lag/app_translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'core/app_routes/app_routes.dart';
import 'core/dependency/dependency_injection.dart';
import 'helper/shared_prefe/shared_prefe.dart';
import 'utils/app_colors/app_colors.dart';
import 'package:get_storage/get_storage.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Force portrait orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // StatusBar setup
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));

  // Dependency Injection
  DependencyInjection di = DependencyInjection();
  di.dependencies();

  // Load current user data (for Zego)
  String currentUserId = await SharePrefsHelper.getString(AppConstants.userId);
  String userName = await SharePrefsHelper.getString(AppConstants.userName);

  // Initialize Zego UIKit Prebuilt Call Service
  ZegoUIKitPrebuiltCallInvitationService().setNavigatorKey(navigatorKey);

  // Initialize GetStorage
  await GetStorage.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = GetStorage();

    // Read saved language from local storage
    String savedLang = storage.read("key") ?? "en";

    return ScreenUtilInit(
      minTextAdapt: true,
      splitScreenMode: true,
      designSize: const Size(393, 852),
      child: GetMaterialApp(
        locale: Locale(savedLang, savedLang == "ar" ? "AE" : savedLang == "fr" ? "FR" : savedLang == "es" ? "ES" : "US"),
        translations: AppTranslations(),
        fallbackLocale: const Locale('en', 'US'),
        theme: ThemeData(
          scaffoldBackgroundColor: Colors.transparent,
          appBarTheme: const AppBarTheme(
            toolbarHeight: 65,
            elevation: 0,
            centerTitle: true,
            backgroundColor: Colors.white,
            iconTheme: IconThemeData(color: AppColors.white),
          ),
        ),
        debugShowCheckedModeBanner: false,
        defaultTransition: Transition.fadeIn,
        transitionDuration: const Duration(milliseconds: 200),
        initialRoute: AppRoutes.splashScreen,
        navigatorKey: navigatorKey,
        getPages: AppRoutes.routes,
      ),
    );
  }
}
