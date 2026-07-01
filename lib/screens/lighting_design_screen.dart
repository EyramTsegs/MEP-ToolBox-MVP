import 'package:flutter/material.dart';
import '../utils/calculators.dart';
import '../widgets/result_card.dart';
import '../widgets/save_dialog.dart';

class LightingDesignScreen extends StatefulWidget {
  const LightingDesignScreen({super.key});

  @override
  State<LightingDesignScreen> createState() => _LightingDesignScreenState();
}

class _LightingDesignScreenState extends State<LightingDesignScreen> {
  String _roomType = 'office';
  final _areaCtrl = TextEditingController();
  double _lux = 300;

  final Map<String, double> _luxPresets = const {
    'Corridor (100 lux)': 100,
    'Bedroom (150 lux)': 150,
    'Warehouse (200 lux)': 200,
    'Shop (300 lux)': 300,
    'Office (500 lux)': 500,
  };

  Map<String, dynamic>? _result;

  void _calculate() {
    final area = double.tryParse(_areaCtrl.text) ?? 0;
    setState(() {
      _result = Calculators.lightingDesign(
        roomType: _roomType,
        areaSqm: area,
        luxLevel: _lux,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lighting Design Tool')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              value: _roomType,
              decoration: const InputDecoration(labelText: 'Room Type'),
              items: const [
                DropdownMenuItem(value: 'office', child: Text('Office')),
                DropdownMenuItem(value: 'bedroom', child: Text('Bedroom')),
                DropdownMenuItem(value: 'shop', child: Text('Shop')),
                DropdownMenuItem(value: 'warehouse', child: Text('Warehouse')),
                DropdownMenuItem(value: 'corridor', child: Text('Corridor')),
              ],
              onChanged: (v) => setState(() => _roomType = v ?? 'office'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _areaCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Area (m²)'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<double>(
              value: _lux,
              decoration: const InputDecoration(labelText: 'Lux Level'),
              items: _luxPresets.entries
                  .map((e) => DropdownMenuItem(value: e.value, child: Text(e.key)))
                  .toList(),
              onChanged: (v) => setState(() => _lux = v ?? 300),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _calculate,
              icon: const Icon(Icons.calculate),
              label: const Text('Calculate'),
            ),
            if (_result != null) ...[
              const SizedBox(height: 20),
              ResultCard(
                title: 'Lighting Design Result',
                rows: [
                  ResultRow('Fittings Required', '${_result!['fittingsRequired']}'),
                  ResultRow('Estimated Wattage', '${_result!['estimatedWattage']} W'),
                  ResultRow('Approx. Spacing',
                      '${(_result!['spacingMeters'] as double).toStringAsFixed(1)} m'),
                ],
                note: 'Based on 3000 lm reference fitting (~18W LED). Adjust for actual luminaire spec.',
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => showSaveCalculationDialog(
                  context,
                  calcType: 'lighting',
                  inputData: {
                    'roomType': _roomType,
                    'area': _areaCtrl.text,
                    'lux': _lux,
                  },
                  outputData: _result!,
                ),
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save to Project'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
