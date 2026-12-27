import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/config.dart';
import 'order_provider.dart';
import '../../shared/models/models.dart';

final demoHospitalsProvider = Provider<List<Hospital>>(
  (_) => const [
    Hospital('h1', 'City General Hospital', 'Central Road'),
    Hospital('h2', 'St. Mary Medical Centre', 'Hospital Lane'),
    Hospital('custom', 'Other / Home address', ''),
  ],
);

class CreateOrderScreen extends ConsumerStatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  ConsumerState<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends ConsumerState<CreateOrderScreen> {
  Hospital? hospital;
  final customAddressController = TextEditingController();
  final spotController = TextEditingController();
  Uint8List? prescriptionBytes;
  String? prescriptionName;
  bool usingSamplePrescription = false;
  double uploadProgress = 0;
  bool submitting = false;

  bool get _isCustomAddress => hospital?.id == 'custom';

  @override
  void dispose() {
    customAddressController.dispose();
    spotController.dispose();
    super.dispose();
  }

  Future<void> pickPrescription(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        imageQuality: 72,
        maxWidth: 1600,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        prescriptionBytes = bytes;
        prescriptionName = file.name;
        usingSamplePrescription = false;
        uploadProgress = 0;
      });
    } catch (exception) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not select prescription: $exception')),
      );
    }
  }

  Future<void> submit() async {
    final customAddress = customAddressController.text.trim();
    if (hospital == null ||
        (_isCustomAddress && customAddress.isEmpty) ||
        (prescriptionBytes == null && !usingSamplePrescription) ||
        spotController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isCustomAddress && customAddress.isEmpty
                ? 'Enter a delivery address, delivery spot and prescription.'
                : 'Choose a delivery location, spot and prescription.',
          ),
        ),
      );
      return;
    }
    final destination = _isCustomAddress
        ? Hospital('custom', customAddress, customAddress)
        : hospital!;
    setState(() {
      submitting = true;
      uploadProgress = 0.25;
    });
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (mounted) setState(() => uploadProgress = 0.7);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() => uploadProgress = 1);
    final order = ref
        .read(orderProvider.notifier)
        .createOrder(
          hospital: destination,
          deliverySpot: spotController.text.trim(),
        );
    context.pushReplacement('/patient/orders/${order.id}');
  }

  @override
  Widget build(BuildContext context) {
    final hospitals = ref.watch(demoHospitalsProvider);
    hospital ??= hospitals.first;
    return Scaffold(
      appBar: AppBar(title: const Text('New medicine order')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
          DropdownButtonFormField<Hospital>(
            initialValue: hospital,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Hospital / Delivery location',
            ),
            items: hospitals
                .map(
                  (item) =>
                      DropdownMenuItem(value: item, child: Text(item.name)),
                )
                .toList(),
            onChanged: (value) => setState(() => hospital = value),
          ),
          if (_isCustomAddress) ...[
            const SizedBox(height: 16),
            TextField(
              controller: customAddressController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Delivery address',
                hintText: 'Flat 204, Green Park Residency, Dharampeth',
              ),
            ),
          ],
          const SizedBox(height: 16),
          const Text(
            'Demo mode: sample pharmacies and quotes are used. '
            'Prescription upload is not sent to a server.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: spotController,
            decoration: InputDecoration(
              labelText: _isCustomAddress
                  ? 'Flat / floor / landmark'
                  : 'Ward / bed / delivery spot',
              hintText: _isCustomAddress
                  ? '2nd floor, near main gate'
                  : 'Ward 3, Bed 12',
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Prescription',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  if (prescriptionBytes != null)
                    Image.memory(
                      prescriptionBytes!,
                      height: 220,
                      fit: BoxFit.contain,
                    )
                  else if (usingSamplePrescription)
                    Container(
                      height: 160,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .secondaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.description_outlined, size: 48),
                          SizedBox(height: 8),
                          Text('Sample prescription attached'),
                        ],
                      ),
                    )
                  else
                    Container(
                      height: 160,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.document_scanner, size: 48),
                    ),
                  if (prescriptionName != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        prescriptionName!,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  if (submitting)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: LinearProgressIndicator(value: uploadProgress),
                    ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: submitting
                        ? null
                        : () => pickPrescription(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Take photo'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: submitting
                        ? null
                        : () => pickPrescription(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Choose from gallery'),
                  ),
                  if (Config.demoMode) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: submitting
                          ? null
                          : () => setState(() {
                              prescriptionBytes = null;
                              prescriptionName = 'sample-prescription.png';
                              usingSamplePrescription = true;
                              uploadProgress = 0;
                            }),
                      icon: const Icon(Icons.auto_fix_high),
                      label: const Text('Use sample prescription (demo)'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: submitting ? null : submit,
            child: submitting
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Submit prescription'),
          ),
            ],
          ),
        ),
      ),
    );
  }
}
