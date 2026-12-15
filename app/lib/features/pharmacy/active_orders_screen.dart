// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/models.dart';
import '../../shared/widgets/status_chip.dart';
import '../patient/order_provider.dart';

class ActiveOrdersScreen extends ConsumerWidget {
  const ActiveOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(orderProvider).where((order) {
      return order.status == OrderStatus.paid ||
          order.status == OrderStatus.packed ||
          order.status == OrderStatus.outForDelivery;
    }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Active orders')),
      body: orders.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No active demo orders. Complete a patient order and '
                  'demo payment to see it here.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final order in orders)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order ${order.id}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(order.deliverySpot),
                          const SizedBox(height: 8),
                          StatusChip.order(order.status, Theme.of(context).colorScheme),
                          const SizedBox(height: 12),
                          if (order.status == OrderStatus.paid)
                            FilledButton(
                              onPressed: () => ref
                                  .read(orderProvider.notifier)
                                  .updateStatus(order.id, OrderStatus.packed),
                              child: const Text('Mark packed'),
                            ),
                          if (order.status == OrderStatus.packed)
                            FilledButton(
                              onPressed: () => ref
                                  .read(orderProvider.notifier)
                                  .updateStatus(
                                    order.id,
                                    OrderStatus.outForDelivery,
                                  ),
                              child: const Text('Out for delivery'),
                            ),
                          if (order.status == OrderStatus.outForDelivery)
                            OutlinedButton(
                              onPressed: () => _confirmHandover(
                                context,
                                ref,
                                order.id,
                                order.deliveryOtp,
                              ),
                              child: const Text('Enter delivery OTP'),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Future<void> _confirmHandover(
    BuildContext context,
    WidgetRef ref,
    String orderId,
    String? expectedOtp,
  ) async {
    final controller = TextEditingController();
    final otp = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delivery OTP'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: const InputDecoration(labelText: 'Enter patient OTP'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Confirm handover'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (otp == null || !context.mounted) return;
    if (otp != expectedOtp) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('That OTP does not match. Try again.')),
      );
      return;
    }
    ref
        .read(orderProvider.notifier)
        .updateStatus(orderId, OrderStatus.delivered);
  }
}
