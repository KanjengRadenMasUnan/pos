import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/transaction_model.dart';
import '../utils/date_format.dart';

class HistoryController extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<TransactionModel> transactions = [];
  bool isLoading = true;
  DateTimeRange? selectedDateRange;

  void loadHistory() async {
    isLoading = true;
    notifyListeners();

    transactions = await _api.getTransactionHistory(
      startDate: selectedDateRange?.start,
      endDate: selectedDateRange?.end,
    );

    isLoading = false;
    notifyListeners();
  }

  void applyDateFilter(DateTimeRange range) {
    selectedDateRange = range;
    loadHistory(); // Panggil API ulang
  }

  void resetFilter() {
    selectedDateRange = null;
    loadHistory();
  }

  // Helper untuk teks di UI
  String get filterStatusText {
    if (selectedDateRange == null) return "Menampilkan 50 Transaksi Terakhir";
    // Format sederhana manual atau pakai DateFormatHelper
    String start =
        "${selectedDateRange!.start.day}/${selectedDateRange!.start.month}";
    String end =
        "${selectedDateRange!.end.day}/${selectedDateRange!.end.month}";
    return "Filter: $start - $end";
  }
}
