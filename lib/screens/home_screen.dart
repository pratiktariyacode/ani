import 'package:flutter/material.dart';
import '../services/product_service.dart';
import '../models/product_model.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ProductService _productService = ProductService();
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  bool _loading = true;
  String selectedCategory = "All";

  final List<Map<String, String>> _promoCards = [
    {
      "title": "Big Sale 🎉",
      "subtitle": "Up to 50% OFF on top products",
      "gradientStart": "#FF5722",
      "gradientEnd": "#FF9800",
    },
    {
      "title": "New Arrivals ✨",
      "subtitle": "Check out the latest products",
      "gradientStart": "#4CAF50",
      "gradientEnd": "#8BC34A",
    },
    {
      "title": "Limited Offer ⏰",
      "subtitle": "Hurry up! Offer ends soon",
      "gradientStart": "#2196F3",
      "gradientEnd": "#03A9F4",
    },
  ];

  @override
  void initState() {
    super.initState();
    _productService.getProducts().listen(
          (products) {
        setState(() {
          _allProducts = products;
          _filteredProducts = products;
          _loading = false;
        });
      },
      onError: (error) => setState(() => _loading = false),
    );
  }

  void _searchProduct(String query) {
    setState(() {
      _filteredProducts = _allProducts
          .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _filterCategory(String category) {
    setState(() {
      selectedCategory = category;
      _filteredProducts = category == "All"
          ? _allProducts
          : _allProducts.where((p) => p.category == category).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : _filteredProducts.isEmpty
          ? Center(
        child: Text(
          "No products available",
          style: TextStyle(fontSize: 16),
        ),
      )
          : SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 60),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Welcome to Ani 👋",
                style: TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onChanged: _searchProduct,
                decoration: InputDecoration(
                  hintText: "Search products...",
                  prefixIcon: Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),

            // Promo Cards
            SizedBox(
              height: 160,
              child: PageView.builder(
                controller:
                PageController(viewportFraction: 0.85),
                itemCount: _promoCards.length,
                itemBuilder: (context, index) {
                  final card = _promoCards[index];
                  return Container(
                    margin: EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: [
                          Color(int.parse(
                              "0xff${card['gradientStart']!.substring(1)}")),
                          Color(int.parse(
                              "0xff${card['gradientEnd']!.substring(1)}")),
                        ],
                      ),
                    ),
                    padding: EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card['title']!,
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold),
                        ),
                        Text(
                          card['subtitle']!,
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 20),

            // Categories
            SizedBox(
              height: 45,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _categoryChip("All"),
                  _categoryChip("Shoes"),
                  _categoryChip("Watch"),
                  _categoryChip("Mobile"),
                  _categoryChip("Clothes"),
                ],
              ),
            ),
            SizedBox(height: 20),

            // Products Grid
            GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.all(14),
              itemCount: _filteredProducts.length,
              gridDelegate:
              SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.65,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
              ),
              itemBuilder: (context, index) {
                final product = _filteredProducts[index];
                final imageUrl = product.imageUrl.isNotEmpty
                    ? product.imageUrl
                    : 'assets/images/ani.png';
                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ProductDetailScreen(product: product),
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black12, blurRadius: 6),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.vertical(
                              top: Radius.circular(18)),
                          child: SizedBox(
                            height: 140,
                            width: double.infinity,
                            child: (imageUrl.startsWith('http'))
                                ? Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  Image.asset(
                                      'assets/images/ani.png',
                                      fit: BoxFit.cover),
                              loadingBuilder: (context, child,
                                  progress) {
                                if (progress == null)
                                  return child;
                                return Center(
                                  child:
                                  CircularProgressIndicator(
                                    value: progress
                                        .expectedTotalBytes !=
                                        null
                                        ? progress
                                        .cumulativeBytesLoaded /
                                        progress
                                            .expectedTotalBytes!
                                        : null,
                                  ),
                                );
                              },
                            )
                                : Image.asset(
                              imageUrl,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 6),
                              Text(
                                "₹${product.price}",
                                style: TextStyle(
                                    color: Colors.deepOrange,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryChip(String title) {
    final bool isSelected = selectedCategory == title;
    return Padding(
      padding: EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(title),
        selected: isSelected,
        selectedColor: Colors.deepOrange,
        labelStyle: TextStyle(
            color: isSelected ? Colors.white : Colors.black),
        onSelected: (_) => _filterCategory(title),
      ),
    );
  }
}



