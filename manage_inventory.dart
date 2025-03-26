import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageInventory extends StatefulWidget {
  const ManageInventory({super.key});

  @override
  State<ManageInventory> createState() => _ManageInventoryState();
}

class _ManageInventoryState extends State<ManageInventory> {
  final userID = FirebaseAuth.instance.currentUser?.uid;

  void _showDeleteDialog(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.onPrimary,
        title: Text(
          "Confirm Deletion",
          style: Theme.of(context).textTheme.titleLarge,
        ),
        content: Text(
          "Are you sure you want to delete this item?",
          style: Theme.of(context).textTheme.titleMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Close the dialog
            child: Text(
              "Cancel",
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          TextButton(
            onPressed: () {
              FirebaseFirestore.instance
                  .collection('Products')
                  .doc(docId)
                  .delete()
                  .then((_) {
                Navigator.pop(context); // Close the dialog
                setState(() {}); // Refresh UI
              }).catchError((error) => print("Failed to delete: $error"));
            },
            child: const Text("Yes",
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Roboto',
                    color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Function to update the 'isAvailable' field in Firestore
  void _updateAvailability(String docId, bool newValue) {
    FirebaseFirestore.instance
        .collection('Products')
        .doc(docId)
        .update({'Availability': newValue}).catchError((error) {
      print("Failed to update availability: $error");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Manage Inventory',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        toolbarHeight: 60.0,
        backgroundColor: Theme.of(context).colorScheme.primary,
        actions: const [
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Icon(Icons.more_vert, color: Colors.white),
          )
        ],
      ),
      body: FutureBuilder(
        future: FirebaseFirestore.instance
            .collection('Products')
            .where('User ID', isEqualTo: userID)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No data here'));
          }
          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];
              var data = doc.data();

              bool isAvailable =
                  data['Availability'] ?? false; // Default to true if not set

              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Card(
                  elevation: 8.0,
                  color: Colors.grey[100],
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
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
                            spacing: 150,
                            children: [
                              Text(
                                'Crop Name: ${data['Name']}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              GestureDetector(
                                onTap: () => _showDeleteDialog(context, doc.id),
                                child: Icon(
                                  Icons.delete,
                                  color: Colors.red[300],
                                ),
                              ),
                            ],
                          ),
                          Text('Category: ${data['Category']}'),
                          Text('Price:  Rs.${data['Price']} per kg'),
                          Text('Stock Available: ${data['Stock Available']}'),
                          Text('Seller Type: ${data['Seller Type']}'),
                          Text('Location: ${data['Location']}'),
                          Text('Delivery Type: ${data['Delivery Type']}'),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Stock Available:',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Transform.scale(
                                scale: 0.50,
                                child: Switch(
                                  value: isAvailable,
                                  onChanged: (value) {
                                    setState(() {
                                      // Update the local state
                                      isAvailable = value;
                                    });

                                    // Update Firestore with the new value
                                    _updateAvailability(doc.id, value);
                                  },
                                  activeColor: Colors.green,
                                  inactiveThumbColor: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
