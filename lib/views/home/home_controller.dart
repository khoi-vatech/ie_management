import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../views/create/user/create_user_controller.dart';
import '../../utils/app_enums.dart';
import '../create/item/create_item_controller.dart';
import '../create/store/create_store_controller.dart';
import '../inventory/inventory_controller.dart';
import '../report/report_controller.dart';

import '../../core/log.dart';
import '../../core/repos/local/local_storage_repo.dart';
import '../../core/repos/remote/auth_repo.dart';
import '../../entities/arguments/title_message_argument.dart';
import '../../utils/app_state.dart';

class HomeController extends GetxController {
  final AppState appState;
  final AuthRepo authRepo;
  final LocalStorageRepo localStorageRepo;
  final GlobalKey<ScaffoldState> scaffoldState = GlobalKey<ScaffoldState>();
  Rx<MainNav> focusedNav = MainNav.report.obs;

  Rxn<Widget> drawer = Rxn<Widget>();

  ValueNotifier<bool> isShowConfirmBeforeCloseDrawer = ValueNotifier(false);

  ValueNotifier<bool> isOpened = ValueNotifier(false);

  ValueNotifier<bool>? _guard;

  VoidCallback? _guardListener;

  HomeController({
    required this.appState,
    required this.authRepo,
    required this.localStorageRepo,
  });

  void setFocusedNav(MainNav nav) {
    focusedNav.value = nav;
  }

  @override
  Future<void> onInit() async {
    super.onInit();
    final reportController = Get.find<ReportController>();
    reportController.login();
  }

  @override
  void onClose() {
    _detachGuard();
    isShowConfirmBeforeCloseDrawer.dispose();
    isOpened.dispose();
    super.onClose();
  }

  void _detachGuard() {
    if (_guard != null && _guardListener != null) {
      _guard!.removeListener(_guardListener!);
    }
    _guard = null;
    _guardListener = null;
  }

  void logout(BuildContext context) async {
    await context.push(
      DialogNav.confirm.path,
      extra: TitleMessageArgument(
        title: 'Logout',
        message: 'Are you sure you want to logout?',
        onAction: () {
          appState.clear();
          localStorageRepo.logout();
          context.go(MainNav.login.path);
          Get.delete<HomeController>().then((_) {
            Get.delete<ReportController>();
            Get.delete<InventoryController>();
            Get.delete<CreateUserController>();
            Get.delete<CreateItemController>();
            Get.delete<CreateStoreController>();
          });
        },
      ),
    );
  }

  Future<void> onConfirmCloseDrawer(BuildContext context) async {
    logger.i('onConfirmCloseDrawer called');
    logger.i(
      'isShowConfirmBeforeCloseDrawer: ${isShowConfirmBeforeCloseDrawer.value}',
    );
    if (isShowConfirmBeforeCloseDrawer.value) {
      logger.i(
        'isShowConfirmBeforeCloseDrawer is true, showing confirmation dialog',
      );
      // Drawer đã bị đóng do người dùng hành động → mở lại ngay để không mất nội dung
      // rồi hỏi xác nhận.
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        logger.i('Re-opening drawer for confirmation');
        scaffoldState.currentState?.openEndDrawer();

        await context.push(
          DialogNav.confirm.path,
          extra: TitleMessageArgument(
            title: 'Unsaved Changes',
            message:
                'There are unsaved changes. Are you sure you want to close?',
            onAction: () {
              closeDrawer(); // user xác nhận → đóng thật
            },
          ),
        );
      });
      return;
    }
    closeDrawer();
  }

  void showDrawer(Widget drawer, {ValueNotifier<bool>? guard}) {
    _detachGuard();

    if (guard != null) {
      _guard = guard;

      // đồng bộ giá trị ban đầu
      isShowConfirmBeforeCloseDrawer.value = guard.value;

      // lắng nghe thay đổi từ SamplingWidget
      _guardListener = () {
        isShowConfirmBeforeCloseDrawer.value = guard.value;
        update(); // nếu bạn đang dùng GetBuilder cho UI
      };
      guard.addListener(_guardListener!);
    }

    this.drawer.value = drawer;
    scaffoldState.currentState?.openEndDrawer();
  }

  void closeDrawer() {
    isShowConfirmBeforeCloseDrawer.value = false;
    scaffoldState.currentState?.closeEndDrawer();
  }

  bool isShowDrawer() {
    return scaffoldState.currentState?.isEndDrawerOpen ?? false;
  }
}
