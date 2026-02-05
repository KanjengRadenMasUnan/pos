import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/cashier_controller.dart';
import '../../../providers/cart_provider.dart';
import '../../../models/product_model.dart';
import '../../../utils/currency_format.dart'; // Pastikan import ini ada

class SearchProductSheet extends StatefulWidget {
  const SearchProductSheet({super.key});

  @override
  State<SearchProductSheet> createState() => _SearchProductSheetState();
}

class _SearchProductSheetState extends State<SearchProductSheet> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CashierController>(context, listen: false).clearSearch();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // 1. Header & Close Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Cari Produk",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // 2. Search Field
              TextField(
                controller: _searchCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: "Ketik nama barang...",
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 15),
                ),
                onChanged: (val) {
                  Provider.of<CashierController>(
                    context,
                    listen: false,
                  ).searchProducts(val);
                },
              ),
              const SizedBox(height: 10),

              Expanded(
                child: Consumer2<CashierController, CartProvider>(
                  builder: (context, cashierCtrl, cart, _) {
                    final results = cashierCtrl.searchResults;

                    if (_searchCtrl.text.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.keyboard,
                              size: 50,
                              color: Colors.grey[300],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "Ketik nama barang untuk mencari",
                              style: TextStyle(color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      );
                    }

                    if (results.isEmpty) {
                      return Center(
                        child: Text(
                          "Barang tidak ditemukan",
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                      );
                    }

                    return ListView.separated(
                      controller: scrollController,
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (ctx, i) {
                        final product = results[i];
                        return _buildItemTile(
                          context,
                          product,
                          cashierCtrl,
                          cart,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildItemTile(
    BuildContext context,
    Product product,
    CashierController controller,
    CartProvider cart,
  ) {
    // Cek Stok di Keranjang untuk UI sisa stok real-time
    int qtyInCart = 0;
    try {
      qtyInCart = cart.items
          .firstWhere((element) => element.product.id == product.id)
          .qty;
    } catch (_) {}

    int sisaStok = product.stock - qtyInCart;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        product.name,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        "Stok: $sisaStok  |  ${CurrencyFormat.convertToIdr(product.price, 0)}",
        style: TextStyle(color: sisaStok <= 0 ? Colors.red : Colors.grey[600]),
      ),
      trailing: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: sisaStok > 0 ? Colors.green : Colors.grey,
          shape: const CircleBorder(),
          padding: const EdgeInsets.all(10),
        ),
        onPressed: sisaStok > 0
            ? () {
                controller.addToCartFromSearch(product, cart);
              }
            : null,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
