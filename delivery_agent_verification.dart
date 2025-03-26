import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'custom_widgets.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DeliveryAgentVerification extends StatefulWidget {
  const DeliveryAgentVerification({super.key});

  @override
  State<DeliveryAgentVerification> createState() =>
      _DeliveryAgentVerificationState();
}

class _DeliveryAgentVerificationState extends State<DeliveryAgentVerification> {
  final vendorIDController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool isLoading = false;

  Future<void> verify() async {
    if (!formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    try {
      final vendorID = vendorIDController.text.trim();
      QuerySnapshot vendorSnapshot = await FirebaseFirestore.instance
          .collection('User Profile')
          .where('User ID', isEqualTo: vendorID)
          .get();

      if (vendorSnapshot.docs.isNotEmpty) {
        await FirebaseFirestore.instance.collection('Delivery Agents').add({
          'Delivery Agent ID': FirebaseAuth.instance.currentUser?.uid,
          'Vendor ID': vendorID
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              backgroundColor: Colors.green[300],
              content:
                  const Text('Your verification is completed successfully!')));

          Navigator.pushNamed(context, '/scheduled deliveries');
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              backgroundColor: Colors.red[300],
              content: const Text('Verification Failed! Incorrect Vendor ID')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            backgroundColor: Colors.red[300],
            content: Text('Error: ${e.toString()}')));
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Form(
        key: formKey,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Let’s Get You Set Up",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'To access your assigned deliveries, enter the Vendor ID and complete verification.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 10),
            CustomFormField(
                controller: vendorIDController, placeholder: 'Enter Vendor ID'),
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Theme.of(context).colorScheme.tertiary),
                onPressed: isLoading ? null : verify,
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Verify',
                        style: TextStyle(color: Colors.white)))
          ],
        ),
      ),
    );
  }
}
