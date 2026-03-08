import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/models.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  

  

  Stream<List<Product>> getProducts() {
    return _firestore.collection('products')
      
      .snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Product(
          id: doc.id,
          name: data['name'],
          price: (data['price'] as num).toDouble(),
          image: data['image'],
          description: data['description'],
          averageRating: (data['averageRating'] as num?)?.toDouble() ?? 0.0,
          ratingCount: data['ratingCount'] ?? 0,
        );
      }).toList();
    });
  }

  

  Future<List<Product>> getProductsFuture() async {
    final snapshot = await _firestore.collection('products').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Product(
        id: doc.id,
        name: data['name'],
        price: (data['price'] as num).toDouble(),
        image: data['image'],
        description: data['description'],
        averageRating: (data['averageRating'] as num?)?.toDouble() ?? 0.0,
        ratingCount: (data['ratingCount'] as num?)?.toInt() ?? 0,
      );
    }).toList();
  }

  
  Future<void> addProduct(Map<String, dynamic> productData) async {
    await _firestore.collection('products').add(productData);
  }


  
  Future<void> deleteProduct(String productId) async {
    await _firestore.collection('products').doc(productId).delete();
  }

  

  
  Future<void> addToCart(String userId, Product product) async {
    final cartRef = _firestore.collection('users').doc(userId).collection('cart');
    

    final query = await cartRef.where('name', isEqualTo: product.name).limit(1).get();

    if (query.docs.isNotEmpty) {
      
      final docId = query.docs.first.id;
      final currentQty = query.docs.first.data()['quantity'] ?? 0;
      await cartRef.doc(docId).update({'quantity': currentQty + 1});
    } else {
      
      await cartRef.add({
        'name': product.name,
        'price': product.price,
        'image': product.image,
        'quantity': 1,
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }
  Future<void> decrementFromCart(String userId, String productName) async {
    final cartRef = _firestore.collection('users').doc(userId).collection('cart');
    final query = await cartRef.where('name', isEqualTo: productName).limit(1).get();

    if (query.docs.isNotEmpty) {
      final doc = query.docs.first;
      final currentQty = doc.data()['quantity'] ?? 0;
      if (currentQty > 1) {
        await doc.reference.update({'quantity': currentQty - 1});
      } else {
        await doc.reference.delete();
      }
    }
  }

  Stream<List<CartItem>> getCart(String userId) {
    return _firestore.collection('users').doc(userId).collection('cart').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return CartItem(
          product: Product(
            id: null, 
            name: data['name'],
            price: (data['price'] as num).toDouble(),
            image: data['image'],
            description: '', 
            averageRating: 0.0, 
            ratingCount: 0,
          ),
          quantity: data['quantity'],
        );
      }).toList();
    });
  }

  
  Future<void> removeFromCart(String userId, String productName) async {
    final cartRef = _firestore.collection('users').doc(userId).collection('cart');
    final query = await cartRef.where('name', isEqualTo: productName).get();
    for (var doc in query.docs) {
      await doc.reference.delete();
    }
  }
  
  
  Future<void> clearCart(String userId) async {
    final cartRef = _firestore.collection('users').doc(userId).collection('cart');
    final snapshot = await cartRef.get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  

  Future<void> placeOrder(String userId, List<CartItem> items, double total, String paymentId) async {
    await _firestore.collection('orders').add({
      'userId': userId,
      'totalAmount': total,
      'status': 'pending',
      'paymentId': paymentId,
      'createdAt': FieldValue.serverTimestamp(),
      'items': items.map((item) => {
        'name': item.product.name,
        'price': item.product.price,
        'quantity': item.quantity,
        'image': item.product.image,
      }).toList(),
    });
  }
  
  
  Stream<QuerySnapshot> getAllOrders() {
    return _firestore.collection('orders').orderBy('createdAt', descending: true).snapshots();
  }
  
  
   Stream<QuerySnapshot> getUserOrders(String userId) {
    return _firestore.collection('orders')
        .where('userId', isEqualTo: userId)
        
        .snapshots();
  }
  
  Future<void> updateOrderStatus(String orderId, String status) async {
    await _firestore.collection('orders').doc(orderId).update({'status': status});
  }

  

  Future<void> addRating(String productName, double rating) async {
    
    final snapshot = await _firestore.collection('products').where('name', isEqualTo: productName).limit(1).get();
    if (snapshot.docs.isNotEmpty) {
      final doc = snapshot.docs.first;
      final currentAvg = (doc.data()['averageRating'] as num?)?.toDouble() ?? 0.0;
      final currentCount = doc.data()['ratingCount'] ?? 0;

      
      final newCount = currentCount + 1;
      final newAvg = ((currentAvg * currentCount) + rating) / newCount;

      await doc.reference.update({
        'averageRating': newAvg,
        'ratingCount': newCount,
      });
    }
  }
}
