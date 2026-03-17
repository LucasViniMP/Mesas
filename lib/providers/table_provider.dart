import 'package:flutter/material.dart';
import 'package:myapp/mocks/app_data.dart';
import 'package:myapp/models/order_model.dart';
import 'package:myapp/models/table_model.dart';

class TableProvider with ChangeNotifier {
  final List<TableModel> _tables = AppData.tables;

  List<TableModel> get tables => _tables;

  void addOrderToTable(String tableId, Order order) {
    final table = _tables.firstWhere((t) => t.id == tableId);
    table.orders.add(order);
    notifyListeners();
  }
}
