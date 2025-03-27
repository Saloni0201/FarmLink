import 'product_details.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchQuery = "";
  bool isSearching = false;
  String profileType = 'N/A';

  @override
  void initState() {
    super.initState();
    fetchUserRole();
  }

  Future<void> fetchUserRole() async {
    final userID = FirebaseAuth.instance.currentUser?.uid;

    if (userID != null) {
      final userQuerySnapshot = await FirebaseFirestore.instance
          .collection('User Profile')
          .where('User ID', isEqualTo: userID)
          .get();

      if (userQuerySnapshot.docs.isNotEmpty) {
        final userDoc = userQuerySnapshot.docs.first;

        setState(() {
          profileType = userDoc['Profile Type'] ?? '';
        });
      }
    }
  }

  void viewDetails(Map<String, dynamic> productData) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetails(product: productData),
      ),
    );
  }

  void editProfile() {
    Navigator.pushNamed(context, '/edit profile');
  }

  void cart() {
    Navigator.pushNamed(context, '/cart');
  }

  void manageOrders() {
    Navigator.pushNamed(context, '/manage orders');
  }

  void manageInventory() {
    Navigator.pushNamed(context, '/manage inventory');
  }

  void addProduct() {
    Navigator.pushNamed(context, '/add product');
  }

  Future<void> _signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      print("Error signing out: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: isSearching
            ? TextField(
                autofocus: true,
                onChanged: (value) {
                  setState(() {
                    searchQuery = value.toLowerCase();
                  });
                },
                decoration: const InputDecoration(
                  hintText: 'Search by Name or Category',
                  hintStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      fontFamily: 'Roboto',
                      color: Colors.white),
                  border: InputBorder.none,
                ),
                style: const TextStyle(color: Colors.white),
              )
            : const Text('Available Products',
                style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                isSearching = !isSearching;
                if (!isSearching) {
                  searchQuery = "";
                }
              });
            },
            icon: Icon(isSearching ? Icons.close : Icons.search,
                color: Colors.white, size: 18),
          ),
          DefaultTextStyle(
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              fontFamily: 'Roboto',
            ),
            child: PopupMenuButton<String>(
              color: Colors.white,
              onSelected: (value) {
                if (value == "Edit Profile") {
                  editProfile();
                }
                if (value == "Cart") {
                  cart();
                }
                if (value == "Manage Orders") {
                  manageOrders();
                }
                if (value == "Manage Inventory") {
                  manageInventory();
                }
                if (value == "Add Product") {
                  addProduct();
                }
                if (value == "Logout") {
                  _signOut();
                }
              },
              icon: const Icon(
                Icons.person,
                color: Colors.white,
                size: 18,
              ),
              itemBuilder: (context) {
                if (profileType == 'Vendor') {
                  return [
                    PopupMenuItem(
                        value: "Edit Profile",
                        child: ListTile(
                            leading: const Icon(Icons.edit),
                            title: Text(
                              "Edit Profile",
                              style: Theme.of(context).textTheme.bodySmall,
                            ))),
                    PopupMenuItem(
                        value: "Cart",
                        child: ListTile(
                            leading: const Icon(Icons.shopping_cart),
                            title: Text(
                              "Cart",
                              style: Theme.of(context).textTheme.bodySmall,
                            ))),
                    PopupMenuItem(
                        value: "Manage Orders",
                        child: ListTile(
                            leading: const Icon(Icons.edit),
                            title: Text("Manage Orders",
                                style: Theme.of(context).textTheme.bodySmall))),
                    PopupMenuItem(
                        value: "Manage Inventory",
                        child: ListTile(
                            leading: const Icon(Icons.edit),
                            title: Text("Manage Inventory",
                                style: Theme.of(context).textTheme.bodySmall))),
                    PopupMenuItem(
                        value: "Add Product",
                        child: ListTile(
                            leading: const Icon(Icons.add),
                            title: Text("Add Product",
                                style: Theme.of(context).textTheme.bodySmall))),
                    PopupMenuItem(
                        value: "Logout",
                        child: ListTile(
                            leading: const Icon(Icons.logout),
                            title: Text("Logout",
                                style: Theme.of(context).textTheme.bodySmall))),
                  ];
                } else {
                  // Only show Edit Profile and Logout for non-Vendor users
                  return [
                    PopupMenuItem(
                        value: "Edit Profile",
                        child: ListTile(
                            leading: const Icon(Icons.edit),
                            title: Text(
                              "Edit Profile",
                              style: Theme.of(context).textTheme.bodySmall,
                            ))),
                    PopupMenuItem(
                        value: "Cart",
                        child: ListTile(
                            leading: const Icon(Icons.shopping_cart),
                            title: Text(
                              "Cart",
                              style: Theme.of(context).textTheme.bodySmall,
                            ))),
                    PopupMenuItem(
                        value: "Logout",
                        child: ListTile(
                            leading: const Icon(Icons.logout),
                            title: Text("Logout",
                                style: Theme.of(context).textTheme.bodySmall))),
                  ];
                }
              },
            ),
          ),
        ],
        centerTitle: true,
      ),
      body: FutureBuilder<QuerySnapshot>(
        future: FirebaseFirestore.instance.collection('Products').get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text('Error fetching data: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No data available.'));
          }

          var filteredDocs = snapshot.data!.docs.where((doc) {
            var data = doc.data() as Map<String, dynamic>;
            var name = data['Name'].toString().toLowerCase();
            var category = data['Category'].toString().toLowerCase();

            return name.contains(searchQuery) || category.contains(searchQuery);
          }).toList();

          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
              ),
              itemCount: filteredDocs.length,
              itemBuilder: (context, index) {
                var data = filteredDocs[index].data() as Map<String, dynamic>;

                return Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Card(
                    elevation: 8,
                    color: Colors.grey[100],
                    child: DefaultTextStyle(
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Roboto',
                        color: Colors.black,
                      ),
                      child: Column(
                        children: [
                          const Spacer(flex: 2),
                          Text(data['Name'] ?? 'No name'),
                          const Spacer(flex: 1),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 4.0,
                            children: [
                              const Text('Stock Available:'),
                              Text(
                                  data['Stock Available']?.toString() ?? 'N/A'),
                            ],
                          ),
                          const Spacer(flex: 1),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 4.0,
                            children: [
                              const Text('Price [per kg]:'),
                              Text('Rs. ${data['Price']?.toString() ?? "N/A"}'),
                            ],
                          ),
                          const Spacer(flex: 1),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(50, 25),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14.0, vertical: 10.0),
                              backgroundColor:
                                  Theme.of(context).colorScheme.secondary,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => viewDetails(data),
                            child: const Text(
                              'View Details',
                              style: TextStyle(fontSize: 10),
                            ),
                          ),
                          const Spacer(flex: 2),
                        ],
                      ),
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
