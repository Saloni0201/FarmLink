import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ViewAssignedDeliveries extends StatefulWidget {
  const ViewAssignedDeliveries({super.key});

  @override
  State<ViewAssignedDeliveries> createState() => _ViewAssignedDeliveriesState();
}

class _ViewAssignedDeliveriesState extends State<ViewAssignedDeliveries> {
  final userID = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: const Text('Assigned Deliveries'),
      ),
      body: FutureBuilder(
          future: FirebaseFirestore.instance
              .collection('Deliveries')
              .where('Delivery Agent ID', isEqualTo: userID)
              .get(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(child: Text('No data here'));
            }
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView.builder(
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var doc = snapshot.data!.docs[index];
                    var data = doc.data();
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8.0),
                      color: Colors.grey[100],
                      elevation: 8.0,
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
                                  Text('Order ID: ${data['Order ID']}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium),
                                  GestureDetector(
                                      onTap: () {},
                                      child: Icon(
                                        Icons.delete,
                                        color: Colors.red[300],
                                      ))
                                ],
                              ),
                              Text('Customer Name: ${data['Customer Name']}'),
                              Text('Contact Number: ${data['Contact Number']}'),
                              Text('Home Address: ${data['Home Address']}'),
                              Text('Payment Status: ${data['Payment Status']}'),
                              Text('Total Amount: ${data['Total Amount']}'),
                              Text('Delivery Date: ${data['Delivery Date']}'),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
            );
          }),
    );
  }
}
