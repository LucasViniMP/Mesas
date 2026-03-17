class OrderItem {
  final String id;
  final String name;
  final double price;
  int quantity;

  OrderItem({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
  });

  double get total => price * quantity;
}
