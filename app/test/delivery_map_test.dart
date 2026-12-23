// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/patient/order_provider.dart';
import 'package:app/shared/models/models.dart';
import 'package:app/shared/widgets/delivery_map.dart';

void main() {
  test('records the dispatch time when an order goes out for delivery', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(orderProvider.notifier);
    final beforeDispatch = DateTime.now();

    controller.updateStatus('demo-order', OrderStatus.outForDelivery);

    final order = controller.find('demo-order')!;
    expect(order.status, OrderStatus.outForDelivery);
    expect(order.dispatchedAt, isNotNull);
    expect(order.dispatchedAt!.isBefore(beforeDispatch), isFalse);
    expect(order.dispatchedAt!.isAfter(DateTime.now()), isFalse);
  });

  testWidgets('shows the map, delivery markers, and simulated progress', (
    tester,
  ) async {
    final order = Order(
      id: 'tracking-order',
      hospital: const Hospital('h1', 'City General Hospital', 'Central Road'),
      deliverySpot: 'Ward 3, Bed 12',
      status: OrderStatus.outForDelivery,
      dispatchedAt: DateTime.now().subtract(
        const Duration(milliseconds: 18600),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: DeliveryMap(order: order)),
      ),
    );
    await tester.pump();

    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.byIcon(Icons.local_pharmacy), findsOneWidget);
    expect(find.byIcon(Icons.local_hospital), findsOneWidget);
    expect(find.byIcon(Icons.delivery_dining), findsOneWidget);
    expect(find.byTooltip('Delivery partner'), findsOneWidget);
    final progressText = tester.widget<Text>(
      find.textContaining('On the way:'),
    );
    expect(
      progressText.data,
      matches(RegExp(r'^On the way: ([1-9]\d?)% \(simulated\)$')),
    );
  });

  testWidgets('shows arrival after the simulated trip duration', (
    tester,
  ) async {
    final order = Order(
      id: 'tracking-order',
      hospital: const Hospital('h1', 'City General Hospital', 'Central Road'),
      deliverySpot: 'Ward 3, Bed 12',
      status: OrderStatus.outForDelivery,
      dispatchedAt: DateTime.now().subtract(const Duration(seconds: 61)),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: DeliveryMap(order: order)),
      ),
    );
    await tester.pump();

    expect(
      find.text('Arrived at City General Hospital (simulated)'),
      findsOneWidget,
    );
  });

  testWidgets('explains when a hospital has no configured map location', (
    tester,
  ) async {
    final order = Order(
      id: 'tracking-order',
      hospital: const Hospital('unknown', 'Unknown Hospital', 'Unknown Road'),
      deliverySpot: 'Ward 3, Bed 12',
      status: OrderStatus.outForDelivery,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: DeliveryMap(order: order)),
      ),
    );
    await tester.pump();

    expect(find.text('No map location for this hospital.'), findsOneWidget);
    expect(find.byType(FlutterMap), findsNothing);
  });
}
