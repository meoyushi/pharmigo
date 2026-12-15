// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config.dart';
import '../../shared/models/models.dart';
import '../../shared/widgets/status_chip.dart';
import '../auth/auth_provider.dart';
import '../patient/order_provider.dart';

class PharmacyHome extends ConsumerStatefulWidget {
  const PharmacyHome({super.key});

  @override
  ConsumerState<PharmacyHome> createState() => _PharmacyHomeState();
}

class _PharmacyHomeState extends ConsumerState<PharmacyHome> {
  bool online = false;
  bool verified = false;
  bool _loading = false;

  Future<void> _refresh() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!verified) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Pharmacy registration'),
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
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.pending_actions,
                          size: 36,
                          color: Theme.of(
                            context,
                          ).colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Complete pharmacy registration',
                        style: Theme.of(context).textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your shop must be approved before prescription requests become visible.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: () => context.push('/pharmacy/register'),
                        child: const Text('Continue registration'),
                      ),
                      if (Config.demoMode) ...[
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => setState(() => verified = true),
                          child: const Text('Demo: mark as approved'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pharmacy inbox'),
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
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_loading) ...[
                  const LinearProgressIndicator(),
                  const SizedBox(height: 12),
                ],
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.info_outline),
                    title: Text('Demo inbox'),
                    subtitle: Text(
                      'Availability and requests are sample data and are not '
                      'sent to the backend.',
                    ),
                  ),
                ),
                Card(
                  child: SwitchListTile(
                    title: const Text('Accepting orders'),
                    subtitle: Text(online ? 'Online' : 'Offline'),
                    value: online,
                    onChanged: (value) => setState(() => online = value),
                  ),
                ),
                const SizedBox(height: 8),
                Builder(
                  builder: (context) {
                    final allOrders = ref.watch(orderProvider);
                    final openCount = allOrders
                        .where(
                          (o) =>
                              o.status == OrderStatus.awaitingQuotes ||
                              o.status == OrderStatus.quoted,
                        )
                        .length;
                    final activeCount = allOrders
                        .where(
                          (o) =>
                              o.status == OrderStatus.paid ||
                              o.status == OrderStatus.packed ||
                              o.status == OrderStatus.outForDelivery,
                        )
                        .length;
                    final scheme = Theme.of(context).colorScheme;
                    return Row(
                      children: [
                        Expanded(
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  Text(
                                    '$openCount',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          color: scheme.primary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text('Open requests'),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  Text(
                                    '$activeCount',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          color: scheme.primary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text('Active orders'),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => context.push('/pharmacy/active'),
                  child: const Text('Active orders'),
                ),
                const SizedBox(height: 16),
                Text(
                  'Open requests',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Builder(
                  builder: (context) {
                    final openRequests = ref
                        .watch(orderProvider)
                        .where(
                          (order) =>
                              order.status == OrderStatus.awaitingQuotes ||
                              order.status == OrderStatus.quoted,
                        )
                        .toList();
                    if (openRequests.isEmpty) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              const Icon(Icons.inbox_outlined, size: 48),
                              const SizedBox(height: 12),
                              const Text('No open prescription requests.'),
                              const SizedBox(height: 16),
                              OutlinedButton(
                                onPressed: () =>
                                    context.push('/pharmacy/active'),
                                child: const Text('View active orders'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: [
                        for (final order in openRequests)
                          Card(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => context.push(
                                '/pharmacy/requests/${order.id}',
                              ),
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
                                            '${order.deliverySpot} • ${order.quotes.length} quote(s)',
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
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
