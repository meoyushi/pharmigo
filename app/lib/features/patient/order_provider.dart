import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/models.dart';

final demoQuotes = [
  const Quote(
    id: 'q1',
    pharmacyName: 'CareWell Pharmacy',
    totalPaise: 68450,
    etaMinutes: 35,
  ),
  const Quote(
    id: 'q2',
    pharmacyName: 'LifeCare Medical',
    totalPaise: 71200,
    etaMinutes: 20,
    partial: true,
  ),
];

final orderProvider = NotifierProvider<DemoOrderController, List<Order>>(
  DemoOrderController.new,
);

class DemoOrderController extends Notifier<List<Order>> {
  @override
  List<Order> build() => [
    Order(
      id: 'demo-order',
      hospital: const Hospital('h1', 'City General Hospital', 'Central Road'),
      deliverySpot: 'Ward 3, Bed 12',
      status: OrderStatus.quoted,
      quotes: demoQuotes,
    ),
  ];

  Order? find(String id) {
    for (final order in state) {
      if (order.id == id) return order;
    }
    return null;
  }

  Order createOrder({
    required Hospital hospital,
    required String deliverySpot,
  }) {
    final order = Order(
      id: 'demo-${DateTime.now().microsecondsSinceEpoch}',
      hospital: hospital,
      deliverySpot: deliverySpot,
      status: OrderStatus.quoted,
      quotes: demoQuotes,
    );
    state = [order, ...state];
    return order;
  }

  void confirmQuote(String orderId, String quoteId) {
    final order = find(orderId);
    if (order == null) throw StateError('Order $orderId was not found.');
    final quote = order.quotes.where((item) => item.id == quoteId).firstOrNull;
    if (quote == null) throw StateError('Quote $quoteId was not found.');
    _update(
      order.copyWith(selectedQuote: quote, status: OrderStatus.confirmed),
    );
  }

  void markPaid(String orderId) {
    final order = find(orderId);
    if (order == null) throw StateError('Order $orderId was not found.');
    if (order.selectedQuote == null) {
      throw StateError('Select a quote before marking the order paid.');
    }
    _update(order.copyWith(status: OrderStatus.paid, deliveryOtp: '482913'));
  }

  void updateStatus(String orderId, OrderStatus status) {
    final order = find(orderId);
    if (order == null) throw StateError('Order $orderId was not found.');
    _update(
      order.copyWith(
        status: status,
        dispatchedAt: status == OrderStatus.outForDelivery
            ? DateTime.now()
            : null,
      ),
    );
  }

  void addQuote(String orderId, Quote quote) {
    final order = find(orderId);
    if (order == null) throw StateError('Order $orderId was not found.');
    _update(
      order.copyWith(
        quotes: [quote, ...order.quotes],
        status: order.status == OrderStatus.awaitingQuotes
            ? OrderStatus.quoted
            : order.status,
      ),
    );
  }

  void _update(Order updated) {
    state = [
      for (final order in state)
        if (order.id == updated.id) updated else order,
    ];
  }
}