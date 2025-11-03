// lib/web_nav_guard.dart
import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
// universal_html thay cho dart:html
import 'package:universal_html/html.dart' as html;

/// Chặn back/forward trên web:
/// - CSS overscroll
/// - Wheel ngang (trackpad swipe)
/// - History guard (popstate -> go(1))
/// - Key guard (Alt+←/→, Backspace ngoài input)
class WebNavGuard {
  static bool _enabled = false;
  static StreamSubscription<html.PopStateEvent>? _popSub;
  static html.EventListener? _wheelListener;
  static html.EventListener? _keyListener;

  static void enable() {
    if (!kIsWeb || _enabled) return;
    _enabled = true;

    _applyCssOverscrollGuard();
    _attachWheelGuard();
    _attachKeyGuard();

    // Đẩy state mồi
    _safePushCurrent();

    // Khi back/forward xảy ra -> đưa trở lại
    _popSub = html.window.onPopState.listen((event) {
      // gọi ngay
      _goForwardSafe();
      // và lặp lại ở microtask để “đè” các case vuốt nhanh
      scheduleMicrotask(_goForwardSafe);
      // hoặc dùng Timer zero-delay nếu muốn:
      Timer(Duration.zero, _goForwardSafe);
    });
  }

  static void disable() {
    if (!kIsWeb || !_enabled) return;
    _enabled = false;

    _popSub?.cancel();
    _popSub = null;

    if (_wheelListener != null) {
      html.window.removeEventListener('wheel', _wheelListener!, true);
      _wheelListener = null;
    }
    if (_keyListener != null) {
      html.window.removeEventListener('keydown', _keyListener!, true);
      _keyListener = null;
    }
  }

  static void _applyCssOverscrollGuard() {
    try {
      final docEl = html.document.documentElement;
      final body = html.document.body;
      docEl?.style.setProperty('overscroll-behavior-x', 'none');
      body?.style.setProperty('overscroll-behavior-x', 'none');
      // Nếu muốn chặn cả dọc:
      // docEl?.style.setProperty('overscroll-behavior', 'none');
      // body?.style.setProperty('overscroll-behavior', 'none');
    } catch (_) {}
  }

  static void _attachWheelGuard() {
    _wheelListener = (html.Event e) {
      if (e is html.WheelEvent) {
        final dx = e.deltaX.abs();
        final dy = e.deltaY.abs();
        // chủ yếu theo trục X => coi là gesture điều hướng
        if (dx > dy && dx > 5) {
          // universal_html không expose options passive,
          // nhưng preventDefault vẫn có tác dụng trên nhiều trình duyệt khi lắng nghe ở window.
          e.preventDefault();
          e.stopImmediatePropagation();
        }
      }
    };
    // capture=true để đón sự kiện sớm
    html.window.addEventListener('wheel', _wheelListener!, true);
  }

  static void _attachKeyGuard() {
    _keyListener = (html.Event e) {
      if (e is html.KeyboardEvent) {
        final tag = (e.target is html.Element)
            ? (e.target as html.Element).tagName.toLowerCase()
            : '';
        final isInput =
            tag == 'input' ||
            tag == 'textarea' ||
            tag == 'select' ||
            ((e.target is html.Element) &&
                ((e.target as html.Element).isContentEditable == true));

        // Alt+ArrowLeft / Alt+ArrowRight
        if (e.altKey && (e.key == 'ArrowLeft' || e.key == 'ArrowRight')) {
          e.preventDefault();
          e.stopImmediatePropagation();
          return;
        }
        // Backspace điều hướng lùi (khi không trong input)
        if (!isInput && e.key == 'Backspace') {
          e.preventDefault();
          e.stopImmediatePropagation();
          return;
        }
      }
    };
    html.window.addEventListener('keydown', _keyListener!, true);
  }

  static void _safePushCurrent() {
    try {
      final href = html.window.location.href;
      html.window.history.pushState({'guard': true}, '', href);
    } catch (_) {}
  }

  static void _goForwardSafe() {
    try {
      html.window.history.go(1);
    } catch (_) {}
  }
}
