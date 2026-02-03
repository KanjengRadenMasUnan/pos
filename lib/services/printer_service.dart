import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:intl/intl.dart';
import '../models/cart_item_model.dart';

class PrinterService {
  // Cek Status Bluetooth HP
  Future<bool> checkConnection() async {
    return await PrintBluetoothThermal.bluetoothEnabled;
  }

  // Ambil Device yang sudah Pairing
  Future<List<BluetoothInfo>> getPairedDevices() async {
    return await PrintBluetoothThermal.pairedBluetooths;
  }

  // Konek ke Printer
  Future<bool> connect(String macAddress) async {
    bool already = await PrintBluetoothThermal.connectionStatus;
    if (already) return true;
    return await PrintBluetoothThermal.connect(macPrinterAddress: macAddress);
  }

  // Fungsi Cetak Struk
  Future<void> printStruk(
    String invoice,
    List<CartItem> items,
    int total,
  ) async {
    bool isConnected = await PrintBluetoothThermal.connectionStatus;
    if (!isConnected) return;

    List<int> bytes = await _generateTicket(invoice, items, total);
    await PrintBluetoothThermal.writeBytes(bytes);
  }

  // Desain Struk (Internal)
  Future<List<int>> _generateTicket(
    String invoice,
    List<CartItem> items,
    int total,
  ) async {
    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm58, profile);
    List<int> bytes = [];

    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    // Header
    bytes += generator.text(
      'NANDA CELL',
      styles: const PosStyles(
        align: PosAlign.center,
        bold: true,
        height: PosTextSize.size2,
        width: PosTextSize.size2,
      ),
    );
    bytes += generator.text(
      'Pusat Accessories & Service',
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += generator.hr();

    // Info
    bytes += generator.text('No: $invoice');
    bytes += generator.text(
      'Tgl: ${DateFormat('dd-MM-yyyy HH:mm').format(DateTime.now())}',
    );
    bytes += generator.hr();

    // Barang
    for (var item in items) {
      bytes += generator.text(
        item.product.name,
        styles: const PosStyles(bold: true),
      );
      bytes += generator.row([
        PosColumn(text: '${item.qty} x ${item.product.price}', width: 7),
        PosColumn(
          text: '${item.qty * item.product.price}',
          width: 5,
          styles: const PosStyles(align: PosAlign.right),
        ),
      ]);
    }
    bytes += generator.hr();

    // Total
    bytes += generator.row([
      PosColumn(
        text: 'TOTAL',
        width: 6,
        styles: const PosStyles(bold: true, height: PosTextSize.size2),
      ),
      PosColumn(
        text: currency.format(total),
        width: 6,
        styles: const PosStyles(
          align: PosAlign.right,
          bold: true,
          height: PosTextSize.size2,
        ),
      ),
    ]);

    bytes += generator.hr();
    bytes += generator.text(
      'Terima Kasih',
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += generator.feed(2);
    bytes += generator.cut();

    return bytes;
  }
}
