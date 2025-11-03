import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ie_manament/common_widgets/confirm_dialog.dart';
import 'package:ie_manament/entities/arguments/title_message_argument.dart';
import 'package:ie_manament/utils/app_state.dart';
import 'package:ie_manament/views/auth/login_page.dart';
import 'package:ie_manament/views/home/home_controller.dart';

import '../base/dialog_page.dart';
import '../common_widgets/comparing_dialog.dart';
import '../common_widgets/ok_dialog.dart';
import '../entities/arguments/comparing_argument.dart';
import '../views/auth/login_binding.dart';
import '../views/auth/login_controller.dart';
import '../views/home/home_binding.dart';
import '../views/home/home_page.dart';
import 'package:go_router/go_router.dart';

import '../views/not_found_page.dart';
import 'app_enums.dart';

void _ensureHomeBindings() {
  if (!Get.isRegistered<HomeController>()) {
    HomeBinding().dependencies();
  }
}

void _ensureLoginBindings() {
  if (!Get.isRegistered<LoginController>()) {
    LoginBinding().dependencies();
  }
}

FutureOr<String?> redirectLogic(BuildContext context, GoRouterState state) {
  final appState = Get.find<AppState>();
  final loggedIn = appState.isLoggedIn;
  final loggingIn = state.matchedLocation == MainNav.login.path;
  final whiteList = [
    DialogNav.ok.path,
    DialogNav.confirm.path,
    DialogNav.comparing.path,
  ];
  if (whiteList.contains(state.matchedLocation)) {
    return null;
  }

  // If the user is not logged in and is not on the login page, redirect to login.
  if (!loggedIn && !loggingIn) {
    return MainNav.login.path;
  }

  // If the user is logged in and tries to access the login page, stay on the current page.
  if (loggedIn && loggingIn) {
    return state.matchedLocation;
  }

  // Otherwise, no redirection is needed.
  return null;
}

final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorKey = GlobalKey<NavigatorState>();

final goRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: MainNav.home.path,
  refreshListenable: Get.find<AppState>(),
  redirect: redirectLogic,
  routes: [
    GoRoute(
      path: '/',
      redirect: (context, state) {
        return redirectLogic(context, state) ?? MainNav.report.path;
      },
    ),
    GoRoute(
      path: '/home',
      redirect: (context, state) {
        return redirectLogic(context, state) ?? MainNav.report.path;
      },
    ),
    GoRoute(
      path: MainNav.login.path,
      builder: (context, state) {
        _ensureLoginBindings();
        return LoginPage();
      },
    ),
    ShellRoute(
      navigatorKey: shellNavigatorKey,
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state, child) {
        _ensureHomeBindings();
        final controller = Get.find<HomeController>();

        // Map location -> enum nav
        final nav = MainNav.fromPath(state.matchedLocation);

        // Chỉ set lại nếu khác để tránh rebuild thừa
        if (controller.focusedNav.value != nav) {
          controller.setFocusedNav(nav);
        }

        return HomePage();
      },
      routes: [
        GoRoute(
          path: MainNav.report.path,
          builder: (context, state) {
            _ensureHomeBindings();
            return SizedBox();
          },
        ),
        GoRoute(
          path: MainNav.inventory.path,
          builder: (context, state) {
            _ensureHomeBindings();
            return SizedBox();
          },
        ),
        GoRoute(
          path: MainNav.create.path,
          redirect: (_, __) => MainNav.createItem.path,
        ),
        GoRoute(
          path: MainNav.createItem.path,
          builder: (context, state) {
            _ensureHomeBindings();
            return SizedBox();
          },
        ),

        GoRoute(
          path: MainNav.createStore.path,
          builder: (context, state) {
            _ensureHomeBindings();
            return SizedBox();
          },
        ),

        GoRoute(
          path: MainNav.createUser.path,
          builder: (context, state) {
            _ensureHomeBindings();
            return SizedBox();
          },
        ),
      ],
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: DialogNav.confirm.path,
      pageBuilder: (BuildContext context, GoRouterState state) {
        return DialogPage(
          builder: (_) =>
              ConfirmDialog(args: state.extra as TitleMessageArgument?),
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: DialogNav.ok.path,
      pageBuilder: (BuildContext context, GoRouterState state) {
        return DialogPage(
          builder: (_) => OkDialog(args: state.extra as TitleMessageArgument?),
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: DialogNav.comparing.path,
      pageBuilder: (BuildContext context, GoRouterState state) {
        return DialogPage(
          builder: (_) =>
              ComparingDialog(args: state.extra as ComparingArgument?),
        );
      },
    ),
  ],
  errorBuilder: (context, state) {
    return NotFoundPage(path: state.uri.toString());
  },
  debugLogDiagnostics: true,
);
