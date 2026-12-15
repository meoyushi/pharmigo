// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config.dart';
import '../../shared/models/models.dart';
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
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.pending_actions, size: 64),
                  const SizedBox(height: 16),
                  Text(
                    'Complete pharmacy registration',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your shop must be approved before prescription requests become visible.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => context.push('/pharmacy/register'),
                    child: const Text('Continue registration'),
                  ),
                  if (Config.demoMode)
                    TextButton(
                      onPressed: () => setState(() => verified = true),
                      child: const Text('Demo: mark as approved'),
                    ),
                ],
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
          SwitchListTile(
            title: const Text('Accepting orders'),
            subtitle: Text(online ? 'Online' : 'Offline'),
            value: online,
            onChanged: (value) => setState(() => online = value),
          ),
          OutlinedButton(
            onPressed: () => context.push('/pharmacy/active'),
            child: const Text('Active orders'),
          ),
          const SizedBox(height: 16),
          Text('Open requests', style: Theme.of(context).textTheme.titleLarge),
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
                return const Card(
                  child: ListTile(
                    leading: Icon(Icons.inbox_outlined),
                    title: Text('No open requests'),
                    subtitle: Text(
                      'New patient prescription requests will appear here.',
                    ),
                  ),
                );
              }
              return Column(
                children: [
                  for (final order in openRequests)
                    Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.receipt_long),
                        ),
                        title: Text(order.hospital.name),
                        subtitle: Text(
                          '${order.deliverySpot} • ${order.quotes.length} quote(s)',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () =>
                            context.push('/pharmacy/requests/${order.id}'),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
