import 'package:flutter/services.dart';

class DecimalInputFormatter extends TextInputFormatter {
  final double maxValue;
  final double minValue;
  DecimalInputFormatter({this.maxValue = 1, this.minValue = -1});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final RegExp regex = RegExp(r'^-?\d*\.?\d*$');
    if (regex.hasMatch(newValue.text)) {
      double enteredValue = double.tryParse(newValue.text) ?? 0.0;
      if (enteredValue <= maxValue && enteredValue >= minValue) {
        return newValue;
      }
    }
    return oldValue;
  }
}

class DoubleInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // Allow empty string
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Allow valid double values with an optional negative sign
    final newText = newValue.text;

    // Regular expression to match a valid double value with optional negative sign
    final doubleRegex = RegExp(r'^-?\d*\.?\d*$');

    if (doubleRegex.hasMatch(newText)) {
      return newValue;
    }

    // If input is invalid, keep the old value
    return oldValue;
  }
}
