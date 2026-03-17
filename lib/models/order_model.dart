import 'package:myapp/models/order_item_model.dart';

enum OrderStatus {
  sentToClerk,
  confirmed,
  sentToKitchen,
  preparing,
  ready,
  delivered,
  canceled,
}

class Order {
  final String id;
  final String tableId;
  final List<OrderItem> items;
  final String? observation;
  final DateTime createdAt;
  OrderStatus status;

  Order({
    required this.id,
    required this.tableId,
    required this.items,
    this.observation,
    required this.createdAt,
    required this.status,
  });

  // Adiciona um getter para calcular o total do pedido
  double get total =>
      items.fold(0.0, (sum, item) => sum + item.total);
}
