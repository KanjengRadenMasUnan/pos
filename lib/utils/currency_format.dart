import 'package:intl/intl.dart';

class CurrencyFormat {
  /// Mengubah angka menjadi format Rupiah.
  /// Contoh: 50000 -> "Rp 50.000"
  static String convertToIdr(dynamic number, int decimalDigit) {
    NumberFormat currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: decimalDigit,
    );
    return currencyFormatter.format(number);
  }

  /// Helper untuk mengubah string "Rp 50.000" kembali ke integer bersih (50000)
  /// Berguna saat parse input dari TextField
  static int parseIdr(String formattedString) {
    String clean = formattedString.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(clean) ?? 0;
  }
}
