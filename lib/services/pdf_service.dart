import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/product_model.dart';
import 'security_service.dart';

class PdfService {
  // 1. Cetak Satuan (Kertas Roll) - Dialog UI
  Future<void> printWithDialog(BuildContext context, Product product) async {
    TextEditingController qtyController = TextEditingController(text: "1");

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Cetak Label Satuan"),
        content: TextField(
          controller: qtyController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "Jumlah Stiker",
            suffixText: "pcs",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              int qty = int.tryParse(qtyController.text) ?? 1;
              _generatePdfRoll([product], qty);
            },
            child: const Text("CETAK"),
          ),
        ],
      ),
    );
  }

  // 2. Cetak Massal (Kertas A4 - Grid)
  Future<void> printBulkLabels(List<Product> products) async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(15),
        build: (pw.Context context) {
          return [
            pw.GridView(
              crossAxisCount: 5,
              childAspectRatio: 0.8,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: products
                  .map((p) => _buildSticker(p, isMini: true))
                  .toList(),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Label-Massal-A4',
    );
  }

  // Internal: Generator Kertas Roll
  Future<void> _generatePdfRoll(List<Product> products, int qty) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(5),
        build: (pw.Context context) {
          return pw.Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(
              qty,
              (index) => _buildSticker(products[0], isMini: false),
            ),
          );
        },
      ),
    );
    await Printing.layoutPdf(
      onLayout: (format) => doc.save(),
      name: 'Label-Roll',
    );
  }

  // Desain Stiker (Bisa Mini/Normal)
  pw.Widget _buildSticker(Product product, {required bool isMini}) {
    double size = isMini ? 40 : 60;
    double fontSize = isMini ? 7 : 9;

    return pw.Container(
      width: isMini ? null : 120,
      padding: const pw.EdgeInsets.all(4),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey, width: 0.5),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          pw.Text(
            "Nanda Cell",
            style: pw.TextStyle(
              fontSize: fontSize,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.BarcodeWidget(
            barcode: pw.Barcode.qrCode(),
            data: SecurityService.encryptData(product.code),
            width: size,
            height: size,
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            product.name,
            style: pw.TextStyle(fontSize: fontSize),
            textAlign: pw.TextAlign.center,
            maxLines: 2,
            overflow: pw.TextOverflow.clip,
          ),
        ],
      ),
    );
  }
}
