import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../models/cart.dart';
import '../services/api_service.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _cartItems = [];

  List<CartItem> get items => List.unmodifiable(_cartItems);

  
  double get total => _cartItems.fold(
      0.0, (sum, item) => sum + (item.price * (item.quantity ?? 1)));

  // 🔄 Fetch cart from backend
  Future<void> fetchCart() async {
    try {
      final data = await ApiService.getCartItems();
      _cartItems
        ..clear()
        ..addAll(data);
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error loading cart: $e');
    }
  }

  // 🛒 Add product with quantity
  Future<void> addWithQuantity(Product product, int quantity) async {
    try {
      // Check if already in cart
      final existing =
          _cartItems.firstWhere((e) => e.title == product.title, orElse: () => CartItem.empty());

      if (existing.id.isNotEmpty) {
        // Increase existing quantity
        existing.quantity = (existing.quantity ?? 1) + quantity;
        notifyListeners();
        return;
      }

      // Add new item to backend
      final newItem = await ApiService.addToCartBackend({
        'title': product.title,
        'price': product.price,
        'imageUrl': product.imageUrl,
        'quantity': quantity,
      });

      if (newItem != null) {
        _cartItems.add(newItem);
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) print('Error adding to cart: $e');
    }
  }

  // ➕ Increase quantity
  void increaseQuantity(CartItem item) {
    item.quantity = (item.quantity ?? 1) + 1;
    notifyListeners();
  }

  // ➖ Decrease quantity
  void decreaseQuantity(CartItem item) {
    if ((item.quantity ?? 1) > 1) {
      item.quantity = item.quantity! - 1;
    } else {
      _cartItems.remove(item);
    }
    notifyListeners();
  }

  // 🗑️ Remove from cart
  Future<void> remove(CartItem item) async {
    _cartItems.removeWhere((e) => e.id == item.id);
    notifyListeners();
    try {
      await ApiService.deleteCartItemBackend(item.id);
    } catch (e) {
      if (kDebugMode) print('Error deleting item: $e');
    }
  }

  // 🧹 Clear cart
  Future<void> clear() async {
    _cartItems.clear();
    notifyListeners();
    await ApiService.clearCartBackend();
  }
}
