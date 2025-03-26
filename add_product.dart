import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'custom_widgets.dart';

class AddProduct extends StatefulWidget {
  const AddProduct({super.key});

  @override
  State<AddProduct> createState() => _AddProductState();
}

class _AddProductState extends State<AddProduct> {
  List<String> category = [
    'Fruits',
    'Vegetables',
    'Grains',
    'Herbs',
    'Nuts',
    'Legumes'
  ];
  List<String> sellerType = ['Farmer', 'Supplier'];
  List<String> deliveryDetail = ['Pick Up', 'Home Delivery'];
  bool isLoading = false;

  String? categoryValue;
  String? sellerValue;
  String? deliveryValue;
  String? docId; // Ge

  // TextField Controllers
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final quantityController = TextEditingController();
  final locationController = TextEditingController();
  final discountController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  // Setting Default Values
  @override
  void initState() {
    super.initState();
    categoryValue = category[0];
    sellerValue = sellerType[0];
    deliveryValue = deliveryDetail[0];
  }

  // Upload details to Firestore
  Future<void> uploadDetails() async {
    if (formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });
      try {
        DocumentReference docRef =
            await FirebaseFirestore.instance.collection('Products').add({
          'User ID': FirebaseAuth.instance.currentUser?.uid,
          'Name': nameController.text.trim(),
          'Category': categoryValue,
          'Price': priceController.text.trim(),
          'Stock Available': quantityController.text.trim(),
          'Seller Type': sellerValue,
          'Location': locationController.text.trim(),
          'Delivery Type': deliveryValue,
          'Discount Offer': discountController.text.trim(),
          'Availability': true,
        });

        String docId = docRef.id; // Firestore auto-generates the ID
        await docRef.update({
          'ID': docId, // Set the document ID as the 'ID' field in the document
        });

        setState(() {
          isLoading = false;
        });

        // Clear fields after successful upload
        nameController.clear();
        priceController.clear();
        quantityController.clear();
        locationController.clear();
        discountController.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: const Text(
            'Crop details uploaded successfully!',
          )),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              backgroundColor: Colors.red[400],
              content: const Text(
                'Failed to upload details!',
                style: TextStyle(color: Colors.black),
              )),
        );
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    quantityController.dispose();
    locationController.dispose();
    discountController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 60.0,
        title: const Text(
          "Add Product",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        centerTitle: true,
      ),
      resizeToAvoidBottomInset: true,
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SafeArea(
          child: DefaultTextStyle(
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              fontFamily: 'Roboto',
            ),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomFormField(
                        controller: nameController,
                        placeholder: 'Crop Name',
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      CustomDropdown(
                        label: 'Category',
                        value: categoryValue,
                        items: category,
                        onChanged: (newValue) {
                          setState(() {
                            categoryValue = newValue;
                          });
                        },
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      CustomFormField(
                        controller: priceController,
                        placeholder: 'Price (per kg)',
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      CustomFormField(
                        controller: quantityController,
                        placeholder: 'Stock Available',
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      CustomDropdown(
                        label: 'Seller Type',
                        value: sellerValue,
                        items: sellerType,
                        onChanged: (newValue) {
                          setState(() {
                            sellerValue = newValue;
                          });
                        },
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      CustomFormField(
                        controller: locationController,
                        placeholder: 'Location',
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      CustomFormField(
                        controller: discountController,
                        placeholder:
                            'Discount Offers[Write "None" if not applicable]',
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      CustomDropdown(
                        label: 'Delivery Type',
                        value: deliveryValue,
                        items: deliveryDetail,
                        onChanged: (newValue) {
                          setState(() {
                            deliveryValue = newValue;
                          });
                        },
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Center(
                        child: ElevatedButton(
                            onPressed: isLoading ? null : uploadDetails,
                            style: ElevatedButton.styleFrom(
                              elevation: 8.0,
                              backgroundColor:
                                  Theme.of(context).colorScheme.secondary,
                              foregroundColor: Colors.white,
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Upload Details')),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
