import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../views/auth/login_page.dart';
import '../views/create/item/create_item_page.dart';
import '../views/create/store/create_store_page.dart';
import '../views/create/user/create_user_page.dart';
import '../views/home/home_page.dart';
import '../views/inventory/inventory_page.dart';
import '../views/report/report_page.dart';

enum MainNav {
  login,
  home,
  report,
  inventory,
  create,
  createItem,
  createStore,
  createUser;

  String get path => switch (this) {
    MainNav.login => '/login',
    MainNav.home => '/home',
    MainNav.report => '/report',
    MainNav.inventory => '/inventory',
    MainNav.create => '/create',
    MainNav.createItem => '/create/item',
    MainNav.createStore => '/create/store',
    MainNav.createUser => '/create/user',
  };

  String get name => switch (this) {
    MainNav.login => 'Login',
    MainNav.home => 'Home',
    MainNav.report => 'Report',
    MainNav.inventory => 'Inventory',
    MainNav.create => 'Create Data',
    MainNav.createItem => 'Hàng hoá (Item)',
    MainNav.createStore => 'Cửa hàng (Store)',
    MainNav.createUser => 'Người dùng (User)',
  };

  int get bodyIndex {
    Map<MainNav, int> indexMap = {
      MainNav.home: -1,
      MainNav.login: -1,
      MainNav.report: 0,
      MainNav.inventory: 1,
      MainNav.create: -1,
      MainNav.createItem: 2,
      MainNav.createStore: 3,
      MainNav.createUser: 4,
    };
    return indexMap[this] ?? -1;
  }

  static MainNav? fromBodyIndex(int index) {
    return MainNav.values.firstWhereOrNull((nav) => nav.bodyIndex == index);
  }

  static MainNav fromPath(String path) {
    return MainNav.values.firstWhere(
      (nav) => nav.path.startsWith(path),
      orElse: () => MainNav.login,
    );
  }

  static Widget getBodyByNav(MainNav nav) {
    switch (nav) {
      case MainNav.home:
        return HomePage();
      case MainNav.login:
        return LoginPage();
      case MainNav.report:
        return ReportPage();
      case MainNav.inventory:
        return InventoryPage();
      case MainNav.createItem:
        return CreateItemPage();
      case MainNav.createStore:
        return CreateStorePage();
      case MainNav.createUser:
        return CreateUserPage();
      default:
        return SizedBox();
    }
  }
}

enum DialogNav {
  ok,
  confirm,
  comparing;

  String get path => switch (this) {
    DialogNav.ok => '/ok-dialog',
    DialogNav.confirm => '/confirm-dialog',
    DialogNav.comparing => '/comparing-dialog',
  };
}

enum ViewMode {
  detailed,
  summarriedByItem,
  summarriedByRegion;

  String get name => switch (this) {
    ViewMode.summarriedByItem => 'Sum by Item',
    ViewMode.summarriedByRegion => 'Sum by Region',
    ViewMode.detailed => 'Detailed',
  };
}

enum SamplingMode {
  byRegion,
  byItem;

  String get name => switch (this) {
    SamplingMode.byItem => 'By Item',
    SamplingMode.byRegion => 'By Region',
  };
}

enum PopupMenuOption {
  exportCsv,
  exportReport,
  exportPdf;

  String get name => switch (this) {
    PopupMenuOption.exportCsv => 'Export CSV',
    PopupMenuOption.exportReport => 'Export Report',
    PopupMenuOption.exportPdf => 'Export PDF',
  };
}

enum PageDirection { next, prev }
