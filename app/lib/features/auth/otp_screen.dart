import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'auth_provider.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final controller = TextEditingController();
  int seconds = 30;
  Timer? timer;
  String? error;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (seconds == 0) {
        timer?.cancel();
      } else {
        setState(() => seconds--);
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/login'),
        ),
        title: const Text('Verify OTP'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Enter the code sent to +91 ${auth.phone}',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    labelText: '6-digit OTP',
                    errorText: error,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: auth.busy
                      ? null
                      : () async {
                          final otp = controller.text.trim();
                          if (!RegExp(r'^[0-9]{6}$').hasMatch(otp)) {
                            setState(() => error = 'Enter all 6 digits');
                            return;
                          }
                          final verified = await ref
                              .read(authProvider.notifier)
                              .verifyOtp(otp);
                          if (!verified) {
                            setState(
                              () => error =
                                  ref.read(authProvider).error ??
                                  'Incorrect OTP',
                            );
                          }
                        },
                  child: const Text('Verify and continue'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: seconds == 0
                      ? () {
                          setState(() => seconds = 30);
                          timer = Timer.periodic(const Duration(seconds: 1), (
                            _,
                          ) {
                            if (seconds == 0) {
                              timer?.cancel();
                            } else {
                              setState(() => seconds--);
                            }
                          });
                          ref.read(authProvider.notifier).sendOtp(auth.phone);
                        }
                      : null,
                  child: Text(
                    seconds == 0 ? 'Resend OTP' : 'Resend in $seconds seconds',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
