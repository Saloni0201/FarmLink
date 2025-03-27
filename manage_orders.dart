import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ManageOrders extends StatefulWidget {
  const ManageOrders({super.key});

  @override
  State<ManageOrders> createState() => _ManageOrdersState();
}

class _ManageOrdersState extends State<ManageOrders> {
  final vendorID = FirebaseAuth.instance.currentUser?.uid;

  Future<Map<String, dynamic>> fetchOrderDetails(
      String productId, String userId) async {
    try {
      var productSnapshot = FirebaseFirestore.instance
          .collection('Products')
          .doc(productId)
          .get();
      var userSnapshot = FirebaseFirestore.instance
          .collection('User Profile')
          .where('User ID', isEqualTo: userId)
          .get();

      var results = await Future.wait([productSnapshot, userSnapshot]);

      var productDoc = results[0] as DocumentSnapshot;
      String productName = productDoc.exists ? productDoc['Name'] : 'Unknown';
      double productPrice = productDoc.exists
          ? double.tryParse(productDoc['Price'].toString()) ?? 0.0
          : 0.0;

      var userDocs = results[1] as QuerySnapshot;
      String userName = 'Unknown';
      String userContact = 'N/A';
      String userAddress = 'N/A';
      if (userDocs.docs.isNotEmpty) {
        var userData = userDocs.docs.first.data() as Map<String, dynamic>;
        userName = userData['Name'] ?? 'Unknown';
        userContact = userData['Contact Number']?.toString() ?? 'N/A';
        userAddress = userData['Home Address'] ?? 'N/A';
      }

      return {
        'productName': productName,
        'productPrice': productPrice,
        'userName': userName,
        'userContact': userContact,
        'userAddress': userAddress,
      };
    } catch (e) {
      print('Error fetching order details: $e');
      return {};
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Manage Orders', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        toolbarHeight: 60.0,
        backgroundColor: Theme.of(context).colorScheme.primary,
        actions: const [
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Icon(Icons.more_vert, color: Colors.white),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('Orders')
            .where('Vendor ID', isEqualTo: vendorID)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No orders available'));
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView.builder(
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                var orderData = snapshot.data!.docs[index].data();
                var orderId = snapshot.data!.docs[index].id;

                return FutureBuilder(
                  future: fetchOrderDetails(
                      orderData['Product ID'], orderData['User ID']),
                  builder: (context, orderSnapshot) {
                    if (orderSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!orderSnapshot.hasData || orderSnapshot.data!.isEmpty) {
                      return const Center(
                          child: Text('Error loading order details'));
                    }

                    var orderDetails = orderSnapshot.data!;

                    return OrderCard(
                      orderDetails: orderDetails,
                      orderData: orderData,
                      orderId: orderId,
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class OrderCard extends StatelessWidget {
  final Map<String, dynamic> orderDetails;
  final Map<String, dynamic> orderData;
  final String orderId;

  const OrderCard({
    super.key,
    required this.orderDetails,
    required this.orderData,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      elevation: 8.0,
      color: Colors.grey[100],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: DefaultTextStyle(
          style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.normal,
              fontFamily: 'Roboto',
              color: Colors.black),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Wrap(
                spacing: 10,
                children: [
                  Text('Order Name: ${orderDetails['productName']}',
                      style: Theme.of(context).textTheme.bodyMedium),
                  const Icon(Icons.more_vert, color: Colors.grey, size: 16),
                ],
              ),
              Text('Order ID:  $orderId'), // Display the Order ID
              Text('Quantity: ${orderData['Quantity Ordered']} kg'),
              Text('Ordered By: ${orderDetails['userName']}'),
              Text('Contact Number: ${orderDetails['userContact']}'),
              Text('Delivery Address: ${orderDetails['userAddress']}'),
              Text('Payment Status: ${orderData['Payment Status']}'),
              Text('Payment Mode: ${orderData['Payment Mode']}'),
              Text('Delivery Status: ${orderData['Delivery Status']}'),
            ],
          ),
        ),
      ),
    );
  }
}
