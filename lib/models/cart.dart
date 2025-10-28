class CartItem {
  final String id;      
  final String title;
  final double price;
  final String imageUrl; 
  int quantity; // ✅ Added quantity field

  CartItem({
    required this.id,
    required this.title,
    required this.price,
    required this.imageUrl,
    this.quantity = 1, // ✅ Default value
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'No Title').toString(),
      price: (json['price'] is num)
          ? (json['price'] as num).toDouble()
          : double.tryParse(json['price'].toString()) ?? 0.0,
      imageUrl: (json['imageUrl'] ?? '').toString(),
      quantity: json['quantity'] is int
          ? json['quantity']
          : int.tryParse(json['quantity']?.toString() ?? '1') ?? 1, // ✅ Safe parsing
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'price': price,
        'imageUrl': imageUrl,
        'quantity': quantity, // ✅ Added to JSON
      };

  static CartItem empty() {
    return CartItem(
      id: '',
      title: '',
      price: 0.0,
      imageUrl: '',
      quantity: 0,
    );
  }
}
