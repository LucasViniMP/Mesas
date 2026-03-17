import 'package:myapp/models/menu_item_model.dart';
import 'package:myapp/models/order_item_model.dart';
import 'package:myapp/models/order_model.dart';
import 'package:myapp/models/table_model.dart';

class AppData {
  static final List<MenuItemModel> menuItems = [
    MenuItemModel(id: '1', name: 'Hambúrguer Clássico', price: 25.50, category: 'Pratos Principais'),
    MenuItemModel(id: '2', name: 'Pizza Margherita', price: 45.00, category: 'Pratos Principais'),
    MenuItemModel(id: '3', name: 'Salada Caesar', price: 35.75, category: 'Pratos Principais'),
    MenuItemModel(id: '4', name: 'Bife à Parmegiana', price: 55.00, category: 'Pratos Principais'),
    MenuItemModel(id: '5', name: 'Lasanha à Bolonhesa', price: 48.50, category: 'Pratos Principais'),
    MenuItemModel(id: '6', name: 'Coca-Cola (Lata)', price: 6.00, category: 'Bebidas'),
    MenuItemModel(id: '7', name: 'Suco de Laranja (500ml)', price: 12.00, category: 'Bebidas'),
    MenuItemModel(id: '8', name: 'Água Mineral (sem gás)', price: 4.50, category: 'Bebidas'),
    MenuItemModel(id: '9', name: 'Cerveja Artesanal IPA', price: 22.00, category: 'Bebidas'),
    MenuItemModel(id: '10', name: 'Pudim de Leite', price: 15.00, category: 'Sobremesas'),
    MenuItemModel(id: '11', name: 'Torta Holandesa (fatia)', price: 18.50, category: 'Sobremesas'),
    MenuItemModel(id: '12', name: 'Petit Gâteau', price: 24.00, category: 'Sobremesas'),
  ];

  static final List<Order> orders = [
    Order(
        id: 'o1',
        tableId: 't1',
        items: [OrderItem(id: '1', name: 'Hambúrguer Clássico', price: 25.50)],
        observation: 'Sem cebola',
        createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
        status: OrderStatus.ready),
  ];

  static final List<TableModel> tables = [
    TableModel(id: 't1', number: 1, orders: orders.where((o) => o.tableId == 't1').toList()),
    TableModel(id: 't2', number: 2, orders: orders.where((o) => o.tableId == 't2').toList()),
    TableModel(id: 't3', number: 3, orders: orders.where((o) => o.tableId == 't3').toList()),
    TableModel(id: 't4', number: 4, orders: orders.where((o) => o.tableId == 't4').toList()),
    TableModel(id: 't5', number: 5, orders: orders.where((o) => o.tableId == 't5').toList()),
    TableModel(id: 't6', number: 6, orders: orders.where((o) => o.tableId == 't6').toList()),
  ];
}
