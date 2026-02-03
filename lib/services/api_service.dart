import 'package:dio/dio.dart';
import '../config/app_config.dart'; // Import config dari folder baru
import '../models/product_model.dart'; // Import model dari folder baru
import '../models/cart_item_model.dart'; // Import cart item model
import '../models/transaction_model.dart'; // Import transaction model

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: Config.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        validateStatus: (status) => true,
      ),
    );
  }

  // ===========================================================================
  // BAGIAN 1: PRODUK (CRUD)
  // ===========================================================================

  // 1. Tambah Barang
  Future<Product?> addProduct(
    String name,
    int price,
    int stock,
    String category, {
    String? code,
  }) async {
    try {
      final data = {
        "name": name,
        "price": price,
        "stock": stock,
        "category": category,
      };

      if (code != null && code.isNotEmpty) {
        data['code'] = code;
      }

      Response response = await _dio.post('/products', data: data);

      if (response.statusCode == 200 || response.statusCode == 201) {
        var body = response.data;
        if (body == null) throw Exception("Server mereturn data kosong.");

        if (body is Map && body['data'] != null) {
          return Product.fromJson(Map<String, dynamic>.from(body['data']));
        } else if (body is Map && body.containsKey('id')) {
          return Product.fromJson(Map<String, dynamic>.from(body));
        }
        return null;
      } else {
        String msg = "Gagal menyimpan";
        if (response.data is Map && response.data['message'] != null) {
          msg = response.data['message'].toString();
        }
        throw Exception(msg);
      }
    } catch (e) {
      rethrow;
    }
  }

  // 2. Ambil Semua Barang
  Future<List<Product>> getAllProducts() async {
    try {
      Response response = await _dio.get('/products');
      return _parseProductList(response.data);
    } catch (e) {
      print("API Error (getAllProducts): $e");
      return [];
    }
  }

  // 3. Cari Barang (Search Bar)
  Future<List<Product>> searchProducts(String query) async {
    try {
      Response response = await _dio.get(
        '/products/search',
        queryParameters: {'query': query},
      );
      return _parseProductList(response.data);
    } catch (e) {
      print("API Error (searchProducts): $e");
      return [];
    }
  }

  // 4. Cari Barang by Kode (Scanner)
  Future<Product?> getProductByCode(String code) async {
    try {
      Response response = await _dio.get('/products/$code');
      if (response.statusCode == 200 && response.data != null) {
        var body = response.data;
        // Handle format response yang mungkin beda-beda
        var productData = (body is Map && body['data'] != null)
            ? body['data']
            : body;
        return Product.fromJson(Map<String, dynamic>.from(productData));
      }
      return null;
    } catch (e) {
      print("API Error (getProductByCode): $e");
      return null;
    }
  }

  // 5. Update Barang
  Future<bool> updateProduct(
    int id,
    String name,
    int price,
    int stock,
    String category,
  ) async {
    try {
      Response response = await _dio.put(
        '/products/$id',
        data: {
          "name": name,
          "price": price,
          "stock": stock,
          "category": category,
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      print("API Error (updateProduct): $e");
      return false;
    }
  }

  // 6. Hapus Barang
  Future<bool> deleteProduct(int id) async {
    try {
      Response response = await _dio.delete('/products/$id');
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print("API Error (deleteProduct): $e");
      return false;
    }
  }

  // ===========================================================================
  // BAGIAN 2: TRANSAKSI (CHECKOUT)
  // ===========================================================================

  Future<String?> checkout(List<CartItem> items, int total) async {
    try {
      // Mapping CartItem ke JSON
      List<Map<String, dynamic>> itemsJson = items.map((item) {
        return {
          "product_id": item.product.id,
          "qty": item.qty,
          "price": item.product.price,
        };
      }).toList();

      Response response = await _dio.post(
        '/checkout',
        data: {"total_amount": total, "items": itemsJson},
      );

      if (response.statusCode == 200) {
        return response.data['invoice_number'];
      } else {
        print("Checkout Failed: ${response.data}");
        return null;
      }
    } catch (e) {
      print("API Error (checkout): $e");
      return null;
    }
  }

  Future<List<TransactionModel>> getTransactionHistory({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      Map<String, dynamic> params = {};

      if (startDate != null && endDate != null) {
        params['start_date'] = startDate.toIso8601String().split('T')[0];
        params['end_date'] = endDate.toIso8601String().split('T')[0];
      }

      Response response = await _dio.get(
        '/transactions',
        queryParameters: params,
      );

      List listData = [];
      if (response.data is List) {
        listData = response.data;
      } else if (response.data is Map && response.data['data'] is List) {
        listData = response.data['data'];
      }

      return listData.map((e) => TransactionModel.fromJson(e)).toList();
    } catch (e) {
      print("API Error (History): $e");
      return [];
    }
  }

  // ===========================================================================
  // HELPER PRIVATE
  // ===========================================================================

  List<Product> _parseProductList(dynamic responseData) {
    List<dynamic> listData = [];

    if (responseData is List) {
      listData = responseData;
    } else if (responseData is Map && responseData['data'] != null) {
      listData = responseData['data'];
    }

    return listData.map((json) => Product.fromJson(json)).toList();
  }
}
