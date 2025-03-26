import 'package:farmlink/cart_provider.dart';
import 'custom_widgets.dart';
import 'package:farmlink/payment.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'payment_provider.dart';

class ProductDetails extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetails({super.key, required this.product});

  @override
  State<ProductDetails> createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<ProductDetails> {
  List<String> paymentMode = ['Online Payment', 'COD'];
  final userID = FirebaseAuth.instance.currentUser?.uid;
  late List<dynamic> verifyAddress;
  final quantityController = TextEditingController();
  late final String productID;

  String? paymentModeValue;
  String? fetchedAddress;
  String? address;
  String? paymentID;
  String? vendorID;
  int? quantity;

  @override
  void initState() {
    super.initState();
    productID = widget.product['ID'];
    verifyAddress = [];
    vendorID = widget.product['User ID'];
    final payment =
        Provider.of<PaymentProvider>(context, listen: false).paymentId;
    paymentID = payment is String ? payment : null;
    fetchAddress().then((_) {
      setState(() {
        verifyAddress = [address ?? 'No address found'];
      });
    });

    quantityController.addListener(() {
      String currentText = quantityController.text.trim();
      if (currentText.isNotEmpty && int.tryParse(currentText) != null) {
        if (!currentText.endsWith('kg')) {
          quantityController.value = quantityController.value.copyWith(
            text: '$currentText kg',
            selection: TextSelection.collapsed(offset: currentText.length + 3),
          );
        }
      } else if (currentText.isEmpty) {
        quantityController.clear();
      }
    });
  }

  // Fetch address
  Future<void> fetchAddress() async {
    final fetchedAddress = await FirebaseFirestore.instance
        .collection('User Profile')
        .where('User ID', isEqualTo: userID)
        .get()
        .then((snapshot) => snapshot.docs.isNotEmpty
            ? snapshot.docs.first['Home Address']
            : null);

    setState(() {
      address = fetchedAddress;
      verifyAddress = [address ?? 'No address found'];
    });
  }

  // Add to Cart Method
  void addToCart() {
    String quantityText = quantityController.text.trim();
    // Remove any 'kg' at the end and check if it is a valid integer
    quantityText = quantityText.replaceAll('kg', '').trim();

    if (quantityText.isEmpty ||
        int.tryParse(quantityText) == null ||
        int.parse(quantityText) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid quantity')),
      );
      return;
    }

    int quantityValue = int.parse(quantityText); // Parse the valid quantity
    final cartItem = {
      'Product ID': productID,
      'Name': widget.product['Name'],
      'Category': widget.product['Category'],
      'Price': widget.product['Price'],
      'Quantity': quantityValue,
      'Seller': widget.product['Seller Type'],
      'Location': widget.product['Location'],
    };

    Provider.of<CartProvider>(context, listen: false).addProduct(cartItem);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text(
        'Product Added to cart successfully!',
      )),
    );
  }

  // Place Order Method
  Future<void> placeOrder() async {
    String quantityText = quantityController.text.trim();
    // Remove any 'kg' at the end and check if it is a valid integer
    quantityText = quantityText.replaceAll('kg', '').trim();

    if (quantityText.isEmpty ||
        int.tryParse(quantityText) == null ||
        int.parse(quantityText) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid quantity')),
      );
      return;
    }

    int quantityValue = int.parse(quantityText); // Parse the valid quantity

    await FirebaseFirestore.instance.collection('Orders').add({
      'Vendor ID': vendorID,
      'User ID': userID,
      'Product ID': productID,
      'Quantity Ordered': quantityValue,
      'Payment Mode': paymentModeValue,
      'Payment ID': paymentModeValue == 'COD' ? 'NA' : (paymentID ?? 'NA'),
      'Payment Status': paymentID != null,
      'Delivery Status': 'Pending',
      'Order Date': Timestamp.now(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Your Order is placed successfully!')),
    );
  }

  void redirectToPaymentScreen() {
    final int price = int.tryParse(widget.product['Price'].toString()) ?? 0;
    String quantityText = quantityController.text.trim();
    quantityText = quantityText.replaceAll('kg', '').trim();

    if (quantityText.isEmpty ||
        int.tryParse(quantityText) == null ||
        int.parse(quantityText) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid quantity')),
      );
      return;
    }

    int quantityValue = int.parse(quantityText); // Parse the valid quantity

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentScreen(
          vendorID: vendorID,
          price: price,
          productID: productID,
          userID: userID,
          paymentModeValue: paymentModeValue,
          quantity: quantityValue,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: const Text('Product Details'),
      ),
      body: FutureBuilder(
        future: FirebaseFirestore.instance.collection('Products').get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData) {
            return const Text('No data here');
          }
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: DefaultTextStyle(
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                  fontFamily: 'Roboto',
                  color: Colors.black),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Product Description',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Text(
                    'Crop Name: ${widget.product['Name']}',
                  ),
                  Text(
                    'Category: ${widget.product['Category']}',
                  ),
                  Text(
                    'Stock Available: ${widget.product['Stock Available']}',
                  ),
                  Text(
                    'Price[per kg]: Rs.${widget.product['Price']}',
                  ),
                  Text(
                    'Seller: ${widget.product['Seller Type']}',
                  ),
                  Text(
                    'Location: ${widget.product['Location']}',
                  ),
                  Text(
                    'Delivery Type: ${widget.product['Delivery Type']}',
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8.0)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Discount Offer',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            'No offers available at the moment. Check back soon!',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  CustomDropdown(
                    label: "Verify Address",
                    value: address,
                    items: verifyAddress,
                    onChanged: (newValue) {
                      setState(() {
                        address = newValue;
                      });
                    },
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  CustomDropdown(
                    label: "Select Payment Mode",
                    value: paymentModeValue,
                    items: paymentMode,
                    onChanged: (newValue) {
                      setState(() {
                        paymentModeValue = newValue;
                      });
                    },
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  CustomFormField(
                      controller: quantityController,
                      placeholder: 'Enter Quantity'),
                  const SizedBox(
                    height: 5,
                  ),
                  Center(
                    child: Wrap(
                      spacing: 10,
                      children: [
                        GestureDetector(
                          onTap: addToCart,
                          child: const Chip(
                            padding: EdgeInsets.all(16.0),
                            label: Text(
                              'Add to Cart',
                              style: TextStyle(color: Colors.white),
                            ),
                            backgroundColor: Colors.black,
                          ),
                        ),
                        GestureDetector(
                          onTap: paymentModeValue == 'COD'
                              ? placeOrder
                              : redirectToPaymentScreen,
                          child: Chip(
                              padding: const EdgeInsets.all(16.0),
                              label: const Text(
                                'Place Order',
                                style: TextStyle(color: Colors.white),
                              ),
                              backgroundColor:
                                  Theme.of(context).colorScheme.primary),
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
