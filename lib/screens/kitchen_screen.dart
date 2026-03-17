import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:myapp/models/order_model.dart';
import 'package:myapp/providers/order_provider.dart';
import 'package:provider/provider.dart';

class KitchenScreen extends StatelessWidget {
  const KitchenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);
    final theme = Theme.of(context);

    final newOrders = orderProvider.orders
        .where((o) => o.status == OrderStatus.sentToKitchen)
        .toList();

    final preparingOrders = orderProvider.orders
        .where((o) => o.status == OrderStatus.preparing)
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Cozinha - Comandas',
            style: GoogleFonts.oswald(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sair',
            onPressed: () => context.go('/'),
          ),
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
          bottom: TabBar(
            indicatorColor: theme.colorScheme.onPrimary,
            labelColor: theme.colorScheme.onPrimary,
            unselectedLabelColor:
                theme.colorScheme.onPrimary.withValues(alpha: 0.7),
            tabs: const [
              Tab(text: 'NOVOS'),
              Tab(text: 'EM PREPARO'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildOrderList(
              newOrders,
              orderProvider,
              theme,
              'Nenhuma nova comanda',
              'Aguardando confirmação do balcão.',
            ),
            _buildOrderList(
              preparingOrders,
              orderProvider,
              theme,
              'Nenhum pedido em preparo',
              'Inicie o preparo de um novo pedido.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderList(
    List<Order> orders,
    OrderProvider provider,
    ThemeData theme,
    String emptyTitle,
    String emptySubtitle,
  ) {
    if (orders.isEmpty) {
      return _buildEmptyState(theme, emptyTitle, emptySubtitle);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return _buildOrderCard(context, order, provider, theme);
      },
    );
  }

  Widget _buildEmptyState(
    ThemeData theme,
    String title,
    String subtitle,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 100,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.oswald(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(
    BuildContext context,
    Order order,
    OrderProvider provider,
    ThemeData theme,
  ) {
    final isPreparing = order.status == OrderStatus.preparing;
    final cardColor = isPreparing
        ? Colors.orange.shade50
        : theme.colorScheme.primary.withValues(alpha: 0.05);
    final accentColor =
        isPreparing ? Colors.orange.shade800 : theme.colorScheme.primary;
    final observation = order.observation?.trim();

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: cardColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Mesa ${order.tableId}',
                  style: GoogleFonts.oswald(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
                Text(
                  'às ${DateFormat('HH:mm').format(order.createdAt)}',
                  style: TextStyle(
                    fontSize: 14,
                    color: accentColor.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...order.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      '${item.quantity}x ${item.name}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                if (observation != null && observation.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 16,
                          color: Colors.black54,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            observation,
                            style: const TextStyle(
                              fontStyle: FontStyle.italic,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12.0),
            width: double.infinity,
            child: _buildActionButton(provider, order, theme),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    OrderProvider provider,
    Order order,
    ThemeData theme,
  ) {
    if (order.status == OrderStatus.sentToKitchen) {
      return ElevatedButton.icon(
        icon: const Icon(Icons.play_circle_fill_rounded),
        label: const Text('Iniciar Preparo'),
        onPressed: () =>
            provider.updateOrderStatus(order.id, OrderStatus.preparing),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange.shade700,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } else {
      return ElevatedButton.icon(
        icon: const Icon(Icons.check_circle_rounded),
        label: const Text('Marcar como Pronto'),
        onPressed: () =>
            provider.updateOrderStatus(order.id, OrderStatus.ready),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green.shade600,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }
}