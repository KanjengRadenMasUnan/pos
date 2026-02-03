import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/cashier_controller.dart';
import 'package:smartcampus/providers/cart_provider.dart';

class SearchProductSheet extends StatefulWidget {
  const SearchProductSheet({super.key});

  @override
  State<SearchProductSheet> createState() => _SearchProductSheetState();
}

class _SearchProductSheetState extends State<SearchProductSheet> {
  String _query = "";

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<CashierController>(context, listen: false);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final allProducts = controller.allProducts;
    print("Jumlah Produk di Controller: ${allProducts.length}");

    final filteredList = _query.isEmpty
        ? allProducts
        : allProducts
              .where((p) => p.name.toLowerCase().contains(_query.toLowerCase()))
              .toList();

    return Container(
      // Atur tinggi sheet (misal 85% layar)
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // 1. Garis kecil di atas (pemanis)
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          // 2. Input Search
          TextField(
            autofocus: true, // Keyboard langsung muncul
            decoration: InputDecoration(
              hintText: "Cari nama barang...",
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: (val) {
              setState(() {
                _query = val; // Update UI lokal saat mengetik
              });
            },
          ),

          const SizedBox(height: 10),

          // 3. List Hasil Pencarian
          Expanded(
            child: filteredList.isEmpty
                ? const Center(child: Text("Barang tidak ditemukan"))
                : ListView.separated(
                    itemCount: filteredList.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final product = filteredList[index];
                      return ListTile(
                        title: Text(
                          product.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "Rp ${product.price}",
                        ), // Sesuaikan format currency
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.add_circle,
                            color: Colors.green,
                          ),
                          onPressed: () {
                            final cartProvider = Provider.of<CartProvider>(
                              context,
                              listen: false,
                            );
                            cartProvider.addToCart(product);
                            Navigator.pop(context);
                          },
                        ),
                        onTap: () {
                          controller.addToCartFromSearch(
                            context,
                            product,
                            cartProvider,
                          );
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
