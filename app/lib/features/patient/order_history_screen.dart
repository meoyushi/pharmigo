// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/models/models.dart';
import '../../shared/widgets/status_chip.dart';
import 'order_provider.dart';

class OrderHistoryScreen extends ConsumerStatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  ConsumerState<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends ConsumerState<OrderHistoryScreen> {
  bool _loading = false;
  String _filter = 'All';

  Future<void> _refresh() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(orderProvider);
    final filtered = orders.where((order) {
      if (_filter == 'Active') {
        return order.status != OrderStatus.delivered &&
            order.status != OrderStatus.cancelled &&
            order.status != OrderStatus.refunded;
      }
      if (_filter == 'Delivered') {
        return order.status == OrderStatus.delivered;
      }
      return true;
    }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Order history')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: orders.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.history, size: 48),
                      const SizedBox(height: 12),
                      const Text('No orders yet.'),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => context.push('/patient/create'),
                        child: const Text('Start new order'),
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
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final label in ['All', 'Active', 'Delivered'])
                            ChoiceChip(
                              label: Text(label),
                              selected: _filter == label,
                              onSelected: (_) =>
                                  setState(() => _filter = label),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (filtered.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                const Icon(Icons.filter_list_off, size: 48),
                                const SizedBox(height: 12),
                                Text('No $_filter orders found.'),
                                const SizedBox(height: 16),
                                OutlinedButton(
                                  onPressed: () =>
                                      setState(() => _filter = 'All'),
                                  child: const Text('Show all orders'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      for (final order in filtered)
                        Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () =>
                                context.push('/patient/orders/${order.id}'),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  const CircleAvatar(
                                    child: Icon(Icons.receipt_long),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          order.hospital.name,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          order.deliverySpot,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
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
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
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
}
