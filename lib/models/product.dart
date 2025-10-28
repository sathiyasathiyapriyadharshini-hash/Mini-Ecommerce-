import 'dart:math';

class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final String imageUrl;
  final double rating;
  final String category;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.rating,
    required this.category,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    double parsePrice(dynamic p) {
      if (p is String) return double.tryParse(p) ?? 0.0;
      if (p is int) return p.toDouble();
      if (p is double) return p;
      return 0.0;
    }

    double parseRating(dynamic r) {
      if (r == null) {
        final rnd = Random();
        return (3 + rnd.nextDouble() * 2); // 3.0 - 5.0
      }
      if (r is String) return double.tryParse(r) ?? 4.0;
      if (r is int) return r.toDouble();
      if (r is double) return r;
      return 4.0;
    }

    return Product(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? json['name'] ?? 'Untitled').toString(),
      description: (json['description'] ?? '').toString(),
      price: parsePrice(json['price'] ?? 0),
      imageUrl: (json['imageUrl'] ?? '').toString(), // Only use imageUrl
      rating: parseRating(json['rating']),
      category: (json['category'] ?? 'General').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
        'rating': rating,
        'category': category,
      };
}
