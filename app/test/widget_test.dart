// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/main.dart';
import 'package:app/features/patient/order_provider.dart';
import 'package:app/shared/models/models.dart';

void main() {
  testWidgets('shows the PharmiGo phone login', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    expect(find.text('PharmiGo'), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
  });

  testWidgets('patient can complete the demo OTP login', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.enterText(find.byType(TextField), '9876543211');
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();

    expect(find.text('Verify OTP'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Verify and continue'));
    await tester.pumpAndSettle();

    expect(find.text('Patient home'), findsOneWidget);
  });

  testWidgets('admin demo account opens the admin portal', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.enterText(find.byType(TextField), '9876543210');
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Verify and continue'));
    await tester.pumpAndSettle();

    expect(find.text('PharmiGo Admin'), findsOneWidget);
    expect(find.text('Pharmacies'), findsWidgets);
  });

  test('demo order progresses through payment and delivery', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final orders = container.read(orderProvider.notifier);
    orders.confirmQuote('demo-order', 'q1');
    expect(orders.find('demo-order')?.status, OrderStatus.confirmed);

    orders.markPaid('demo-order');
    expect(orders.find('demo-order')?.status, OrderStatus.paid);
    expect(orders.find('demo-order')?.deliveryOtp, '482913');

    orders.updateStatus('demo-order', OrderStatus.delivered);
    expect(orders.find('demo-order')?.status, OrderStatus.delivered);
  });
}
