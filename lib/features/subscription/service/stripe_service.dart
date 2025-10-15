import 'dart:convert';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;

class StripeService {
  static Future<void> init() async {
    Stripe.publishableKey = '';
    
    await Stripe.instance.applySettings();
  }
  static Future<void> makePayment(double amount, String currency) async {
    try {
      final int amountInCents = (amount * 100).toInt();
      final paymentIntent = await _createPaymentIntent(amountInCents, currency);
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: paymentIntent['client_secret'],
          merchantDisplayName: 'Your App Name',
        ),
      );
      await Stripe.instance.presentPaymentSheet();
      if (kDebugMode) {
        print('\$$amount payment successful');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Payment error: $e');
      }
    }
  }
  static Future<Map<String, dynamic>> _createPaymentIntent(int amount, String currency) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        headers: {
          'Authorization': '',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'amount': amount.toString(),
          'currency': currency,
        },
      );
      return jsonDecode(response.body);
    } catch (err) {
      throw Exception('Failed to create payment intent: $err');
    }
  }
}
