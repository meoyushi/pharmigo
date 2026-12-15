// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_provider.dart';
import '../../shared/money.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  int _section = 0;
  String _statusFilter = 'All';
  String _phoneSearch = '';
  bool _loading = false;

  Future<void> _refresh() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (mounted) setState(() => _loading = false);
  }

  final _pharmacies = <({String name, String licence, bool verified})>[
    (name: 'Northside Pharmacy', licence: 'DL-2024-001', verified: false),
    (name: 'Central Care Medicals', licence: 'DL-2024-002', verified: false),
  ];
  final _orders = <({String id, String phone, String status, String rider})>[
    (
      id: 'ORD-1042',
      phone: '+91 98765 43210',
      status: 'paid',
      rider: 'Unassigned',
    ),
    (
      id: 'ORD-1041',
      phone: '+91 98765 43211',
      status: 'out_for_delivery',
      rider: 'Ravi',
    ),
    (
      id: 'ORD-1040',
      phone: '+91 98765 43212',
      status: 'delivered',
      rider: 'Anita',
    ),
  ];
  final _payments =
      <({String id, String order, int amountPaise, bool refunded})>[
        (id: 'PAY-301', order: 'ORD-1042', amountPaise: 68450, refunded: false),
        (id: 'PAY-300', order: 'ORD-1041', amountPaise: 71200, refunded: false),
      ];
  final _users = <({String phone, String role})>[
    (phone: '+91 98765 43210', role: 'patient'),
    (phone: '+91 98765 43213', role: 'pharmacist'),
    (phone: '+91 98765 43214', role: 'rider'),
  ];
  final List<String> _audit = [
    'Admin dashboard opened',
    'Order ORD-1042 payment received',
    'Pharmacy Central Care Medicals registered',
  ];

  static const _sections = [
    'Pharmacies',
    'Orders',
    'Payments',
    'Users',
    'Audit log',
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final page = _buildSection(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('PharmiGo Admin'),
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
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _section,
                  onDestinationSelected: (index) =>
                      setState(() => _section = index),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.local_pharmacy_outlined),
                      selectedIcon: Icon(Icons.local_pharmacy),
                      label: Text('Pharmacies'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.receipt_long_outlined),
                      selectedIcon: Icon(Icons.receipt_long),
                      label: Text('Orders'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.payments_outlined),
                      selectedIcon: Icon(Icons.payments),
                      label: Text('Payments'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.people_outline),
                      selectedIcon: Icon(Icons.people),
                      label: Text('Users'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.history_outlined),
                      selectedIcon: Icon(Icons.history),
                      label: Text('Audit log'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: page),
              ],
            )
          : page,
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _section,
              onDestinationSelected: (index) =>
                  setState(() => _section = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.local_pharmacy_outlined),
                  label: 'Pharmacies',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  label: 'Orders',
                ),
                NavigationDestination(
                  icon: Icon(Icons.payments_outlined),
                  label: 'Payments',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_outline),
                  label: 'Users',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history_outlined),
                  label: 'Audit',
                ),
              ],
            ),
    );
  }

  Widget _buildSection(BuildContext context) {
    return Center(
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
              Text(
                _sections[_section],
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text(
                'Demo workspace — changes are kept in memory and are not sent to a backend.',
              ),
              const SizedBox(height: 16),
              switch (_section) {
                0 => _pharmacyQueue(context),
                1 => _ordersTable(context),
                2 => _paymentsTable(context),
                3 => _usersTable(context),
                _ => _auditLog(context),
              },
            ],
          ),
        ),
      ),
    );
  }

  Widget _pharmacyQueue(BuildContext context) {
    final pending = _pharmacies.where((item) => !item.verified).toList();
    if (pending.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.verified_outlined, size: 48),
              const SizedBox(height: 12),
              const Text('No pharmacies awaiting review.'),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => setState(() => _section = 1),
                child: const Text('View orders'),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      children: [
        for (final pharmacy in pending)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pharmacy.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text('Drug licence: ${pharmacy.licence}'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilledButton(
                        onPressed: () => _reviewPharmacy(pharmacy, true),
                        child: const Text('Approve'),
                      ),
                      OutlinedButton(
                        onPressed: () => _reviewPharmacy(pharmacy, false),
                        child: const Text('Reject'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _reviewPharmacy(
    ({String name, String licence, bool verified}) pharmacy,
    bool approve,
  ) async {
    String? reason;
    if (!approve) {
      reason = await showDialog<String>(
        context: context,
        builder: (context) {
          final controller = TextEditingController();
          return AlertDialog(
            title: const Text('Reason for rejection'),
            content: TextField(
              controller: controller,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Reason'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, controller.text.trim()),
                child: const Text('Reject'),
              ),
            ],
          );
        },
      );
      if (reason == null || reason.isEmpty) return;
    }

    setState(() {
      final index = _pharmacies.indexOf(pharmacy);
      if (index >= 0) {
        _pharmacies[index] = (
          name: pharmacy.name,
          licence: pharmacy.licence,
          verified: approve,
        );
      }
      _audit.insert(
        0,
        '${approve ? 'Approved' : 'Rejected'} ${pharmacy.name}'
        '${reason == null ? '' : ': $reason'}',
      );
    });
  }

  Widget _ordersTable(BuildContext context) {
    final filtered = _orders.where((order) {
      final statusMatches =
          _statusFilter == 'All' || order.status == _statusFilter;
      final phoneMatches = order.phone.contains(_phoneSearch);
      return statusMatches && phoneMatches;
    }).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            SizedBox(
              width: 220,
              child: DropdownButtonFormField<String>(
                initialValue: _statusFilter,
                decoration: const InputDecoration(labelText: 'Status'),
                items: ['All', 'paid', 'out_for_delivery', 'delivered']
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(value.replaceAll('_', ' ')),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _statusFilter = value ?? 'All'),
              ),
            ),
            SizedBox(
              width: 260,
              child: TextField(
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Search patient phone',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) =>
                    setState(() => _phoneSearch = value.trim()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Order')),
                DataColumn(label: Text('Patient')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Rider')),
                DataColumn(label: Text('Action')),
              ],
              rows: [
                for (final order in filtered)
                  DataRow(
                    cells: [
                      DataCell(Text(order.id)),
                      DataCell(Text(order.phone)),
                      DataCell(Text(order.status.replaceAll('_', ' '))),
                      DataCell(Text(order.rider)),
                      DataCell(
                        TextButton(
                          onPressed: () => _assignRider(order),
                          child: const Text('Assign rider'),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        if (filtered.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(Icons.search_off, size: 48),
                  const SizedBox(height: 12),
                  const Text('No matching orders.'),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => setState(() {
                      _statusFilter = 'All';
                      _phoneSearch = '';
                    }),
                    child: const Text('Clear filters'),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _assignRider(
    ({String id, String phone, String status, String rider}) order,
  ) async {
    final rider = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Assign a rider'),
        children: [
          for (final name in ['Ravi', 'Anita', 'Unassigned'])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, name),
              child: Text(name),
            ),
        ],
      ),
    );
    if (rider == null) return;
    setState(() {
      final index = _orders.indexOf(order);
      _orders[index] = (
        id: order.id,
        phone: order.phone,
        status: order.status,
        rider: rider,
      );
      _audit.insert(0, 'Assigned $rider to ${order.id}');
    });
  }

  Widget _paymentsTable(BuildContext context) {
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Payment')),
            DataColumn(label: Text('Order')),
            DataColumn(label: Text('Amount')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Action')),
          ],
          rows: [
            for (final payment in _payments)
              DataRow(
                cells: [
                  DataCell(Text(payment.id)),
                  DataCell(Text(payment.order)),
                  DataCell(Text(formatPaise(payment.amountPaise))),
                  DataCell(Text(payment.refunded ? 'Refunded' : 'Captured')),
                  DataCell(
                    TextButton(
                      onPressed: payment.refunded
                          ? null
                          : () => _refundPayment(payment),
                      child: const Text('Refund'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _refundPayment(
    ({String id, String order, int amountPaise, bool refunded}) payment,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Refund payment?'),
        content: Text(
          'Refund ${formatPaise(payment.amountPaise)} for ${payment.order}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Refund'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    setState(() {
      final index = _payments.indexOf(payment);
      _payments[index] = (
        id: payment.id,
        order: payment.order,
        amountPaise: payment.amountPaise,
        refunded: true,
      );
      _audit.insert(0, 'Refunded ${payment.id}');
    });
  }

  Widget _usersTable(BuildContext context) {
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Phone')),
            DataColumn(label: Text('Role')),
            DataColumn(label: Text('Update role')),
          ],
          rows: [
            for (final user in _users)
              DataRow(
                cells: [
                  DataCell(Text(user.phone)),
                  DataCell(Text(user.role)),
                  DataCell(
                    DropdownButton<String>(
                      value: user.role,
                      items: ['patient', 'pharmacist', 'rider', 'admin']
                          .map(
                            (role) => DropdownMenuItem(
                              value: role,
                              child: Text(role),
                            ),
                          )
                          .toList(),
                      onChanged: (role) {
                        if (role == null) return;
                        setState(() {
                          final index = _users.indexOf(user);
                          _users[index] = (phone: user.phone, role: role);
                          _audit.insert(
                            0,
                            'Changed ${user.phone} role to $role',
                          );
                        });
                      },
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _auditLog(BuildContext context) {
    return Column(
      children: [
        for (final event in _audit)
          Card(
            child: ListTile(
              leading: const Icon(Icons.history),
              title: Text(event),
              subtitle: const Text('Demo event • stored in this session only'),
            ),
          ),
      ],
    );
  }
}
