import 'package:flutter/material.dart';
import '../data/models.dart';
import '../constants/app_colors.dart';
import '../services/database_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartScreen extends StatelessWidget {
  final User user;
  final List<CartItem> cart;
  final VoidCallback onCheckout;

  const CartScreen({
    super.key,
    required this.user,
    required this.cart,
    required this.onCheckout,
  });

  double get _total => cart.fold(0, (sum, item) => sum + (item.product.price * item.quantity));

  @override
  Widget build(BuildContext context) {
    if (cart.isEmpty) {
      return const Center(child: Text('Your cart is empty'));
    }

    final dbService = DatabaseService();

    return Scaffold(
    appBar: AppBar(
      title: const Text(
        'Your Cart',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      backgroundColor: AppColors.darkGray,
      foregroundColor: AppColors.white,
      elevation: 4,
      shadowColor: Colors.black26,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: cart.length,
                itemBuilder: (context, index) {
                  final item = cart[index];
                  return Container(
                    key: ValueKey(item.product.name),
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          
                          backgroundImage: item.product.image.startsWith('http') 
                              ? NetworkImage(item.product.image) as ImageProvider
                              : AssetImage(item.product.image),
                          onBackgroundImageError: (_, __) {},
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.product.name,
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                              ),
                              Text(
                                '\$${item.product.price.toStringAsFixed(2)}',
                                style: const TextStyle(fontSize: 14, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            
                            Text(
                              'Qty: ${item.quantity}',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () => dbService.decrementFromCart(user.uid, item.product.name),
                              icon: const Icon(Icons.remove_circle, color: AppColors.primary),
                            ),
                            IconButton(
                              onPressed: () => dbService.addToCart(user.uid, item.product),
                              icon: const Icon(Icons.add_circle, color: AppColors.primary),
                            ),
                            IconButton(
                              onPressed: () => dbService.removeFromCart(user.uid, item.product.name),
                              icon: const Icon(Icons.delete, color: Colors.red),
                            ),

                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text('Total: \$${_total.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: onCheckout,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text('Proceed to Checkout', style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
