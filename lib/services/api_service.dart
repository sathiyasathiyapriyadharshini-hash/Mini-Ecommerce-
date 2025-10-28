import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/cart.dart';

class ApiService {
  
  static const String _productBaseUrl =
      'https://68f9bc32ef8b2e621e7d3f2a.mockapi.io/demo';

  
  static const String _cartBaseUrl =
      'https://68f9bc32ef8b2e621e7d3f2a.mockapi.io/demo';

  
  static Map<String, String> _headers() => {
        'Content-Type': 'application/json',
      };

  

  /// Fetch all products
  static Future<List<Product>> getProducts() async {
    final uri = Uri.parse('$_productBaseUrl/product');
    final res = await http.get(uri, headers: _headers());

    if (res.statusCode == 200) {
      final body = json.decode(res.body);
      final List data = (body is List) ? body : (body['data'] ?? []);
      return data.map((e) => Product.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load products: ${res.statusCode}');
    }
  }

  /// Fetch a single product by ID
  static Future<Product?> getProductById(String id) async {
    final uri = Uri.parse('$_productBaseUrl/product/$id');
    final res = await http.get(uri, headers: _headers());

    if (res.statusCode == 200) {
      return Product.fromJson(json.decode(res.body));
    } else {
      return null;
    }
  }



  /// Fetch all cart items
  static Future<List<CartItem>> getCartItems() async {
    final uri = Uri.parse('$_cartBaseUrl/cart');
    final res = await http.get(uri, headers: _headers());

    if (res.statusCode == 200) {
      final body = json.decode(res.body);
      final List data = (body is List) ? body : (body['data'] ?? []);
      return data.map((e) => CartItem.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load cart items: ${res.statusCode}');
    }
  }

  /// Add an item to the cart
  static Future<CartItem?> addToCartBackend(Map<String, dynamic> cartData) async {
    final uri = Uri.parse('$_cartBaseUrl/cart');
    final res = await http.post(
      uri,
      headers: _headers(),
      body: json.encode(cartData),
    );

    if (res.statusCode == 201 || res.statusCode == 200) {
      final body = json.decode(res.body);
      return CartItem.fromJson(body);
    }
    return null;
  }

  /// Delete cart item by ID
  static Future<bool> deleteCartItemBackend(String id) async {
    final uri = Uri.parse('$_cartBaseUrl/cart/$id');
    final res = await http.delete(uri, headers: _headers());
    return res.statusCode == 200 || res.statusCode == 204;
  }

  /// Clear all cart items (optional)
  static Future<void> clearCartBackend() async {
    final items = await getCartItems();
    for (final item in items) {
      await deleteCartItemBackend(item.id);
    }
  }
}
