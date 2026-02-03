import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/bulk_print_controller.dart';
import '../../config/app_theme.dart';

class BulkPrintPage extends StatelessWidget {
  const BulkPrintPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BulkPrintController()..loadProducts(),
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          title: const Text("Cetak Label Massal"),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
        ),
        body: Column(
          children: [
            // Search Bar
            Container(
              padding: const EdgeInsets.all(20),
              color: Colors.white,
              child: Consumer<BulkPrintController>(
                builder: (_, ctrl, __) => TextField(
                  decoration: const InputDecoration(
                    hintText: "Cari barang...",
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: ctrl.search,
                ),
              ),
            ),

            // Grid Barang
            Expanded(
              child: Consumer<BulkPrintController>(
                builder: (context, ctrl, child) {
                  if (ctrl.isLoading)
                    return const Center(child: CircularProgressIndicator());

                  return ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: ctrl.filteredProducts.length,
                    itemBuilder: (ctx, i) {
                      final product = ctrl.filteredProducts[i];
                      int qty = ctrl.printQuantities[product.id] ?? 0;
                      bool isSelected = qty > 0;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: isSelected
                              ? Border.all(color: Colors.green, width: 2)
                              : null,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Icon(
                                Icons.qr_code,
                                size: 40,
                                color: isSelected ? Colors.green : Colors.grey,
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "Stok: ${product.stock}",
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Qty Controls
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove),
                                    onPressed: () =>
                                        ctrl.decrementQty(product.id),
                                  ),
                                  Text(
                                    "$qty",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add),
                                    onPressed: () =>
                                        ctrl.incrementQty(product.id),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // Bottom Bar Action
            Consumer<BulkPrintController>(
              builder: (context, ctrl, _) {
                int total = ctrl.getTotalStickers();
                return Container(
                  padding: const EdgeInsets.all(20),
                  color: Colors.white,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Total Label:",
                              style: TextStyle(color: Colors.grey),
                            ),
                            Text(
                              "$total Lembar",
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.print),
                        label: const Text("CETAK PDF"),
                        onPressed: total > 0
                            ? () => ctrl.printSelected(context)
                            : null,
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
