import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  static const separator = '.'; // Karakter pemisah ribuan

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Jika input kosong, biarkan kosong
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Hapus karakter selain angka
    String cleanText = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    // Parse ke integer
    int value = int.tryParse(cleanText) ?? 0;

    // Format ulang dengan titik
    final formatter = NumberFormat('#,###', 'id_ID');
    String newText = formatter.format(value).replaceAll(',', separator);

    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
