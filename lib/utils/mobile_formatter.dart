import 'package:flutter/services.dart';

class MobileFormatter extends TextInputFormatter {
  List<int>? format;

  MobileFormatter(this.format);

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;
    format ??= [2, 3, 4];

    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }

    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      var nonZeroIndex = i + 1;
      int accumulate = 0;
      for (int i = 0; i < format!.length; i++) {
        accumulate = accumulate + format![i];
        if (nonZeroIndex == accumulate && nonZeroIndex != text.length) {
          buffer.write(
              ' '); // Replace this with anything you want to put after each 4 numbers
        }
      }
    }

    var string = buffer.toString();
    return newValue.copyWith(
        text: string,
        selection: TextSelection.collapsed(offset: string.length));
  }
}
