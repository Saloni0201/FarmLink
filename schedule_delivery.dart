import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'custom_widgets.dart';

class ScheduleDelivery extends StatefulWidget {
  final String? deliveryAgentID;

  const ScheduleDelivery({super.key, required this.deliveryAgentID});

  @override
  State<ScheduleDelivery> createState() => _ScheduleDeliveryState();
}

class _ScheduleDeliveryState extends State<ScheduleDelivery> {
  List<String> paymentStatus = ['Pending', 'Paid'];

  final nameController = TextEditingController();
  final contactController = TextEditingController();
  final addressController = TextEditingController();
  final orderIDController = TextEditingController();
  final totalAmountController = TextEditingController();
  final dateController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool isLoading = false;

  String? paymentStatusValue;

  // Setting Default Values
  @override
  void initState() {
    super.initState();
    paymentStatusValue = paymentStatus[0];
  }

  Future<void> _pickDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      dateController.text = "${pickedDate.toLocal()}".split(' ')[0];
    }
  }

  Future<void> addDeliveryDetails() async {
    if (formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });
      try {
        await FirebaseFirestore.instance.collection('Deliveries').add({
          'Delivery Agent ID': widget.deliveryAgentID,
          'Order ID': orderIDController.text.trim(),
          'Home Address': addressController.text.trim(),
          'Customer Name': nameController.text.trim(),
          'Contact Number': contactController.text.trim(),
          'Payment Status': paymentStatusValue,
          'Total Amount': totalAmountController.text.trim(),
          'Delivery Date': dateController.text.trim(),
        });

        setState(() {
          isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("The Delivery has been scheduled successfully!")));
      } catch (e) {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red[400],
            content: Text(
              'Failed to upload details: $e',
              style: const TextStyle(color: Colors.black),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: DefaultTextStyle(
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            fontFamily: 'Roboto',
          ),
          child: Form(
            key: formKey,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Schedule Delivery",
                    style: TextStyle(
                        fontSize: 20,
                        color: Colors.black,
                        fontWeight: FontWeight.bold),
                  ),
                  const Divider(
                    color: Colors.grey,
                    height: 20,
                    thickness: 2,
                    indent: 20,
                    endIndent: 20,
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  CustomFormField(
                      controller: nameController, placeholder: 'Customer Name'),
                  const SizedBox(
                    height: 20,
                  ),
                  CustomFormField(
                      controller: contactController,
                      placeholder: 'Contact Number'),
                  const SizedBox(
                    height: 20,
                  ),
                  CustomFormField(
                      controller: addressController,
                      placeholder: 'Home Address'),
                  const SizedBox(
                    height: 20,
                  ),
                  CustomFormField(
                      controller: orderIDController, placeholder: 'Order ID'),
                  const SizedBox(
                    height: 20,
                  ),
                  CustomDropdown(
                    label: 'Payment Status',
                    value: paymentStatusValue,
                    items: paymentStatus,
                    onChanged: (newValue) {
                      setState(() {
                        paymentStatusValue = newValue;
                      });
                    },
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  CustomFormField(
                      controller: totalAmountController,
                      placeholder: 'Total Amount'),
                  const SizedBox(
                    height: 20,
                  ),
                  SizedBox(
                    height: 50,
                    child: TextFormField(
                      readOnly: true,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Roboto',
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'is required';
                        }
                        return null;
                      },
                      controller: dateController,
                      decoration: InputDecoration(
                        suffixIcon: IconButton(
                            onPressed: () => _pickDate(context),
                            icon: const Icon(Icons.calendar_today)),
                        hintText: "Select Delivery Date",
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(width: 1.0),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide:
                              const BorderSide(color: Colors.black, width: 2.0),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Theme.of(context).colorScheme.secondary,
                        foregroundColor: Colors.white),
                    onPressed: isLoading ? null : addDeliveryDetails,
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Upload Details',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
