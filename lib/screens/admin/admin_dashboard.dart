import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../services/auth_service.dart';
import '../../data/models.dart'; 
import 'add_edit_product_screen.dart';
import '../../constants/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final DatabaseService _dbService = DatabaseService();
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  void _logout() async {
    await _authService.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: AppColors.darkGray,
        foregroundColor: AppColors.white,
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.white,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.accent,
          tabs: const [
            Tab(text: 'Products'),
            Tab(text: 'Orders'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildProductsTab(),
          _buildOrdersTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditProductScreen()));
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildProductsTab() {
    return StreamBuilder<List<Product>>(
      stream: _dbService.getProducts(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final products = snapshot.data!;

        return ListView.builder(
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ListTile(
              leading: product.image.startsWith('http')
                  ? Image.network(product.image, width: 50, errorBuilder: (c,o,s) => const Icon(Icons.broken_image))
                  : Image.asset(product.image, width: 50, errorBuilder: (c,o,s) => const Icon(Icons.image)),
              title: Text(product.name),
              subtitle: Text('\$${product.price}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  if (product.id != null) {
                    _dbService.deleteProduct(product.id!);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product deleted successfully')));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: Product ID is missing')));
                  }
                },
              ),
              onTap: () {
                
                
                
              },
            );
          },
        );
      },
    );
  }

  Widget _buildOrdersTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _dbService.getAllOrders(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        
        final orders = snapshot.data!.docs;
        if (orders.isEmpty) return const Center(child: Text('No Orders yet'));

        return ListView.builder(
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final orderData = orders[index].data() as Map<String, dynamic>;
            final orderId = orders[index].id;
            final status = orderData['status'] ?? 'pending';
            final total = orderData['totalAmount'] ?? 0.0;
            final items = (orderData['items'] as List?) ?? [];

            return Card(
              margin: const EdgeInsets.all(8),
              child: ExpansionTile(
                title: Text('Order #...${orderId.substring(orderId.length - 4)} - \$$total'),
                subtitle: Text('Status: $status'),
                trailing: PopupMenuButton<String>(
                  onSelected: (val) => _dbService.updateOrderStatus(orderId, val),
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'pending', child: Text('Pending')),
                    const PopupMenuItem(value: 'processing', child: Text('Processing')),
                    const PopupMenuItem(value: 'shipped', child: Text('Shipped')),
                    const PopupMenuItem(value: 'delivered', child: Text('Delivered')),
                  ],
                  child: Chip(label: Text(status), backgroundColor: _getStatusColor(status)),
                ),
                children: items.map<Widget>((item) {
                  return ListTile(
                    title: Text('${item['name']} (x${item['quantity']})'),
                    trailing: Text('\$${item['price']}'),
                  );
                }).toList(),
              ),
            );
          },
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.orange[100]!;
      case 'processing': return Colors.blue[100]!;
      case 'shipped': return Colors.purple[100]!;
      case 'delivered': return Colors.green[100]!;
      default: return Colors.grey[200]!;
    }
  }
}
