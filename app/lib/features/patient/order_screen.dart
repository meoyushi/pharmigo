// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config.dart';
import '../../shared/models/models.dart';
import '../../shared/money.dart';
import '../../shared/widgets/delivery_map.dart';
import '../../shared/widgets/status_chip.dart';
import 'order_provider.dart';

class OrderScreen extends ConsumerStatefulWidget {
  final String orderId;

  const OrderScreen({super.key, required this.orderId});

  @override
  ConsumerState<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends ConsumerState<OrderScreen> {
  bool _cheapest = true;

  Future<void> _selectQuote(Quote quote) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose this pharmacy?'),
        content: Text(
          '${quote.pharmacyName} • ${formatPaise(quote.totalPaise)}'
          ' • ${quote.etaMinutes} min',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      ref.read(orderProvider.notifier).confirmQuote(widget.orderId, quote.id);
    }
  }

  void _payInDemo() {
    ref.read(orderProvider.notifier).markPaid(widget.orderId);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Demo payment recorded; no money was charged.'),
      ),
    );
  }

  Future<void> _cancelOrder() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel this order?'),
        content: const Text(
          'This will mark the demo order as cancelled.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep order'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel order'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      ref
          .read(orderProvider.notifier)
          .updateStatus(widget.orderId, OrderStatus.cancelled);
    }
  }

  void _advanceDemoStatus(OrderStatus current) {
    final next = switch (current) {
      OrderStatus.paid => OrderStatus.packed,
      OrderStatus.packed => OrderStatus.outForDelivery,
      OrderStatus.outForDelivery => OrderStatus.delivered,
      _ => null,
    };
    if (next == null) return;
    ref.read(orderProvider.notifier).updateStatus(widget.orderId, next);
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(orderProvider);
    Order? order;
    for (final item in orders) {
      if (item.id == widget.orderId) {
        order = item;
        break;
      }
    }
    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('This order could not be found.'),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => context.go('/patient'),
                  child: const Text('Back to home'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final currentOrder = order;
    final quotes = [...currentOrder.quotes]
      ..sort(
        (a, b) => _cheapest
            ? a.totalPaise.compareTo(b.totalPaise)
            : a.etaMinutes.compareTo(b.etaMinutes),
      );
    final paid =
        currentOrder.status.index >= OrderStatus.paid.index &&
        currentOrder.status != OrderStatus.cancelled &&
        currentOrder.status != OrderStatus.refunded;

    return Scaffold(
      appBar: AppBar(title: Text('Order ${currentOrder.id}')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Demo mode'),
              subtitle: Text(
                'Sample quotes and payments are shown; no real order '
                'or payment is submitted.',
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                    foregroundColor:
                        Theme.of(context).colorScheme.onPrimaryContainer,
                    child: const Icon(Icons.local_hospital_outlined),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentOrder.hospital.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currentOrder.deliverySpot,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 8),
                        StatusChip.order(
                          currentOrder.status,
                          Theme.of(context).colorScheme,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (currentOrder.status == OrderStatus.awaitingQuotes ||
              (currentOrder.status == OrderStatus.quoted && quotes.isEmpty)) ...[
            const SizedBox(height: 12),
            const Card(
              child: ListTile(
                leading: Icon(Icons.hourglass_top),
                title: Text('Waiting for quotes'),
                subtitle: Text(
                  'Nearby pharmacies are reviewing your prescription.',
                ),
              ),
            ),
          ],
          if (currentOrder.status == OrderStatus.quoted &&
              quotes.isNotEmpty) ...[
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Cheapest')),
                ButtonSegment(value: false, label: Text('Fastest')),
              ],
              selected: {_cheapest},
              onSelectionChanged: (values) =>
                  setState(() => _cheapest = values.first),
            ),
            const SizedBox(height: 12),
            ...quotes.map(
              (quote) => Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _selectQuote(quote),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          child: Icon(Icons.local_pharmacy_outlined),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                quote.pharmacyName,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${quote.etaMinutes} min ETA'
                                '${quote.partial ? ' • Partial availability' : ''}',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          formatPaise(quote.totalPaise),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (currentOrder.status == OrderStatus.confirmed) ...[
            Card(
              child: ListTile(
                title: Text(
                  currentOrder.selectedQuote?.pharmacyName ??
                      'Selected pharmacy',
                ),
                subtitle: Text(
                  'Quote total: ${formatPaise(currentOrder.selectedQuote?.totalPaise ?? 0)}',
                ),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _payInDemo,
              child: const Text('Pay in demo'),
            ),
          ],
          if (currentOrder.status == OrderStatus.outForDelivery) ...[
            const SizedBox(height: 12),
            DeliveryMap(key: ValueKey(currentOrder.id), order: currentOrder),
          ],
          if (paid) ...[
            const SizedBox(height: 12),
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      'Delivery OTP',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        currentOrder.deliveryOtp ?? '------',
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(
                              letterSpacing: 8,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(
                                context,
                              ).colorScheme.onPrimaryContainer,
                            ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Share this code only when receiving your medicines.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Order progress',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '${(currentOrder.status.index - OrderStatus.paid.index + 1).clamp(1, 4)} / 4',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value:
                                ((currentOrder.status.index -
                                            OrderStatus.paid.index +
                                            1) /
                                        4)
                                    .clamp(0.25, 1.0),
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  ),
                  for (final status in [
                    OrderStatus.paid,
                    OrderStatus.packed,
                    OrderStatus.outForDelivery,
                    OrderStatus.delivered,
                  ])
                    ListTile(
                      leading: Icon(
                        currentOrder.status.index >= status.index
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: currentOrder.status.index >= status.index
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.outline,
                      ),
                      title: Text(
                        status.label,
                        style: TextStyle(
                          fontWeight: currentOrder.status == status
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (Config.demoMode &&
                currentOrder.status != OrderStatus.delivered) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _advanceDemoStatus(currentOrder.status),
                icon: const Icon(Icons.fast_forward_outlined),
                label: const Text('Demo: advance delivery step'),
              ),
            ],
          ],
          if (currentOrder.status == OrderStatus.awaitingQuotes ||
              currentOrder.status == OrderStatus.quoted ||
              currentOrder.status == OrderStatus.confirmed) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: _cancelOrder,
              child: const Text('Cancel order'),
            ),
          ],
          if (currentOrder.status == OrderStatus.cancelled ||
              currentOrder.status == OrderStatus.refunded) ...[
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(currentOrder.status.label),
                subtitle: const Text('This order is no longer active.'),
              ),
            ),
          ],
        ],
          ),
        ),
      ),
    );
  }
}