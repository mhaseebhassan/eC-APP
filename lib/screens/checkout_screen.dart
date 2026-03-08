import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../services/database_service.dart';
import '../services/payment_service.dart';
import '../data/models.dart'; 
import 'package:firebase_auth/firebase_auth.dart';

class CheckoutScreen extends StatefulWidget {
  final User user;
  final List<CartItem> cartItems;
  final double total;
  final VoidCallback onOrderPlaced;

  const CheckoutScreen({
    super.key,
    required this.user,
    required this.cartItems,
    required this.total,
    required this.onOrderPlaced,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String paymentMethod = 'Credit Card'; 
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  
  
  final _cardNumController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  bool _isLoading = false;

  final DatabaseService _dbService = DatabaseService();
  final PaymentService _paymentService = PaymentService();

  void _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cart is empty')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      String paymentId = 'COD';
      
      if (paymentMethod == 'Credit Card') {
        final result = await _paymentService.processPayment(
          cardNumber: _cardNumController.text.replaceAll(' ', ''),
          expiryDate: _expiryController.text,
          cvv: _cvvController.text,
          amount: widget.total,
        );
        paymentId = result['paymentId'];
      }

      await _dbService.placeOrder(
        widget.user.uid,
        widget.cartItems,
        widget.total,
        paymentId,
      );

      await _dbService.clearCart(widget.user.uid);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order Placed Successfully!')),
        );
        widget.onOrderPlaced();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    appBar: AppBar(
      title: const Text(
        'Checkout',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      backgroundColor: AppColors.darkGray,
      foregroundColor: AppColors.white,
      elevation: 4,
      shadowColor: Colors.black26,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Shipping Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'Address', border: OutlineInputBorder()),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: 'Phone', border: OutlineInputBorder()),
                  keyboardType: TextInputType.phone,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 20),
                
                const Text('Payment Method', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                DropdownButtonFormField<String>(
                  value: paymentMethod,
                  items: const [
                    DropdownMenuItem(value: 'Cash on Delivery', child: Text('Cash on Delivery')),
                    DropdownMenuItem(value: 'Credit Card', child: Text('Credit Card (Simulated)')),
                  ],
                  onChanged: (value) => setState(() => paymentMethod = value!),
                ),
                
                if (paymentMethod == 'Credit Card') ...[
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _cardNumController,
                    decoration: const InputDecoration(labelText: 'Card Number', border: OutlineInputBorder(), hintText: '1234 5678 1234 5678'),
                    keyboardType: TextInputType.number,
                    validator: (v) => v!.length < 13 ? 'Invalid Card' : null,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _expiryController,
                          decoration: const InputDecoration(labelText: 'Expiry (MM/YY)', border: OutlineInputBorder()),
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _cvvController,
                          decoration: const InputDecoration(labelText: 'CVV', border: OutlineInputBorder()),
                          keyboardType: TextInputType.number,
                          validator: (v) => v!.length < 3 ? 'Invalid' : null,
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 20),
                Text('Total: \$${widget.total.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _placeOrder,
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: _isLoading 
                        ? const CircularProgressIndicator(color: Colors.white) 
                        : const Text('Place Order', style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
