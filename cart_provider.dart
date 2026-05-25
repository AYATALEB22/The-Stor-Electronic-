import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

class CartProvider with ChangeNotifier {
  List<Product> _products = [];
  final Map<int, int> _cartItems = {}; // تخزين السلة كـ [معرف المنتج: الكمية]
  List<String> _favoriteIds = [];
  bool _isLoading = false;

  List<Product> get products => _products;
  Map<int, int> get cartItems => _cartItems;
  bool get isLoading => _isLoading;

  // حساب إجمالي عدد العناصر في السلة لعرضه في العداد
  int get cartCount => _cartItems.values.fold(0, (sum, count) => sum + count);

  List<Product> get favoriteProducts =>
      _products.where((p) => p.isFavorite).toList();

  // المطلب الأول: جلب المنتجات من الإنترنت (API) مقسمة على الفئات الستة المطلوبة
  Future<void> fetchAndSetProducts() async {
    _isLoading = true;
    notifyListeners();

    // الفئات الستة المطلوبة في التكليف (أكثر من 10 منتجات حقيقية لكل فئة)
    final List<String> targetCategories = [
      'smartphones',
      'laptops',
      'smartwatches',
      'mobile-accessories',
      'tablets',
      'audio-accessories',
    ];

    try {
      List<Product> loadedProducts = [];
      final prefs = await SharedPreferences.getInstance();
      _favoriteIds = prefs.getStringList('user_favorites') ?? [];

      for (var cat in targetCategories) {
        final url = Uri.parse('https://dummyjson.com/products/category/$cat');
        final response = await http.get(url);

        if (response.statusCode == 200) {
          final extractedData = json.decode(response.body);
          if (extractedData['products'] != null) {
            for (var prodData in extractedData['products']) {
              final product = Product.fromJson(prodData);
              // المطلب الثالث: استعادة حالة المفضلة من الذاكرة المحلية (Offline)
              product.isFavorite = _favoriteIds.contains(product.id.toString());
              loadedProducts.add(product);
            }
          }
        }
      }
      _products = loadedProducts;
    } catch (error) {
      debugPrint("حدث خطأ أثناء جلب البيانات: $error");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // المطلب الثاني والثالث: التبديل في المفضلة وحفظها الفوري (Offline دائم)
  Future<void> toggleFavoriteStatus(int productId) async {
    final prodIndex = _products.indexWhere((p) => p.id == productId);
    if (prodIndex >= 0) {
      _products[prodIndex].isFavorite = !_products[prodIndex].isFavorite;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      final idStr = productId.toString();
      if (_products[prodIndex].isFavorite) {
        _favoriteIds.add(idStr);
      } else {
        _favoriteIds.remove(idStr);
      }
      await prefs.setStringList('user_favorites', _favoriteIds);
    }
  }

  // إضافة منتج إلى السلة وزيادة العداد
  void addToCart(int productId) {
    if (_cartItems.containsKey(productId)) {
      _cartItems.update(productId, (existing) => existing + 1);
    } else {
      _cartItems[productId] = 1;
    }
    notifyListeners();
  }
}
