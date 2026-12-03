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

  final _lumensCtrl = TextEditingController(text: '3000');
  final _wattsCtrl = TextEditingController(text: '18');
  final _ufCtrl = TextEditingController(text: '0.7');
  final _mfCtrl = TextEditingController(text: '0.8');
  @override
  void dispose() {
    _areaCtrl.dispose();
    _lumensCtrl.dispose();
    _wattsCtrl.dispose();
    _ufCtrl.dispose();
    _mfCtrl.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() => _result = null);
    try {
      if (true) {
        final n = double.tryParse(_areaCtrl.text.trim());
        if (n == null || !n.isFinite || n <= 0) throw ArgumentError('Check numeric inputs.');
      }
      if (true) {
        final n = double.tryParse(_lumensCtrl.text.trim());
        if (n == null || !n.isFinite || n <= 0) throw ArgumentError('Check numeric inputs.');
      }
      if (true) {
        final n = double.tryParse(_wattsCtrl.text.trim());
        if (n == null || !n.isFinite || n <= 0) throw ArgumentError('Check numeric inputs.');
      }
      if (true) {
        final n = double.tryParse(_ufCtrl.text.trim());
        if (n == null || !n.isFinite || n <= 0) throw ArgumentError('Check numeric inputs.');
      }
      if (true) {
        final n = double.tryParse(_mfCtrl.text.trim());
        if (n == null || !n.isFinite || n <= 0) throw ArgumentError('Check numeric inputs.');
      }
    final area = double.tryParse(_areaCtrl.text) ?? 0;
    setState(() {
      _result = Calculators.lightingDesign(
        roomType: _roomType,
        areaSqm: area,
        luxLevel: _lux,
        lumensPerFitting: double.parse(_lumensCtrl.text),
        wattsPerFitting: double.parse(_wattsCtrl.text),
        utilisationFactor: double.parse(_ufCtrl.text),
        maintenanceFactor: double.parse(_mfCtrl.text),
      );
    });
    } on ArgumentError catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message.toString())));
    }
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
              initialValue: _roomType,
              decoration: const InputDecoration(labelText: 'Room Type'),
              items: const [
                DropdownMenuItem(value: 'office', child: Text('Office')),
                DropdownMenuItem(value: 'bedroom', child: Text('Bedroom')),
                DropdownMenuItem(value: 'shop', child: Text('Shop')),
                DropdownMenuItem(value: 'warehouse', child: Text('Warehouse')),
                DropdownMenuItem(value: 'corridor', child: Text('Corridor')),
              ],
              onChanged: (v) => setState(() { _roomType = v ?? 'office'; _result = null; }),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _areaCtrl,
              onChanged: (_) { if (_result != null) setState(() => _result = null); },
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Area (m²)'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<double>(
              initialValue: _lux,
              decoration: const InputDecoration(labelText: 'Lux Level'),
              items: _luxPresets.entries
                  .map((e) => DropdownMenuItem(value: e.value, child: Text(e.key)))
                  .toList(),
              onChanged: (v) => setState(() { _lux = v ?? 300; _result = null; }),
            ),
            TextField(controller: _lumensCtrl,
              onChanged: (_) { if (_result != null) setState(() => _result = null); }, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Lumens per fitting')),
            const SizedBox(height: 12),
            TextField(controller: _wattsCtrl,
              onChanged: (_) { if (_result != null) setState(() => _result = null); }, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Watts per fitting')),
            const SizedBox(height: 12),
            TextField(controller: _ufCtrl,
              onChanged: (_) { if (_result != null) setState(() => _result = null); }, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Utilisation factor (0–1)')),
            const SizedBox(height: 12),
            TextField(controller: _mfCtrl,
              onChanged: (_) { if (_result != null) setState(() => _result = null); }, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Maintenance factor (0–1)')),
            const SizedBox(height: 12),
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
                note: 'Lumen method: lux × area / (lumens × utilisation × maintenance). Verify actual photometric layout.',
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => showSaveCalculationDialog(
                  context,
                  calcType: 'lighting',
                  inputData: {
                    'lumens': _lumensCtrl.text, 'watts': _wattsCtrl.text, 'uf': _ufCtrl.text, 'mf': _mfCtrl.text,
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
