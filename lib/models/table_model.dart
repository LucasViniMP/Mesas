import 'package:myapp/models/order_model.dart';

enum TableStatus {
  free,
  occupied,
}

class TableModel {
  final String id;
  final int number;
  TableStatus status;
  List<Order> orders;

  TableModel({
    required this.id,
    required this.number,
    this.status = TableStatus.free,
    this.orders = const [],
  });
}
