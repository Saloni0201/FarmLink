import 'package:flutter/foundation.dart';

class PaymentProvider with ChangeNotifier {
  String? _paymentId;


  String? get paymentId => _paymentId;

  void setPaymentId(String paymentId) {
    _paymentId = paymentId;
    notifyListeners();
  }

}
