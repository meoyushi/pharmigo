// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/models/models.dart';
import '../../shared/money.dart';

class RequestDetailScreen extends StatefulWidget {
  final String requestId;

  const RequestDetailScreen({super.key, required this.requestId});

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  final lines = <MedicineLine>[MedicineLine(name: '', quantity: 1)];
  final etaController = TextEditingController(text: '30');
  final noteController = TextEditingController();

  int get totalPaise => lines
      .where((line) => line.inStock)
      .fold(0, (sum, line) => sum + line.totalPaise);

  /// Returns an error message, or null when the quote can be submitted.
  String? validateQuote() {
    for (final line in lines) {
      if (line.name.trim().isEmpty) return 'Every row needs a medicine name.';
      if (line.quantity < 1 || line.quantity > 999) {
        return 'Quantity for ${line.name} must be between 1 and 999.';
      }
      if (line.inStock && line.pricePaise <= 0) {
        return 'Enter a unit price for ${line.name}.';
      }
    }
    if (!lines.any((line) => line.inStock)) {
      return 'At least one medicine must be in stock to send a quote.';
    }
    final eta = int.tryParse(etaController.text.trim());
    if (eta == null || eta < 5 || eta > 240) {
      return 'Estimated delivery must be between 5 and 240 minutes.';
    }
    return null;
  }

  @override
  void dispose() {
    etaController.dispose();
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Request ${widget.requestId}')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final prescriptionViewer = Card(
            child: SizedBox(
              height: 420,
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 5,
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.document_scanner, size: 96),
                      SizedBox(height: 12),
                      Text('No prescription image in this demo'),
                    ],
                  ),
                ),
              ),
            ),
          );
          final quoteBuilder = Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Demo request: no prescription file is available.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Build quote',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  ...lines.asMap().entries.map((entry) {
                    final index = entry.key;
                    final line = entry.value;
                    // The key keeps each row's text attached to its own medicine
                    // when a row above it is removed.
                    return Padding(
                      key: ObjectKey(line),
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        children: [
                          TextFormField(
                            initialValue: line.name,
                            decoration: const InputDecoration(
                              labelText: 'Medicine',
                            ),
                            onChanged: (value) => line.name = value,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  initialValue: '${line.quantity}',
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Qty',
                                  ),
                                  onChanged: (value) => setState(
                                    () => line.quantity =
                                        int.tryParse(value.trim()) ?? 0,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  initialValue: line.pricePaise == 0
                                      ? ''
                                      : (line.pricePaise / 100).toStringAsFixed(2),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: const InputDecoration(
                                    labelText: 'Unit price (₹)',
                                  ),
                                  onChanged: (value) => setState(
                                    () => line.pricePaise =
                                        parseRupeesToPaise(value) ?? 0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('In stock'),
                            value: line.inStock,
                            onChanged: (value) =>
                                setState(() => line.inStock = value),
                          ),
                          if (lines.length > 1)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () =>
                                    setState(() => lines.removeAt(index)),
                                child: const Text('Remove'),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                  OutlinedButton.icon(
                    onPressed: () => setState(() => lines.add(MedicineLine())),
                    icon: const Icon(Icons.add),
                    label: const Text('Add medicine'),
                  ),
                  TextField(
                    controller: etaController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Estimated delivery (minutes)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(labelText: 'Note'),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Display total: ${formatPaise(totalPaise)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'A licensed pharmacist must review the prescription. '
                    'Do not dispense controlled or scheduled medicines '
                    'without applicable legal approval.',
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      final problem = validateQuote();
                      if (problem != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(problem)),
                        );
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Demo quote saved locally; no pharmacy was notified.',
                          ),
                        ),
                      );
                      context.pop();
                    },
                    child: const Text('Submit quote'),
                  ),
                ],
              ),
            ),
          );

          if (constraints.maxWidth >= 900) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: prescriptionViewer),
                Expanded(child: SingleChildScrollView(child: quoteBuilder)),
              ],
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [prescriptionViewer, quoteBuilder],
          );
        },
      ),
    );
  }
}
