import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart'; 
import '../constants/app_colors.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text("Please login to view history")));
    }

    final dbService = DatabaseService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History'),
        backgroundColor: AppColors.darkGray,
        foregroundColor: AppColors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: dbService.getUserOrders(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
             return Center(child: SelectableText('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No orders found'));
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final data = orders[index].data() as Map<String, dynamic>;
              final orderId = orders[index].id;
              final total = data['totalAmount'] ?? 0.0;
              final status = data['status'] ?? 'pending';
              final date = (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
              final items = (data['items'] as List?) ?? [];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ExpansionTile(
                  title: Text('Order #${orderId.substring(orderId.length - 4)}'),
                  subtitle: Text('${DateFormat('MMM dd, yyyy').format(date)} - \$$total'),
                  trailing: Chip(
                    label: Text(status.toUpperCase(), style: const TextStyle(fontSize: 10)),
                    backgroundColor: status == 'delivered' ? Colors.green[100] : Colors.orange[100],
                  ),
                  children: items.map<Widget>((item) {
                    return ListTile(
                      leading: item['image'].startsWith('http') 
                          ? Image.network(item['image'], width: 40, height: 40, fit: BoxFit.cover)
                          : Image.asset(item['image'], width: 40, height: 40, fit: BoxFit.cover),
                      title: Text(item['name']),

                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('x${item['quantity']}'),
                          if (status == 'delivered')
                            TextButton(
                              onPressed: () => _showRatingDialog(context, item['name']),
                              child: const Text('Rate'),
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }


  void _showRatingDialog(BuildContext context, String productName) {
    showDialog(
      context: context,
      builder: (context) {
        double rating = 5.0;
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Rate $productName'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('How was your experience?'),
                  const SizedBox(height: 10),
                  FittedBox(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            index < rating ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                          ),
                          onPressed: () => setState(() => rating = index + 1.0),
                        );
                      }),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () async {
                    await DatabaseService().addRating(productName, rating);
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
