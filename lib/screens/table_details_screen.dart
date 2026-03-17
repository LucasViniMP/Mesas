import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:myapp/models/order_model.dart';
import 'package:myapp/providers/table_provider.dart';
import 'package:provider/provider.dart';

class TableDetailsScreen extends StatelessWidget {
  final String tableId;

  const TableDetailsScreen({super.key, required this.tableId});

  @override
  Widget build(BuildContext context) {
    final tableProvider = Provider.of<TableProvider>(context);
    // Encontra a mesa correta. Se não encontrar, cria uma "mesa vazia" para evitar crash.
    final table = tableProvider.tables.firstWhere(
      (t) => t.id == tableId, 
      orElse: () => throw Exception('Mesa não encontrada')
    );

    // Ordena os pedidos do mais recente para o mais antigo
    final sortedOrders = table.orders.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      appBar: AppBar(
        title: Text('Detalhes da Mesa ${table.number}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/waiter'),
        ),
      ),
      body: table.orders.isEmpty
          ? _buildEmptyState(context)
          : _buildOrderList(sortedOrders),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/waiter/table/$tableId/new_order'),
        label: const Text('Novo Pedido'),
        icon: const Icon(Icons.add),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 20),
          Text(
            'Nenhum pedido nesta mesa ainda',
            style: GoogleFonts.lato(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Clique em "Novo Pedido" para começar',
            style: GoogleFonts.lato(fontSize: 16, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderList(List<Order> orders) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 80), // Padding extra no final para o FAB não cobrir
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return _buildOrderCard(context, order);
      },
    );
  }

  Widget _buildOrderCard(BuildContext context, Order order) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: _getStatusColor(order.status).withOpacity(0.5), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOrderStatusChip(order.status, order.createdAt),
            const Divider(height: 24),
            ...order.items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${item.quantity}x ${item.name}',
                        style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                    ),
                    Text(
                      'R\$ ${(item.price * item.quantity).toStringAsFixed(2)}',
                       style: GoogleFonts.lato(fontSize: 16, color: Colors.grey[700]),
                    ),
                  ],
                ),
              );
            }).toList(),
            if (order.observation != null && order.observation!.isNotEmpty)
              _buildObservationSection(order.observation!),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderStatusChip(OrderStatus status, DateTime createdAt) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _getStatusColor(status).withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(_getStatusIcon(status), color: _getStatusColor(status), size: 18),
              const SizedBox(width: 8),
              Text(
                _getStatusText(status),
                style: GoogleFonts.lato(
                  fontWeight: FontWeight.bold,
                  color: _getStatusColor(status),
                ),
              ),
            ],
          ),
        ),
        Text(
          DateFormat('HH:mm').format(createdAt),
          style: GoogleFonts.lato(color: Colors.grey[600], fontSize: 14),
        )
      ],
    );
  }

  Widget _buildObservationSection(String observation) {
    return Padding(
      padding: const EdgeInsets.only(top: 12.0),
      child: Container(
        padding: const EdgeInsets.all(12),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.amber.shade200)
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text('Observações:', style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: Colors.amber.shade900)),
             const SizedBox(height: 4),
             Text(observation, style: GoogleFonts.lato(color: Colors.black87, fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }


  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.sentToClerk:
        return Colors.blue.shade700;
      case OrderStatus.confirmed:
        return Colors.deepPurple.shade600;
      case OrderStatus.sentToKitchen:
        return Colors.orange.shade800;
      case OrderStatus.preparing:
        return Colors.amber.shade800;
      case OrderStatus.ready:
        return Colors.green.shade700;
      case OrderStatus.delivered:
        return Colors.grey.shade600;
      case OrderStatus.canceled:
        return Colors.red.shade700;
      default:
        return Colors.black;
    }
  }

  IconData _getStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.sentToClerk:
        return Icons.person_pin;
      case OrderStatus.confirmed:
        return Icons.check_circle_outline;
      case OrderStatus.sentToKitchen:
        return Icons.soup_kitchen_outlined;
      case OrderStatus.preparing:
        return Icons.outdoor_grill_outlined;
      case OrderStatus.ready:
        return Icons.check_circle;
      case OrderStatus.delivered:
        return Icons.room_service_outlined;
      case OrderStatus.canceled:
        return Icons.cancel_outlined;
      default:
        return Icons.help_outline;
    }
  }

  String _getStatusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.sentToClerk:
        return 'Aguardando Confirmação';
      case OrderStatus.confirmed:
        return 'Confirmado';
      case OrderStatus.sentToKitchen:
        return 'Enviado à Cozinha';
      case OrderStatus.preparing:
        return 'Em Preparo';
      case OrderStatus.ready:
        return 'Pronto para Entrega';
      case OrderStatus.delivered:
        return 'Entregue';
      case OrderStatus.canceled:
        return 'Cancelado';
      default:
        return 'Desconhecido';
    }
  }
}
