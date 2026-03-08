class Product {
  final String? id;
  final String name;
  final double price;
  final String image;
  final String description;
  final double averageRating;
  final int ratingCount;

  Product({
    this.id,
    required this.name,
    required this.price,
    required this.image,
    this.description = '...',
    this.averageRating = 0.0,
    this.ratingCount = 0,
  });
}

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});
}
