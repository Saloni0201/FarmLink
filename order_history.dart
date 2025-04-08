import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<List<Map<String, dynamic>>> fetchUserOrders() async {
  final userId = FirebaseAuth.instance.currentUser?.uid; // Get the current user

  try {
    // Fetch orders for the logged-in user
    QuerySnapshot ordersSnapshot = await FirebaseFirestore.instance
        .collection('Orders')
        .where('User ID', isEqualTo: userId)
        .get();

    List<Map<String, dynamic>> orders = [];

    for (var order in ordersSnapshot.docs) {
      String productId = order['Product ID'];
      int quantity = order['Quantity'];
      int amount = order['Total Amount'];
      print(amount);
      String deliveryStatus = order['Delivery Status'];
      String paymentStatus = order['Payment Status'];
      // Fetch product details using Product ID
      DocumentSnapshot productSnapshot = await FirebaseFirestore.instance
          .collection('Products')
          .doc(productId)
          .get();

      if (productSnapshot.exists) {
        Map<String, dynamic> productData =
            productSnapshot.data() as Map<String, dynamic>;

        orders.add({
          'paymentStatus': paymentStatus,
          'quantityOrdered': quantity,
          'deliveryStatus': deliveryStatus,
          'orderId': order.id,
          'productId': productId,
          'userId': userId,
          'productName': productData['Name'],
          'amount': amount,
        });
      }
    }

    return orders;
  } catch (e) {
    print("Error fetching orders: $e");
    return [];
  }
}

class OrderHistoryScreen extends StatefulWidget {
  @override
  _OrderHistoryScreenState createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  late Future<List<Map<String, dynamic>>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _ordersFuture = fetchUserOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          toolbarHeight: 60.0,
          backgroundColor: Theme.of(context).colorScheme.primary,
          centerTitle: true,
          title: const Text(
            'Order History',
            style: TextStyle(
              color: Colors.white,
            ),
          )),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '🛍️',
                    style: TextStyle(fontSize: 40),
                  ),
                  Text("You haven’t placed any orders yet."),
                ],
              ),
            );
          }

          List<Map<String, dynamic>> orders = snapshot.data!;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                  color: Colors.grey[100],
                  elevation: 8.0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Text(
                      order['productName'],
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    subtitle: DefaultTextStyle(
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Roboto',
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 3),
                          Text(
                            'Amount: Rs.${order['amount']}',
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Quantity: ${order['quantityOrdered']} kg',
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Payment Status: ${order['paymentStatus']}',
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Delivery Status: ${order['deliveryStatus']}',
                          ),
                        ],
                      ),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Order ID:',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        Text(
                          order['orderId'],
                          style: Theme.of(context).textTheme.labelMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
