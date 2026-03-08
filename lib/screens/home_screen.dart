import 'package:flutter/material.dart';
import '../data/models.dart';
import '../widgets/product_card.dart';
import '../constants/app_colors.dart';
import '../services/database_service.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'order_history_screen.dart';
import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  final void Function(Product product) onAddToCart;
  final VoidCallback onCartTap;
  final int cartCount;

  const HomeScreen({super.key, required this.onAddToCart, required this.onCartTap, required this.cartCount});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _dbService = DatabaseService();
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
  }

  void _handleAuthAction() async {
    final user = _authService.currentUser;
    if (user != null && user.isAnonymous) {
      
      Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    } else {
      
      await _authService.signOut();
    }
  }

  void _goToHistory() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderHistoryScreen()));
  }
  String _query = '';
  
  static const List<Map<String, String>> _categories = [
    {'label': 'All', 'query': ''},
    {'label': 'iPhone', 'query': 'iphone'},
    {'label': 'MacBook', 'query': 'macbook'},
    {'label': 'Apple Watch', 'query': 'watch'},
    {'label': 'Mac Desktop', 'query': 'mac'},
    {'label': 'Audio', 'query': 'airpods'},
    {'label': 'Accessories', 'query': 'apple'},
  ];

  Widget _buildCategoryChip(String label, String query, bool isSelected) {
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : AppColors.secondary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: TextButton(
        onPressed: () => setState(() => _query = query),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.white : AppColors.textDark,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ByteCart',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: AppColors.darkGray,
        foregroundColor: AppColors.white,
        elevation: 4,
        shadowColor: Colors.black26,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Order History',
            onPressed: _goToHistory,
          ),
          FutureBuilder(
            future: _authService.authStateChanges.first, 
            
            
            builder: (context, snap) {
               final isGuest = _authService.currentUser?.isAnonymous ?? true;
                 
                 
                 return IconButton(
                   icon: Icon(isGuest ? Icons.login : Icons.logout),
                   tooltip: isGuest ? 'Login' : 'Logout',
                   onPressed: _handleAuthAction,
                 );
            }
          ),
          Stack(
            alignment: Alignment.center,
            children: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
                onPressed: widget.onCartTap,
              ),
              if (widget.cartCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      widget.cartCount.toString(),
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          children: [
        Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.darkGray,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Welcome to ByteCart',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Discover the latest tech gadgets\nat unbeatable prices!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onChanged: (val) => setState(() => _query = val),
                ),
              ),
            ),
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final isSelected = _query == category['query'];
                  return Padding(
                    padding: EdgeInsets.only(right: index < _categories.length - 1 ? 8 : 0),
                    child: _buildCategoryChip(category['label']!, category['query']!, isSelected),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'Featured Products',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            StreamBuilder<List<Product>>(
              stream: _dbService.getProducts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final allProducts = snapshot.data ?? [];
                if (allProducts.isEmpty) {
                  return const Center(child: Text('Loading products...'));
                }

                
                final filtered = allProducts.where((p) {
                  final q = _query.trim().toLowerCase();
                  if (q.isEmpty) return true;
                  final name = p.name.toLowerCase();
                  switch (q) {
                    case 'iphone': return name.contains('iphone');
                    case 'macbook': return name.contains('macbook');
                    case 'watch': return name.contains('watch');
                    case 'mac': return name.contains('imac') || name.contains('mac studio');
                    case 'airpods': return name.contains('airpods');
                    case 'apple': return name.contains('apple pencil') || name.contains('apple tv');
                    default: return name.contains(q);
                  }
                }).toList();

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.48,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final product = filtered[index];
                    return ProductCard(
                      key: ValueKey(product.name),
                      product: product, 
                      onAdd: () => widget.onAddToCart(product)
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatScreen()));
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.chat_bubble),
      ),
    );
  }
}
