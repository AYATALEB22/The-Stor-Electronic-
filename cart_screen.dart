import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CartProvider>(context);
    final cart = provider.cartItems;

    if (cart.isEmpty) {
      return const Center(child: Text('سلة المشتريات فارغة'));
    }

    return ListView.builder(
      itemCount: cart.length,
      itemBuilder: (ctx, i) {
        final id = cart.keys.toList()[i];
        final qty = cart.values.toList()[i];
        final prod = provider.products.firstWhere((p) => p.id == id);

        return ListTile(
          leading: Image.network(prod.imageUrl, width: 50, fit: BoxFit.contain),
          title: Text(prod.name),
          subtitle: Text(
            'الكمية: $qty | الإجمالي: \$${(prod.price * qty).toStringAsFixed(0)}',
          ),
        );
      },
    );
  }
}
