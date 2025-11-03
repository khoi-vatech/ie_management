import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import 'core/log.dart';
import 'my_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await clearSWAndCacheIfAny();
  runMyApp();
}

Future<void> clearSWAndCacheIfAny() async {
  if (!(web.window.navigator.hasProperty('serviceWorker'.toJS)).toDart) return;

  try {
    logger.d('🧹 Checking for service workers and caches to clear...');

    // --- Xóa tất cả cache ---
    try {
      final jsKeys = await web.window.caches
          .keys()
          .toDart; // JSPromise<JSArray<JSString>>
      final cacheKeys = jsKeys.toDart.map((e) => e.toDart).toList();

      for (final key in cacheKeys) {
        final jsBool = await web.window.caches
            .delete(key)
            .toDart; // JSPromise<JSBoolean>
        final deleted = jsBool.toDart;
        if (deleted) {
          logger.d('🗑️ Cache deleted: $key');
        }
      }
    } catch (e) {
      logger.e('⚠️ Error clearing cache: $e');
    }

    // --- Hủy đăng ký service workers ---
    try {
      final sw = web.window.navigator.serviceWorker;
      final jsRegs = await sw.getRegistrations().toDart;
      for (final reg in jsRegs.toDart) {
        final jsBool = await reg.unregister().toDart;
        final ok = jsBool.toDart;
        if (ok) {
          logger.d('✅ Service worker unregistered: ${reg.scope}');
        }
      }
    } catch (e) {
      logger.e('⚠️ Error unregistering service workers: $e');
    }

    logger.d('✨ All service workers and caches cleared (if any).');
  } catch (e) {
    logger.e('❌ Unexpected error in clearSWAndCacheIfAny: $e');
  }
}
