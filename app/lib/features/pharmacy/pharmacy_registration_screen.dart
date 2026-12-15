import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class PharmacyRegistrationScreen extends StatefulWidget {
  const PharmacyRegistrationScreen({super.key});

  @override
  State<PharmacyRegistrationScreen> createState() =>
      _PharmacyRegistrationScreenState();
}

class _PharmacyRegistrationScreenState
    extends State<PharmacyRegistrationScreen> {
  final formKey = GlobalKey<FormState>();
  final shopName = TextEditingController();
  final address = TextEditingController();
  final licence = TextEditingController();
  final gstin = TextEditingController();
  final pharmacist = TextEditingController();
  final registration = TextEditingController();
  final latitude = TextEditingController();
  final longitude = TextEditingController();
  Uint8List? licenceImage;
  String? licencePhotoName;
  TimeOfDay? openingTime;
  TimeOfDay? closingTime;
  bool submitting = false;

  @override
  void dispose() {
    shopName.dispose();
    address.dispose();
    licence.dispose();
    gstin.dispose();
    pharmacist.dispose();
    registration.dispose();
    latitude.dispose();
    longitude.dispose();
    super.dispose();
  }

  Future<void> pickLicenceImage(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 2000,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        licenceImage = bytes;
        licencePhotoName = file.name;
      });
    } catch (exception) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not select licence image: $exception')),
      );
    }
  }

  Future<void> selectTime({required bool opening}) async {
    final time = await showTimePicker(
      context: context,
      initialTime: opening
          ? openingTime ?? const TimeOfDay(hour: 9, minute: 0)
          : closingTime ?? const TimeOfDay(hour: 21, minute: 0),
    );
    if (time == null || !mounted) return;
    setState(() {
      if (opening) {
        openingTime = time;
      } else {
        closingTime = time;
      }
    });
  }

  String? requiredValue(String? value) {
    if (value == null || value.trim().isEmpty) return 'This field is required';
    return null;
  }

  String? validateLatitude(String? value) =>
      _validateCoordinate(value, minimum: -90, maximum: 90);

  String? validateLongitude(String? value) =>
      _validateCoordinate(value, minimum: -180, maximum: 180);

  String? _validateCoordinate(
    String? value, {
    required int minimum,
    required int maximum,
  }) {
    final number = double.tryParse(value?.trim() ?? '');
    if (number == null || number < minimum || number > maximum) {
      return 'Enter a value between $minimum and $maximum';
    }
    return null;
  }

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    if (openingTime == null || closingTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose opening and closing times.')),
      );
      return;
    }
    if (licenceImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a drug licence photo.')),
      );
      return;
    }

    setState(() => submitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() => submitting = false);

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Demo application complete'),
        content: const Text(
          'This registration preview is local only. It has not been uploaded '
          'or submitted for admin approval.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pharmacy registration')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.info_outline),
                    title: Text('Demo mode'),
                    subtitle: Text(
                      'Details stay on this device and are not submitted.',
                    ),
                  ),
                ),
                _field(shopName, 'Shop name'),
                _field(address, 'Address', minLines: 2, maxLines: 4),
                _field(licence, 'Drug licence number'),
                TextFormField(
                  controller: gstin,
                  decoration: const InputDecoration(
                    labelText: 'GSTIN (optional)',
                  ),
                ),
                _field(pharmacist, 'Pharmacist name'),
                _field(registration, 'Pharmacist registration number'),
                const SizedBox(height: 12),
                Text(
                  'Shop location',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _field(
                        latitude,
                        'Latitude',
                        validator: validateLatitude,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _field(
                        longitude,
                        'Longitude',
                        validator: validateLongitude,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Opening hours',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => selectTime(opening: true),
                        child: Text(
                          openingTime == null
                              ? 'Choose opening time'
                              : 'Opens ${openingTime!.format(context)}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => selectTime(opening: false),
                        child: Text(
                          closingTime == null
                              ? 'Choose closing time'
                              : 'Closes ${closingTime!.format(context)}',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (licenceImage != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          Image.memory(
                            licenceImage!,
                            height: 180,
                            fit: BoxFit.contain,
                          ),
                          if (licencePhotoName != null) Text(licencePhotoName!),
                        ],
                      ),
                    ),
                  ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: submitting
                          ? null
                          : () => pickLicenceImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Take licence photo'),
                    ),
                    OutlinedButton.icon(
                      onPressed: submitting
                          ? null
                          : () => pickLicenceImage(ImageSource.gallery),
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Choose licence photo'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: submitting ? null : submit,
                  child: submitting
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Review registration'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    int? minLines,
    int? maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        minLines: minLines,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator ?? requiredValue,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
