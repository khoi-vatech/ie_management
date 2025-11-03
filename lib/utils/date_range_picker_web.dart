import 'package:universal_html/html.dart' as html;
import 'package:flutter/material.dart';

Future<DateTime?> showDatePickerPlatform({
  required BuildContext context,
  DateTime? firstDate,
  DateTime? lastDate,
  DateTime? initialDate,
}) async {
  // Thêm entry "ảo" vào browser history, không đổi URL
  html.window.history.pushState(null, '', html.window.location.href);
  final nav = Navigator.of(context, rootNavigator: true);

  // Lắng nghe sự kiện back
  final sub = html.window.onPopState.listen((event) {
    if (nav.canPop()) {
      nav.pop();
    }
  });

  // Mở picker
  final picked = await showDatePicker(
    context: nav.context,
    firstDate: firstDate ?? DateTime(2000),
    lastDate: lastDate ?? DateTime(2100),
    initialDate: initialDate ?? DateTime.now(),
    useRootNavigator: true,
    barrierDismissible: false,
    builder: (context, child) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 500, maxHeight: 600),
            child: Theme(
              data: Theme.of(context).copyWith(
                textButtonTheme: TextButtonThemeData(
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    backgroundColor: Colors.transparent,
                  ),
                ),
              ),
              child: child!,
            ),
          ),
        ],
      );
    },
  );

  // Huỷ listener
  await sub.cancel();
  // Xoá entry ảo (URL giữ nguyên)
  html.window.history.back();

  return picked;
}

Future<DateTimeRange?> showDateRangePickerPlatform({
  required BuildContext context,
  DateTime? firstDate,
  DateTime? lastDate,
  DateTimeRange? initialDateRange,
}) async {
  // Thêm entry "ảo" vào browser history, không đổi URL
  html.window.history.pushState(null, '', html.window.location.href);
  final nav = Navigator.of(context, rootNavigator: true);

  // Lắng nghe sự kiện back
  final sub = html.window.onPopState.listen((event) {
    if (nav.canPop()) {
      nav.pop();
    }
  });

  // Mở picker
  final picked = await showDateRangePicker(
    context: nav.context,
    firstDate: firstDate ?? DateTime(2000),
    lastDate: lastDate ?? DateTime(2100),
    initialDateRange: initialDateRange,
    useRootNavigator: true,
    barrierDismissible: false,
    builder: (context, child) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 400, maxHeight: 600),
            child: Theme(
              data: Theme.of(context).copyWith(
                textButtonTheme: TextButtonThemeData(
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    backgroundColor: Colors.transparent,
                  ),
                ),
              ),
              child: child!,
            ),
          ),
        ],
      );
    },
  );

  // Huỷ listener
  await sub.cancel();
  // Xoá entry ảo (URL giữ nguyên)
  html.window.history.back();

  return picked;
}
