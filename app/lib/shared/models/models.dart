enum UserRole { patient, pharmacist, rider, admin }

enum OrderStatus {
  awaitingQuotes,
  quoted,
  confirmed,
  paid,
  packed,
  outForDelivery,
  delivered,
  cancelled,
  refunded,
}

class AppUser {
  final String id;
  final String phone;
  final UserRole role;
  final String name;

  const AppUser({
    required this.id,
    required this.phone,
    required this.role,
    this.name = '',
  });
}

class Hospital {
  final String id;
  final String name;
  final String address;

  const Hospital(this.id, this.name, this.address);
}

class MedicineLine {
  String name;
  int quantity;
  int pricePaise;
  bool inStock;

  MedicineLine({
    this.name = '',
    this.quantity = 1,
    this.pricePaise = 0,
    this.inStock = true,
  });

  int get totalPaise => quantity * pricePaise;
}

class Quote {
  final String id;
  final String pharmacyName;
  final int totalPaise;
  final int etaMinutes;
  final bool partial;

  const Quote({
    required this.id,
    required this.pharmacyName,
    required this.totalPaise,
    required this.etaMinutes,
    this.partial = false,
  });
}

class Order {
  final String id;
  final Hospital hospital;
  final String deliverySpot;
  final OrderStatus status;
  final List<Quote> quotes;
  final Quote? selectedQuote;
  final String? deliveryOtp;
  final DateTime? dispatchedAt;

  const Order({
    required this.id,
    required this.hospital,
    required this.deliverySpot,
    required this.status,
    this.quotes = const [],
    this.selectedQuote,
    this.deliveryOtp,
    this.dispatchedAt,
  });

  Order copyWith({
    OrderStatus? status,
    List<Quote>? quotes,
    Quote? selectedQuote,
    String? deliveryOtp,
    DateTime? dispatchedAt,
  }) {
    return Order(
      id: id,
      hospital: hospital,
      deliverySpot: deliverySpot,
      status: status ?? this.status,
      quotes: quotes ?? this.quotes,
      selectedQuote: selectedQuote ?? this.selectedQuote,
      deliveryOtp: deliveryOtp ?? this.deliveryOtp,
      dispatchedAt: dispatchedAt ?? this.dispatchedAt,
    );
  }
}