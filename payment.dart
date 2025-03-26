import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PaymentScreen extends StatefulWidget {
  final String? productID;
  final String? userID;
  final int? quantity;
  final String? paymentModeValue;
  final String? vendorID;
  final int? price;

  PaymentScreen(
      {super.key,
      required this.productID,
      required this.userID,
      required this.paymentModeValue,
      required this.quantity,
      required this.vendorID,
      required this.price});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late Razorpay _razorpay;
  bool _paymentSuccessful = false;

  @override
  void initState() {
    super.initState();

    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    if (widget.paymentModeValue == 'COD') {
      _placeOrder(); // Directly place order for COD
    }
  }

  void _placeOrder({String? paymentId}) async {
    try {
      await FirebaseFirestore.instance.collection('Orders').add({
        'Vendor ID': widget.vendorID,
        'Product ID': widget.productID,
        'User ID': widget.userID,
        'Quantity': widget.quantity,
        'Total Amount': (widget.price ?? 0) * (widget.quantity ?? 1),
        'Payment Mode': widget.paymentModeValue,
        'Payment ID': paymentId ?? 'COD',
        'Payment Status': widget.paymentModeValue == 'COD' ? 'Pending' : 'Paid',
        'Delivery Status': 'Pending',
        'Order Date': Timestamp.now(),
      });

      setState(() {
        _paymentSuccessful = true;
      });
      print("Order placed successfully!");
    } catch (e) {
      print("Error placing order: $e");
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    _placeOrder(paymentId: response.paymentId); // Save order after payment
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    print("Payment Failed: \${response.code} - \${response.message}");
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    print("External Wallet: \${response.walletName}");
  }

  void openCheckout() {
    final int totalAmount = (widget.price ?? 0) *
        (widget.quantity ?? 1) *
        100; // Razorpay expects amount in paise
    var options = {
      'key': 'rzp_test_EMYdWENeqzC2IJ',
      'amount': totalAmount,
      'name': 'FarmLink',
      'description': 'Order Payment',
      'prefill': {
        'contact': '8347474740',
        'email': 'customer@example.com',
      },
      'external': {
        'wallets': ['paytm'],
      },
    };
    try {
      _razorpay.open(options);
    } catch (e) {
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    int totalAmount = (widget.price ?? 0) * (widget.quantity ?? 1);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Place Order',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: Center(
        child: _paymentSuccessful
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 60),
                  const SizedBox(height: 15),
                  Text(
                    "Your order is placed successfully!",
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Almost There!',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      'To place your order, please pay the required amount.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Theme.of(context).colorScheme.secondary),
                    onPressed: openCheckout,
                    child: Text(
                      "Pay ₹${totalAmount.toString()}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
