import 'package:flutter/material.dart';
import 'package:myapp/mocks/app_data.dart';
import 'package:myapp/models/order_model.dart';

class OrderProvider with ChangeNotifier {
  final List<Order> _orders = AppData.orders;

  List<Order> get orders => _orders;

  void addOrder(Order order) {
    _orders.add(order);
    notifyListeners();
  }

  void updateOrderStatus(String orderId, OrderStatus newStatus) {
    final order = _orders.firstWhere((o) => o.id == orderId);
    order.status = newStatus;
    notifyListeners();
  }
}
