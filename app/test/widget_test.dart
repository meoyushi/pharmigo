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
    expect(find.text('Demo mode • Sample data only'), findsOneWidget);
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

  testWidgets('full demo flow works on phone and desktop sizes without overflow',
      (tester) async {
    Future<void> checkViewport(Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(key: UniqueKey(), child: const MyApp()),
      );
      await tester.pumpAndSettle();

      // Patient login -> create order -> confirm quote -> pay -> track
      await tester.enterText(find.byType(TextField), '9876543211');
      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '123456');
      await tester.tap(find.text('Verify and continue'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start new order'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Ward 4, Bed 2');
      final sampleButton = find.text('Use sample prescription (demo)');
      await tester.ensureVisible(sampleButton);
      await tester.pumpAndSettle();
      await tester.tap(sampleButton);
      await tester.pumpAndSettle();
      final submitButton = find.text('Submit prescription');
      await tester.scrollUntilVisible(
        submitButton,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(find.text('CareWell Pharmacy'), findsOneWidget);
      await tester.tap(find.text('CareWell Pharmacy'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pay in demo'));
      await tester.pumpAndSettle();
      expect(find.text('Delivery OTP'), findsOneWidget);
      expect(find.text('482913'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Sign out and verify pharmacy flow on the same viewport
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Sign out'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '9876543212');
      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '123456');
      await tester.tap(find.text('Verify and continue'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Demo: mark as approved'));
      await tester.pumpAndSettle();
      expect(find.text('Pharmacy inbox'), findsOneWidget);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Active orders'));
      await tester.pumpAndSettle();
      expect(find.text('Mark packed'), findsOneWidget);
    }

    await checkViewport(const Size(360, 640));
    await checkViewport(const Size(1280, 800));
  });
}
