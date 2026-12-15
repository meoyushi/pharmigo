// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/models/models.dart';
import '../../shared/money.dart';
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
      body: ListView(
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
          Align(
            alignment: Alignment.centerLeft,
            child: StatusChip.order(
              currentOrder.status,
              Theme.of(context).colorScheme,
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.local_hospital_outlined),
            title: Text(currentOrder.hospital.name),
            subtitle: Text(currentOrder.deliverySpot),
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
                child: ListTile(
                  title: Text(quote.pharmacyName),
                  subtitle: Text(
                    '${quote.etaMinutes} min ETA'
                    '${quote.partial ? ' • Partial availability' : ''}',
                  ),
                  trailing: Text(
                    formatPaise(quote.totalPaise),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  onTap: () => _selectQuote(quote),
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
          if (paid) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text('Delivery OTP'),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        currentOrder.deliveryOtp ?? '------',
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          letterSpacing: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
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
                      ? Colors.green
                      : null,
                ),
                title: Text(status.label),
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
    );
  }
}
