import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cart_provider.dart';
import 'package:farmlink/product_details.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context).cart;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: const Text(
          'Cart',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        toolbarHeight: 60.0,
      ),
      body: cart.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '😔',
                    style: TextStyle(fontSize: 40),
                  ),
                  Text("Your cart is looking a little lonely!",
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView.builder(
                itemCount: cart.length,
                itemBuilder: (context, index) {
                  final cartItem = cart[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    color: Colors.grey[100],
                    elevation: 8.0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: IconButton(
                        onPressed: () {
                          _showDeleteConfirmation(context, cartItem);
                        },
                        icon: const Icon(Icons.delete, color: Colors.red),
                      ),
                      title: GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            _fadeRoute(
                              ProductDetails(
                                  product: Map<String, Object>.from(cartItem)),
                            ),
                          );
                        },
                        child: Text(cartItem['Name'],
                            style: Theme.of(context).textTheme.bodyMedium),
                      ),
                      subtitle: DefaultTextStyle(
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Roboto',
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 3),
                            Text(
                              'Product ID: ${cartItem['Product ID']}',
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Price: Rs. ${cartItem['Price']}',
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Quantity: ${cartItem['Quantity']} kg',
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }

  void _showDeleteConfirmation(
      BuildContext context, Map<String, dynamic> cartItem) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            'Remove Item',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Are you sure you want to remove this item from your cart?',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancel',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
              ),
            ),
            TextButton(
              onPressed: () {
                Provider.of<CartProvider>(context, listen: false)
                    .removeProduct(cartItem);
                Navigator.of(context).pop();
              },
              child: const Text(
                'Remove',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}

Route _fadeRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: animation,
        child: child,
      );
    },
  );
}
