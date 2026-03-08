import 'dart:math';

class PaymentService {
  Future<Map<String, dynamic>> processPayment({
    required String cardNumber,
    required String expiryDate,
    required String cvv,
    required double amount,
  }) async {
    
    await Future.delayed(const Duration(seconds: 2));

    
    if (cardNumber.length < 13 || cardNumber.length > 19) {
      throw Exception('Invalid Card Number');
    }
    if (cvv.length < 3 || cvv.length > 4) {
      throw Exception('Invalid CVV');
    }

    
    final random = Random();
    final success = random.nextDouble() < 0.9;

    if (success) {
      return {
        'success': true,
        'paymentId': 'txn_${random.nextInt(1000000)}',
      };
    } else {
      throw Exception('Payment Declined by Bank');
    }
  }
}
