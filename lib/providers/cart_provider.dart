import 'package:flutter/material.dart';
import 'package:smartcampus/models/product_model.dart';
import 'package:smartcampus/models/cart_item_model.dart';

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  void addToCart(Product product) {
    // Cek apakah barang sudah ada di keranjang
    int index = _items.indexWhere((i) => i.product.id == product.id);
    if (index != -1) {
      _items[index].qty++;
    } else {
      _items.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  void removeOrDecrement(Product product) {
    int index = _items.indexWhere((item) => item.product.id == product.id);

    if (index != -1) {
      if (_items[index].qty > 1) {
        // Kalau jumlahnya > 1, kurangi 1
        _items[index].qty--;
      } else {
        // Kalau sisa 1 dan dikurangi, hapus dari list
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  int get totalAmount {
    int total = 0;
    for (var item in _items) {
      total += (item.product.price * item.qty);
    }
    return total;
  }
}
