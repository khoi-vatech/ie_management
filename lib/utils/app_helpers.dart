import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'date_range_picker_stub.dart'
    if (dart.library.html) 'date_range_picker_web.dart';
import '../entities/data_error.dart';
import 'go_router.dart';

class AppHelpers {
  AppHelpers._();
  // static Future<void> showErrorSnackBar({
  //   String? title,
  //   String? message,
  // }) async {
  //   if (!Get.isSnackbarOpen) {
  //     Get.snackbar(
  //       title ?? '',
  //       message ?? '',
  //       snackPosition: SnackPosition.BOTTOM,
  //       backgroundColor: Colors.red,
  //       colorText: Colors.white,
  //       margin: const EdgeInsets.all(16),
  //       boxShadows: [
  //         BoxShadow(
  //           color: Colors.black.withAlpha((.3 * 255).round()),
  //           blurRadius: 2,
  //           offset: const Offset(0, 2),
  //           spreadRadius: 2,
  //         ),
  //       ],
  //       duration: const Duration(seconds: 2),
  //     );
  //   }
  // }

  // static Future<void> showWarningSnackBar({
  //   String? title,
  //   String? message,
  // }) async {
  //   if (!Get.isSnackbarOpen) {
  //     Get.snackbar(
  //       title ?? '',
  //       message ?? '',
  //       snackPosition: SnackPosition.BOTTOM,
  //       backgroundColor: Colors.yellow,
  //       colorText: Colors.black,
  //       margin: const EdgeInsets.all(16),
  //       boxShadows: [
  //         BoxShadow(
  //           color: Colors.black.withAlpha((.3 * 255).round()),
  //           blurRadius: 2,
  //           offset: const Offset(0, 2),
  //           spreadRadius: 2,
  //         ),
  //       ],
  //       duration: const Duration(seconds: 2),
  //     );
  //   }
  // }

  // static Future<void> showSuccessSnackBar({
  //   String? title,
  //   String? message,
  // }) async {
  //   if (!Get.isSnackbarOpen) {
  //     Get.snackbar(
  //       title ?? '',
  //       message ?? '',
  //       snackPosition: SnackPosition.BOTTOM,
  //       backgroundColor: Colors.green,
  //       colorText: Colors.white,
  //       margin: const EdgeInsets.all(16),
  //       boxShadows: [
  //         BoxShadow(
  //           color: Colors.black.withAlpha((.3 * 255).round()),
  //           blurRadius: 2,
  //           offset: const Offset(0, 2),
  //           spreadRadius: 2,
  //         ),
  //       ],
  //       duration: const Duration(seconds: 2),
  //     );
  //   }
  // }

  // static Future<bool> showConfirmationDialog({
  //   required String title,
  //   required String message,
  // }) async {
  //   final result = await Get.dialog<bool>(
  //     AlertDialog(
  //       title: Text(title),
  //       content: Text(message),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Get.back(result: false),
  //           child: const Text('Không'),
  //         ),
  //         ElevatedButton(
  //           style: ElevatedButton.styleFrom(
  //             side: const BorderSide(
  //               width: 1.0,
  //             ),
  //           ),
  //           onPressed: () => Get.back(result: true),
  //           child: const Text('Có'),
  //         )
  //       ],
  //     ),
  //   );
  //   return result ?? false;
  // }

  static Future<DateTime?> pickDate({
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
  }) async {
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null) return null;
    return showDatePickerPlatform(
      context: ctx,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
  }

  static Future<DateTimeRange<DateTime>?> pickDateRange({
    DateTimeRange? initialDateRange,
    DateTime? firstDate,
    DateTime? lastDate,
  }) async {
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null) return null;
    return showDateRangePickerPlatform(
      context: ctx,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: initialDateRange,
    );
  }

  static Either<DataError, T>? isAuthorized<T>(String? token) {
    if (token?.isEmpty ?? true) {
      return left(DataError(false, 401));
    }
    return null;
  }

  static String? validateLicense(String seriNo) {
    String lastDigits = seriNo.substring(seriNo.length - 6);
    int? last = int.tryParse(lastDigits);
    if (last == null) {
      return null;
    }

    int licenseKey = last * 389 + 206179;

    return licenseKey.toString();
  }
}
