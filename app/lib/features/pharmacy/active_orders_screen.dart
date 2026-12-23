// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/models/models.dart';
import '../../shared/widgets/delivery_map.dart';
import '../../shared/widgets/status_chip.dart';
import '../patient/order_provider.dart';

class ActiveOrdersScreen extends ConsumerStatefulWidget {
  const ActiveOrdersScreen({super.key});

  @override
  ConsumerState<ActiveOrdersScreen> createState() => _ActiveOrdersScreenState();
}

class _ActiveOrdersScreenState extends ConsumerState<ActiveOrdersScreen> {
  bool _loading = false;

  Future<void> _refresh() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(orderProvider).where((order) {
      return order.status == OrderStatus.paid ||
          order.status == OrderStatus.packed ||
          order.status == OrderStatus.outForDelivery;
    }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Active orders')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: orders.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_shipping_outlined, size: 48),
                      const SizedBox(height: 12),
                      const Text(
                        'No active demo orders yet.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => context.pop(),
                        child: const Text('Back to inbox'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (_loading) ...[
                        const LinearProgressIndicator(),
                        const SizedBox(height: 12),
                      ],
                      for (final order in orders)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  order.hospital.name,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Order ${order.id} • ${order.deliverySpot}',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                StatusChip.order(
                                  order.status,
                                  Theme.of(context).colorScheme,
                                ),
                                const SizedBox(height: 12),
                                if (order.status == OrderStatus.paid)
                                  FilledButton(
                                    onPressed: () => ref
                                        .read(orderProvider.notifier)
                                        .updateStatus(
                                          order.id,
                                          OrderStatus.packed,
                                        ),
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
                                if (order.status ==
                                    OrderStatus.outForDelivery) ...[
                                  DeliveryMap(
                                    key: ValueKey(order.id),
                                    order: order,
                                  ),
                                  const SizedBox(height: 12),
                                ],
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
                ),
        ),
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