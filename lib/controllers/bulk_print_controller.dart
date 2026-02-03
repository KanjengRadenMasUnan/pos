import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Untuk HapticFeedback
import '../services/api_service.dart';
import '../services/pdf_service.dart';
import '../models/product_model.dart';

class BulkPrintController extends ChangeNotifier {
  final ApiService _api = ApiService();
  final PdfService _pdfService = PdfService();

  // --- State ---
  List<Product> _allProducts = [];
  List<Product> filteredProducts = [];
  bool isLoading = true;

  // Key: Product ID, Value: Jumlah Cetak
  // Contoh: { 101: 5, 102: 10 } -> ID 101 cetak 5 lembar
  Map<int, int> printQuantities = {};

  // --- Logic ---

  void loadProducts() async {
    isLoading = true;
    notifyListeners();

    _allProducts = await _api.getAllProducts();
    filteredProducts = _allProducts;

    isLoading = false;
    notifyListeners();
  }

  void search(String query) {
    if (query.isEmpty) {
      filteredProducts = _allProducts;
    } else {
      filteredProducts = _allProducts.where((p) {
        return p.name.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
    notifyListeners();
  }

  // Tambah Qty Cetak
  void incrementQty(int productId) {
    HapticFeedback.lightImpact();
    int current = printQuantities[productId] ?? 0;
    printQuantities[productId] = current + 1;
    notifyListeners();
  }

  // Kurang Qty Cetak
  void decrementQty(int productId) {
    int current = printQuantities[productId] ?? 0;
    if (current > 0) {
      HapticFeedback.lightImpact();
      printQuantities[productId] = current - 1;
      notifyListeners();
    }
  }

  // Hitung Total Lembar (Untuk UI di bawah)
  int getTotalStickers() {
    int total = 0;
    printQuantities.forEach((key, value) {
      total += value;
    });
    return total;
  }

  // Eksekusi Cetak PDF
  Future<void> printSelected(BuildContext context) async {
    int total = getTotalStickers();
    if (total == 0) return;

    isLoading = true;
    notifyListeners();

    try {
      List<Product> itemsToPrint = [];

      // Konversi Map ID -> List Object Product yang diulang-ulang
      printQuantities.forEach((productId, qty) {
        if (qty > 0) {
          try {
            Product p = _allProducts.firstWhere(
              (element) => element.id == productId,
            );
            for (int i = 0; i < qty; i++) {
              itemsToPrint.add(p);
            }
          } catch (e) {
            print("Skip: ID $productId tidak ditemukan.");
          }
        }
      });

      if (itemsToPrint.isEmpty) throw Exception("List kosong.");

      // Panggil PDF Service
      await _pdfService.printBulkLabels(itemsToPrint);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal: $e"), backgroundColor: Colors.red),
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
