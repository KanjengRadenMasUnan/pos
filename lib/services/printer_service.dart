import 'package:flutter/material.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:intl/intl.dart';

import '../models/cart_item_model.dart';

class PrinterService {
  // ====================
  // Connection Methods
  // ====================

  Future<bool> checkConnection() async {
    return await PrintBluetoothThermal.bluetoothEnabled;
  }

  Future<List<BluetoothInfo>> getPairedDevices() async {
    return await PrintBluetoothThermal.pairedBluetooths;
  }

  Future<bool> connect(String macAddress) async {
    try {
      final isConnected = await PrintBluetoothThermal.connectionStatus;
      if (isConnected) return true;

      return await PrintBluetoothThermal.connect(macPrinterAddress: macAddress);
    } catch (_) {
      return false;
    }
  }

  // ====================
  // Printing Methods
  // ====================

  Future<void> printReceipt({
    required String invoiceNumber,
    required List<CartItem> items,
    required int totalAmount,
  }) async {
    final isConnected = await PrintBluetoothThermal.connectionStatus;

    if (!isConnected) {
      throw Exception('Printer belum terhubung');
    }

    final bytes = await _generateReceiptBytes(
      invoiceNumber: invoiceNumber,
      items: items,
      totalAmount: totalAmount,
    );

    await PrintBluetoothThermal.writeBytes(bytes);
  }

  // ====================
  // Private Helpers
  // ====================

  Future<List<int>> _generateReceiptBytes({
    required String invoiceNumber,
    required List<CartItem> items,
    required int totalAmount,
  }) async {
    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm58, profile);
    final bytes = <int>[];

    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    // Header Section
    bytes.addAll(_buildHeader(generator));

    // Invoice Information
    bytes.addAll(_buildInvoiceInfo(generator, invoiceNumber));

    // Items List
    bytes.addAll(_buildItemsList(generator, items));

    // Total Section
    bytes.addAll(_buildTotalSection(generator, currencyFormatter, totalAmount));

    // Footer
    bytes.addAll(_buildFooter(generator));

    return bytes;
  }

  List<int> _buildHeader(Generator generator) {
    final bytes = <int>[];

    bytes.addAll(
      generator.text(
        'NANDA CELL',
        styles: const PosStyles(
          align: PosAlign.center,
          bold: true,
          height: PosTextSize.size2,
          width: PosTextSize.size2,
        ),
      ),
    );

    bytes.addAll(
      generator.text(
        'Pusat Accessories & Service',
        styles: const PosStyles(align: PosAlign.center),
      ),
    );

    bytes.addAll(generator.hr());

    return bytes;
  }

  List<int> _buildInvoiceInfo(Generator generator, String invoiceNumber) {
    final bytes = <int>[];

    bytes.addAll(generator.text('No: $invoiceNumber'));

    bytes.addAll(
      generator.text(
        'Tgl: ${DateFormat('dd-MM-yyyy HH:mm').format(DateTime.now())}',
      ),
    );

    bytes.addAll(generator.hr());

    return bytes;
  }

  List<int> _buildItemsList(Generator generator, List<CartItem> items) {
    final bytes = <int>[];

    for (final item in items) {
      bytes.addAll(
        generator.text(item.product.name, styles: const PosStyles(bold: true)),
      );

      bytes.addAll(
        generator.row([
          PosColumn(text: '${item.qty} x ${item.product.price}', width: 7),
          PosColumn(
            text: '${item.qty * item.product.price}',
            width: 5,
            styles: const PosStyles(align: PosAlign.right),
          ),
        ]),
      );
    }

    bytes.addAll(generator.hr());

    return bytes;
  }

  List<int> _buildTotalSection(
    Generator generator,
    NumberFormat currencyFormatter,
    int totalAmount,
  ) {
    final bytes = <int>[];

    bytes.addAll(
      generator.row([
        PosColumn(
          text: 'TOTAL',
          width: 6,
          styles: const PosStyles(bold: true, height: PosTextSize.size2),
        ),
        PosColumn(
          text: currencyFormatter.format(totalAmount),
          width: 6,
          styles: const PosStyles(
            align: PosAlign.right,
            bold: true,
            height: PosTextSize.size2,
          ),
        ),
      ]),
    );

    bytes.addAll(generator.hr());

    return bytes;
  }

  List<int> _buildFooter(Generator generator) {
    final bytes = <int>[];

    bytes.addAll(
      generator.text(
        'Terima Kasih',
        styles: const PosStyles(align: PosAlign.center),
      ),
    );

    bytes.addAll(generator.feed(2));
    bytes.addAll(generator.cut());

    return bytes;
  }
}
