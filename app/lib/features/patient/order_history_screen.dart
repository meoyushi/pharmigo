// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'order_provider.dart';
import '../../shared/widgets/status_chip.dart';

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(orderProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Order history')),
      body: orders.isEmpty
          ? const Center(child: Text('No orders yet.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final order in orders)
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.receipt_long),
                      ),
                      title: Text(order.hospital.name),
                      subtitle: Text(
                        '${order.deliverySpot}\n${order.status.label}',
                      ),
                      isThreeLine: true,
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/patient/orders/${order.id}'),
                    ),
                  ),
              ],
            ),
    );
  }
}
