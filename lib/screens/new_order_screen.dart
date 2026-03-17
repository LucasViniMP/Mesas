import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:myapp/mocks/app_data.dart';
import 'package:myapp/models/menu_item_model.dart';
import 'package:myapp/models/order_item_model.dart';
import 'package:myapp/models/order_model.dart';
import 'package:myapp/providers/order_provider.dart';
import 'package:myapp/providers/table_provider.dart';
import 'package:provider/provider.dart';

class NewOrderScreen extends StatefulWidget {
  final String tableId;

  const NewOrderScreen({
    super.key,
    required this.tableId,
  });

  @override
  State<NewOrderScreen> createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends State<NewOrderScreen> {
  final List<OrderItem> _currentOrderItems = [];
  final TextEditingController _observationController =
      TextEditingController();

  bool _isSendingOrder = false;

  final NumberFormat _currencyFormatter =
      NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  @override
  void dispose() {
    _observationController.dispose();
    super.dispose();
  }

  void _addItem(MenuItemModel menuItem) {
    setState(() {
      final existingIndex = _currentOrderItems.indexWhere(
        (item) => item.id == menuItem.id,
      );

      if (existingIndex != -1) {
        _currentOrderItems[existingIndex].quantity++;
      } else {
        _currentOrderItems.add(
          OrderItem(
            id: menuItem.id,
            name: menuItem.name,
            price: menuItem.price,
            quantity: 1,
          ),
        );
      }
    });
  }

  void _removeItem(OrderItem orderItem) {
    setState(() {
      if (orderItem.quantity > 1) {
        orderItem.quantity--;
      } else {
        _currentOrderItems.remove(orderItem);
      }
    });
  }

  Future<void> _sendOrder() async {
    if (_currentOrderItems.isEmpty || _isSendingOrder) return;

    setState(() {
      _isSendingOrder = true;
    });

    final orderProvider =
        Provider.of<OrderProvider>(context, listen: false);
    final tableProvider =
        Provider.of<TableProvider>(context, listen: false);

    await Future.delayed(const Duration(seconds: 1));

    final newOrder = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      tableId: widget.tableId,
      items: List<OrderItem>.from(_currentOrderItems),
      observation: _observationController.text.trim(),
      createdAt: DateTime.now(),
      status: OrderStatus.sentToClerk,
    );

    orderProvider.addOrder(newOrder);
    tableProvider.addOrderToTable(widget.tableId, newOrder);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pedido enviado com sucesso!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );

    context.go('/waiter/table/${widget.tableId}');
  }

  Map<String, List<MenuItemModel>> _groupMenuByCategory(
    List<MenuItemModel> menu,
  ) {
    final grouped = <String, List<MenuItemModel>>{};

    for (final item in menu) {
      (grouped[item.category] ??= []).add(item);
    }

    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final groupedMenu = _groupMenuByCategory(AppData.menuItems);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Novo Pedido - Mesa ${widget.tableId}',
          style: GoogleFonts.oswald(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.go('/waiter/table/${widget.tableId}'),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 1,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: groupedMenu.keys.length,
              itemBuilder: (context, index) {
                final category = groupedMenu.keys.elementAt(index);
                final items = groupedMenu[category]!;
                return _buildCategorySection(category, items, theme);
              },
            ),
          ),
        ],
      ),
      bottomSheet: _buildOrderSummary(theme),
    );
  }

  Widget _buildCategorySection(
    String category,
    List<MenuItemModel> items,
    ThemeData theme,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            category.toUpperCase(),
            style: GoogleFonts.oswald(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          ...items.map((menuItem) => _buildMenuItemCard(menuItem, theme)),
        ],
      ),
    );
  }

  Widget _buildMenuItemCard(
    MenuItemModel menuItem,
    ThemeData theme,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _addItem(menuItem),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      menuItem.name,
                      style: GoogleFonts.lato(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _currencyFormatter.format(menuItem.price),
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                label: const Text('Adicionar'),
                onPressed: () => _addItem(menuItem),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      theme.colorScheme.primary.withOpacity(0.1),
                  foregroundColor: theme.colorScheme.primary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderSummary(ThemeData theme) {
    if (_currentOrderItems.isEmpty) {
      return const SizedBox.shrink();
    }

    final double total = _currentOrderItems.fold<double>(
      0,
      (sum, item) => sum + item.total,
    );

    return Material(
      elevation: 16,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Resumo do Pedido',
              textAlign: TextAlign.center,
              style: GoogleFonts.oswald(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            ..._currentOrderItems
                .map((item) => _buildSummaryItem(item, theme)),
            const Divider(height: 24),
            TextField(
              controller: _observationController,
              decoration: InputDecoration(
                labelText: 'Alguma observação?',
                hintText: 'Ex: Sem cebola, ponto da carne...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.edit_note_rounded),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
              maxLines: 2,
              minLines: 1,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: _isSendingOrder
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(
                _isSendingOrder
                    ? 'Enviando...'
                    : 'Enviar Pedido (${_currencyFormatter.format(total)})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: (_isSendingOrder || _currentOrderItems.isEmpty)
                  ? null
                  : _sendOrder,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(OrderItem item, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              item.name,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(
                  Icons.remove_circle_outline,
                  color: Colors.red.shade400,
                  size: 22,
                ),
                onPressed: () => _removeItem(item),
              ),
              Text(
                item.quantity.toString(),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.add_circle_outline,
                  color: theme.colorScheme.primary,
                  size: 22,
                ),
                onPressed: () {
                  final menuItem = AppData.menuItems.firstWhere(
                    (menuItem) => menuItem.id == item.id,
                  );
                  _addItem(menuItem);
                },
              ),
            ],
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: Text(
              _currencyFormatter.format(item.total),
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}