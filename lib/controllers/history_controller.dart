import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/api_service.dart';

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
    loadHistory();
  }

  void resetFilter() {
    selectedDateRange = null;
    loadHistory();
  }

  String get filterStatusText {
    if (selectedDateRange == null) {
      return 'Menampilkan 50 Transaksi Terakhir';
    }

    final start = _formatDate(selectedDateRange!.start);
    final end = _formatDate(selectedDateRange!.end);

    return 'Filter: $start - $end';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}';
  }
}
