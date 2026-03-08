import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/about_screen.dart';
import 'data/models.dart';
import 'constants/app_colors.dart';
import 'services/database_service.dart';
import 'services/auth_service.dart';
import 'screens/admin/admin_dashboard.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ByteCartApp());
}

class ByteCartApp extends StatelessWidget {
  const ByteCartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ByteCart',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.lightGray,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.darkGray,
          foregroundColor: AppColors.white,
          elevation: 4,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            elevation: 3,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
          ),
        ),
      ),
      home: StreamBuilder<User?>(
        stream: AuthService().authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.active) {
            final user = snapshot.data;
            if (user == null) {

              AuthService().signInAnonymously();
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }

            return FutureBuilder<String>(
              future: AuthService().getUserRole(),
              builder: (context, roleSnap) {
                if (roleSnap.connectionState == ConnectionState.waiting) {
                  return const Scaffold(body: Center(child: CircularProgressIndicator()));
                }
                if (roleSnap.data == 'admin') {
                  return const AdminDashboard();
                }
                return RootNav(user: user);
              },
            );
          }
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        },
      ),
    );
  }
}

class RootNav extends StatefulWidget {
  final User user;
  const RootNav({super.key, required this.user});

  @override
  State<RootNav> createState() => _RootNavState();
}

class _RootNavState extends State<RootNav> {
  int _selectedIndex = 0;
  final DatabaseService _dbService = DatabaseService();

  static const int _homeIndex = 0;
  static const int _cartIndex = 1;
  static const int _checkoutIndex = 2;


  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  void _handleAddToCart(Product product) {
    _dbService.addToCart(widget.user.uid, product);
    _showSnackBar('${product.name} added to cart!');
  }

  void _goToCart() => _selectTab(_cartIndex);
  void _goToCheckout() => _selectTab(_checkoutIndex);

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CartItem>>(
      stream: _dbService.getCart(widget.user.uid),
      builder: (context, snapshot) {
        final cartItems = snapshot.data ?? [];
        final totalItems = cartItems.fold(0, (sum, item) => sum + item.quantity);
        final totalCost = cartItems.fold(0.0, (sum, item) => sum + (item.product.price * item.quantity));

        final pages = [
          HomeScreen(onAddToCart: _handleAddToCart, onCartTap: _goToCart, cartCount: totalItems),
          CartScreen(user: widget.user, cart: cartItems, onCheckout: _goToCheckout), 
          CheckoutScreen(user: widget.user, cartItems: cartItems, total: totalCost, onOrderPlaced: () => _selectTab(_homeIndex)), 
          const AboutScreen(),
        ];

        return Scaffold(
          body: SafeArea(child: pages[_selectedIndex]),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _selectTab,
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColors.white,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.textLight,
            items: [
              const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(
                icon: Badge(
                  isLabelVisible: totalItems > 0,
                  label: Text(totalItems.toString()),
                  child: const Icon(Icons.shopping_cart),
                ),
                label: 'Cart',
              ),
              const BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Checkout'),
              const BottomNavigationBarItem(icon: Icon(Icons.info_outline), label: 'About'),
            ],
          ),
        );
      }
    );
  }
}