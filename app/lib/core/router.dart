import 'package:flutter_riverpod/flutter_riverpod.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/auth_provider.dart';
import '../features/auth/phone_login_screen.dart';
import '../features/auth/otp_screen.dart';
import '../features/patient/patient_home.dart';
import '../features/patient/create_order_screen.dart';
import '../features/patient/order_screen.dart';
import '../features/pharmacy/pharmacy_home.dart';
import '../features/pharmacy/pharmacy_registration_screen.dart';
import '../features/pharmacy/request_detail_screen.dart';
import '../features/pharmacy/active_orders_screen.dart';
import '../features/admin/admin_screen.dart';
import '../features/patient/order_history_screen.dart';
import '../features/rider/rider_phase_two_screen.dart';
import '../shared/models/models.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefreshNotifier();
  ref.listen(authProvider, (_, _) => refresh.refresh());
  ref.onDispose(refresh.dispose);
  final router = GoRouter(
    initialLocation: '/login',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final location = state.matchedLocation;
      // Wait while an existing login is restored after a refresh.
      if (auth.restoring) return location == '/loading' ? null : '/loading';
      final user = auth.user;
      final loggingIn =
          location == '/login' || location == '/otp' || location == '/loading';
      if (user == null) {
        // The OTP screen needs a phone number from the previous step.
        if (location == '/otp' && auth.phone.isEmpty) return '/login';
        return loggingIn && location != '/loading' ? null : '/login';
      }
      if (loggingIn) {
        return switch (user.role) {
          UserRole.pharmacist => '/pharmacy',
          UserRole.admin => '/admin',
          UserRole.patient => '/patient',
          UserRole.rider => '/rider',
        };
      }
      final prefix = switch (user.role) {
        UserRole.pharmacist => '/pharmacy',
        UserRole.admin => '/admin',
        UserRole.patient => '/patient',
        UserRole.rider => '/rider',
      };
      if (!state.matchedLocation.startsWith(prefix)) return prefix;
      return null;
    },
    routes: [
      GoRoute(
        path: '/loading',
        builder: (_, _) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(path: '/login', builder: (_, _) => const PhoneLoginScreen()),
      GoRoute(path: '/otp', builder: (_, _) => const OtpScreen()),
      GoRoute(path: '/patient', builder: (_, _) => const PatientHome()),
      GoRoute(
        path: '/patient/history',
        builder: (_, _) => const OrderHistoryScreen(),
      ),
      GoRoute(
        path: '/patient/create',
        builder: (_, _) => const CreateOrderScreen(),
      ),
      GoRoute(
        path: '/patient/orders/:id',
        builder: (_, state) =>
            OrderScreen(orderId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(path: '/pharmacy', builder: (_, _) => const PharmacyHome()),
      GoRoute(
        path: '/pharmacy/register',
        builder: (_, _) => const PharmacyRegistrationScreen(),
      ),
      GoRoute(
        path: '/pharmacy/requests/:id',
        builder: (_, state) =>
            RequestDetailScreen(requestId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/pharmacy/active',
        builder: (_, _) => const ActiveOrdersScreen(),
      ),
      GoRoute(path: '/admin', builder: (_, _) => const AdminScreen()),
      GoRoute(path: '/rider', builder: (_, _) => const RiderPhaseTwoScreen()),
    ],
  );
  return router;
});

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}
