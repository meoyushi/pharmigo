// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/models.dart';

/// The one place that maps order statuses to API values, labels and colours.
extension OrderStatusText on OrderStatus {
  /// Value used by the backend, e.g. OrderStatus.outForDelivery → 'out_for_delivery'.
  String get apiValue => switch (this) {
    OrderStatus.awaitingQuotes => 'awaiting_quotes',
    OrderStatus.outForDelivery => 'out_for_delivery',
    _ => name,
  };

  static OrderStatus fromApi(String value) =>
      OrderStatus.values.firstWhere((s) => s.apiValue == value);

  String get label => switch (this) {
    OrderStatus.awaitingQuotes => 'Waiting for quotes',
    OrderStatus.quoted => 'Quotes received',
    OrderStatus.confirmed => 'Quote selected',
    OrderStatus.paid => 'Payment confirmed',
    OrderStatus.packed => 'Packed',
    OrderStatus.outForDelivery => 'Out for delivery',
    OrderStatus.delivered => 'Delivered',
    OrderStatus.cancelled => 'Cancelled',
    OrderStatus.refunded => 'Refunded',
  };

  Color color(ColorScheme scheme) => switch (this) {
    OrderStatus.delivered => scheme.primaryContainer,
    OrderStatus.cancelled || OrderStatus.refunded => scheme.errorContainer,
    _ => scheme.secondaryContainer,
  };

  Color foregroundColor(ColorScheme scheme) => switch (this) {
    OrderStatus.delivered => scheme.onPrimaryContainer,
    OrderStatus.cancelled || OrderStatus.refunded => scheme.onErrorContainer,
    _ => scheme.onSecondaryContainer,
  };
}

class StatusChip extends StatelessWidget {
  final String label;
  final Color? color;
  final Color? foregroundColor;

  const StatusChip(
    this.label, {
    super.key,
    this.color,
    this.foregroundColor,
  });

  /// Chip for an order status, using the shared label and colour.
  factory StatusChip.order(OrderStatus status, ColorScheme scheme) =>
      StatusChip(
        status.label,
        color: status.color(scheme),
        foregroundColor: status.foregroundColor(scheme),
      );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Chip(
      label: Text(label),
      side: BorderSide.none,
      backgroundColor: color ?? scheme.secondaryContainer,
      labelStyle: TextStyle(
        color: foregroundColor ?? scheme.onSecondaryContainer,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
