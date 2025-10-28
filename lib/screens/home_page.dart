import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/filter_bar.dart';
import 'product_detail_page.dart';
import 'cart_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Product> _all = [];
  List<Product> _filtered = [];
  bool _loading = true;
  String _error = '';

  double _priceFilter = 1000;
  double _ratingFilter = 0;
  double _maxPriceFound = 1000;
  String _searchQuery = '';
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Electronics',
    'Clothing',
    'Toys',
    'Home',
    'Beauty',
  ];

  @override
  void initState() {
    super.initState();
    _fetchProducts();
    _fetchCart();
  }

  Future<void> _fetchProducts() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final res = await ApiService.getProducts();
      _all = res;
      _maxPriceFound = (_all.map((e) => e.price).fold<double>(0, (p, c) => c > p ? c : p))
          .clamp(100.0, 5000.0);
      if (_priceFilter > _maxPriceFound) _priceFilter = _maxPriceFound;
      _applyFilters();
    } catch (e) {
      _error = e.toString();
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _fetchCart() async {
    final cart = Provider.of<CartProvider>(context, listen: false);
    await cart.fetchCart();
  }

  void _applyFilters() {
    setState(() {
      _filtered = _all.where((p) {
        final matchesPrice = p.price <= _priceFilter;
        final matchesRating = p.rating >= _ratingFilter;
        final matchesCategory =
            _selectedCategory == 'All' || p.category.toLowerCase() == _selectedCategory.toLowerCase();
        final matchesSearch = _searchQuery.isEmpty ||
            p.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            p.description.toLowerCase().contains(_searchQuery.toLowerCase());

        return matchesPrice && matchesRating && matchesCategory && matchesSearch;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini E-Commerce'),
        actions: [
          IconButton(
            icon: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.shopping_cart),
                if (cart.items.isNotEmpty)
                  Positioned(
                    right: 0,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text(
                        cart.items.length.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  )
              ],
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartPage()),
            ),
          )
        ],
      ),

      // 🔹 Drawer for category filtering
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blueAccent),
              child: Center(
                child: Text(
                  'Categories',
                  style: TextStyle(fontSize: 22, color: Colors.white),
                ),
              ),
            ),
            ..._categories.map((cat) {
              return ListTile(
                title: Text(cat),
                selected: _selectedCategory == cat,
                onTap: () {
                  setState(() {
                    _selectedCategory = cat;
                    Navigator.pop(context);
                    _applyFilters();
                  });
                },
              );
            }).toList(),
          ],
        ),
      ),

      body: RefreshIndicator(
        onRefresh: _fetchProducts,
        child: Column(
          children: [
            // 🔹 Search Bar
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Search products...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (value) {
                  _searchQuery = value;
                  _applyFilters();
                },
              ),
            ),

            // 🔹 Price + Rating filter
            FilterBar(
              maxPrice: _maxPriceFound,
              price: _priceFilter,
              rating: _ratingFilter,
              onPriceChanged: (v) {
                _priceFilter = v;
                _applyFilters();
              },
              onRatingChanged: (v) {
                _ratingFilter = v;
                _applyFilters();
              },
            ),

            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error.isNotEmpty
                      ? Center(child: Text('Error: $_error'))
                      : _filtered.isEmpty
                          ? const Center(child: Text('No products match the filters.'))
                          : Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12.0),
                              child: GridView.builder(
                                itemCount: _filtered.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.66,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                ),
                                itemBuilder: (_, i) {
                                  final p = _filtered[i];
                                  return ProductCard(
                                    product: p,
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ProductDetailPage(productId: p.id),
                                      ),
                                    ),
                                    onAdd: () async {
                                      final addedItem = await ApiService.addToCartBackend({
                                        'title': p.title,
                                        'description': p.description,
                                        'price': p.price,
                                        'imageUrl': p.imageUrl,
                                        'rating': p.rating,
                                        'category': p.category,
                                      });

                                      if (addedItem != null) {
                                        await cart.fetchCart();
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Added to cart')),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Failed to add to cart')),
                                        );
                                      }
                                    },
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
