import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/history_controller.dart';
import '../../config/app_theme.dart';
import '../../utils/currency_format.dart';
import '../../widgets/empty_data.dart';
import '../../models/transaction_model.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HistoryController()..loadHistory(),
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          title: const Text("Riwayat Transaksi"),
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          actions: [
            // Tombol Refresh di Pojok Kanan Atas
            Consumer<HistoryController>(
              builder: (context, ctrl, _) => IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => ctrl.loadHistory(),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            _buildFilterHeader(context),
            Expanded(
              child: Consumer<HistoryController>(
                builder: (context, ctrl, child) {
                  if (ctrl.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (ctrl.transactions.isEmpty) {
                    return const EmptyData(
                      message: "Tidak ada transaksi pada periode ini",
                      icon: Icons.date_range_outlined,
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: ctrl.transactions.length,
                    itemBuilder: (ctx, i) {
                      final item = ctrl.transactions[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          onTap: () => _showDetailDialog(context, item),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 8,
                          ),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.seedColor.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.receipt,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          title: Text(
                            item.invoiceNumber,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            item.createdAt,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                          trailing: Text(
                            CurrencyFormat.convertToIdr(item.totalAmount, 0),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.green, // Warna uang hijau
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDatePicker(
    BuildContext context,
    HistoryController ctrl,
  ) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: const Color.from(
              alpha: 1,
              red: 0.082,
              green: 0.396,
              blue: 0.753,
            ),
            colorScheme: ColorScheme.light(primary: AppTheme.primaryColor),
          ),
          child: child!,
        );
      },
    );

    // Jika user jadi memilih (tidak cancel), baru lapor ke Controller
    if (picked != null) {
      ctrl.applyDateFilter(picked);
    }
  }

  // Widget Terpisah untuk Header Filter
  Widget _buildFilterHeader(BuildContext context) {
    return Consumer<HistoryController>(
      builder: (context, ctrl, _) {
        return Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Periode Laporan",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Text(
                      ctrl.filterStatusText,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              // Tombol Reset (Hanya muncul jika ada filter)
              if (ctrl.selectedDateRange != null)
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  tooltip: "Reset Filter",
                  onPressed: ctrl.resetFilter,
                ),
              // Tombol Pilih Tanggal
              ElevatedButton.icon(
                onPressed: () => _showDatePicker(context, ctrl),
                icon: const Icon(Icons.calendar_month, size: 18),
                label: const Text("Pilih Tanggal"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontSize: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

void _showDetailDialog(BuildContext context, TransactionModel transaction) {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Column(
          children: [
            const Text(
              "Detail Transaksi",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              transaction.invoiceNumber,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            // Agar bisa discroll jika barang banyak
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Header
                _buildDetailRow("ID Transaksi", "#${transaction.id}"),
                _buildDetailRow("Tanggal", transaction.createdAt),
                const Divider(),
                const Text(
                  "Barang yang dibeli:",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                // List Barang (Looping)
                ...transaction.items.map((item) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.productName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "${item.qty} x ${CurrencyFormat.convertToIdr(item.price, 0)}",
                            ),
                            Text(
                              CurrencyFormat.convertToIdr(item.subtotal, 0),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          "ID Produk: ${item.productId}",
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),

                const Divider(),
                // Total Akhir
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "TOTAL BAYAR",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      CurrencyFormat.convertToIdr(transaction.totalAmount, 0),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tutup"),
          ),
          // Opsional: Tombol Cetak Ulang Struk
          ElevatedButton.icon(
            onPressed: () {
              // Logic cetak struk ulang bisa ditaruh sini nanti
              Navigator.pop(context);
            },
            icon: const Icon(Icons.print, size: 16),
            label: const Text("Cetak Ulang"),
          ),
        ],
      );
    },
  );
}

// Helper kecil untuk baris text
Widget _buildDetailRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    ),
  );
}
