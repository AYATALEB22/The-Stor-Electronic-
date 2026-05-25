import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CartProvider>(context);
    final favs = provider.favoriteProducts;

    if (favs.isEmpty) {
      return const Center(child: Text('قائمة المفضلة فارغة حالياً'));
    }

    return ListView.builder(
      itemCount: favs.length,
      itemBuilder: (ctx, i) {
        return ListTile(
          leading: Image.network(
            favs[i].imageUrl,
            width: 50,
            fit: BoxFit.contain,
          ),
          title: Text(favs[i].name),
          subtitle: Text('\$${favs[i].price.toStringAsFixed(0)}'),
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => provider.toggleFavoriteStatus(favs[i].id),
          ),
        );
      },
    );
  }
}
