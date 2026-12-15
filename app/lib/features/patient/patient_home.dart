// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_provider.dart';
import 'order_provider.dart';
import '../../shared/widgets/status_chip.dart';

class PatientHome extends ConsumerWidget {
  const PatientHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(orderProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient home'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              await ref.read(authProvider.notifier).signOut();
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Need medicines?',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Upload a prescription and receive nearby quotes.',
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => context.push('/patient/create'),
                    icon: const Icon(Icons.add),
                    label: const Text('Start new order'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Recent orders',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              TextButton(
                onPressed: () => context.push('/patient/history'),
                child: const Text('View all'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (orders.isEmpty)
            const Card(
              child: ListTile(
                title: Text('No orders yet'),
                subtitle: Text('Your orders will appear here.'),
              ),
            )
          else
            ...orders
                .take(3)
                .map(
                  (order) => Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.receipt_long),
                      ),
                      title: Text(order.hospital.name),
                      subtitle: Text(
                        '${order.deliverySpot} • ${order.status.label}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/patient/orders/${order.id}'),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
