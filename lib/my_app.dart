import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import 'core/services/app_apis.dart';
import 'core/services/app_repos.dart';
import 'core/services/app_services.dart';
import 'language/language.dart';
import 'utils/app_state.dart';
import 'utils/app_theme.dart';
import 'utils/go_router.dart';
import 'utils/web_nav_guard.dart';

Future<void> runMyApp() async {
  EasyLoading.instance
    ..maskType = EasyLoadingMaskType.custom
    ..maskColor = Colors.black.withAlpha((.5 * 255).round())
    ..backgroundColor = Colors.black.withAlpha((.5 * 255).round())
    ..indicatorColor = Colors.white;
  // Set landscape orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitDown,
    DeviceOrientation.portraitUp,
  ]);
  await AppServices.init();
  await AppApis.init();
  await AppRepos.init();
  WebNavGuard.enable();
  runApp(
    GetMaterialApp.router(
      title: 'Ie Management',
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      debugShowCheckedModeBanner: false,
      themeMode: Get.find<AppState>().isDarkMode
          ? ThemeMode.dark
          : ThemeMode.light,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      supportedLocales: const [Locale('en', 'US'), Locale('vi', 'VN')],
      locale: const Locale('vi', 'VN'),
      defaultTransition: Transition.fadeIn,
      routerDelegate: goRouter.routerDelegate,
      routeInformationParser: goRouter.routeInformationParser,
      routeInformationProvider: goRouter.routeInformationProvider,
      translations: Language(),
      builder: EasyLoading.init(),
    ),
  );
}
