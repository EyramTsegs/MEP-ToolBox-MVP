import 'package:flutter/material.dart';
import '../utils/calculators.dart';
import '../widgets/result_card.dart';
import '../widgets/save_dialog.dart';

class AcCalculatorScreen extends StatefulWidget {
  const AcCalculatorScreen({super.key});

  @override
  State<AcCalculatorScreen> createState() => _AcCalculatorScreenState();
}

class _AcCalculatorScreenState extends State<AcCalculatorScreen> {
  String _roomType = 'office';
  final _areaCtrl = TextEditingController();
  final _heightCtrl = TextEditingController(text: '2.7');
  final _occupantsCtrl = TextEditingController(text: '1');
  bool _sunExposure = false;
  String _equipmentLoad = 'low';

  Map<String, dynamic>? _result;


  @override
  void dispose() {
    _areaCtrl.dispose();
    _heightCtrl.dispose();
    _occupantsCtrl.dispose();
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
        final n = double.tryParse(_heightCtrl.text.trim());
        if (n == null || !n.isFinite || n <= 0) throw ArgumentError('Check numeric inputs.');
      }
      if (_occupantsCtrl.text.trim().isNotEmpty) {
        final n = int.tryParse(_occupantsCtrl.text.trim());
        if (n == null || !n.isFinite || n < 0) throw ArgumentError('Check numeric inputs.');
      }
    final area = double.tryParse(_areaCtrl.text) ?? 0;
    final height = double.tryParse(_heightCtrl.text) ?? 2.7;
    final occupants = int.tryParse(_occupantsCtrl.text) ?? 0;

    setState(() {
      _result = Calculators.acLoad(
        roomType: _roomType,
        areaSqm: area,
        ceilingHeight: height,
        occupants: occupants,
        sunExposure: _sunExposure,
        equipmentLoad: _equipmentLoad,
      );
    });
    } on ArgumentError catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Air Conditioning Calculator')),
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
                DropdownMenuItem(value: 'living room', child: Text('Living Room')),
                DropdownMenuItem(value: 'restaurant', child: Text('Restaurant / Lounge')),
                DropdownMenuItem(value: 'shop', child: Text('Shop')),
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
            TextField(
              controller: _heightCtrl,
              onChanged: (_) { if (_result != null) setState(() => _result = null); },
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Ceiling Height (m)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _occupantsCtrl,
              onChanged: (_) { if (_result != null) setState(() => _result = null); },
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Number of Occupants'),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Sun Exposure'),
              value: _sunExposure,
              onChanged: (v) => setState(() { _sunExposure = v; _result = null; }),
            ),
            DropdownButtonFormField<String>(
              initialValue: _equipmentLoad,
              decoration: const InputDecoration(labelText: 'Equipment Load'),
              items: const [
                DropdownMenuItem(value: 'low', child: Text('Low')),
                DropdownMenuItem(value: 'medium', child: Text('Medium')),
                DropdownMenuItem(value: 'high', child: Text('High')),
              ],
              onChanged: (v) => setState(() { _equipmentLoad = v ?? 'low'; _result = null; }),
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
                title: 'Cooling Load Result',
                rows: [
                  ResultRow('Cooling Load',
                      '${(_result!['coolingLoadBtu'] as double).toStringAsFixed(0)} BTU/hr'),
                  ResultRow('Cooling Load',
                      '${(_result!['coolingLoadKw'] as double).toStringAsFixed(2)} kW'),
                  ResultRow('Trial unit size', '${_result!['recommendedSizeBtu']} BTU/h'),
                  ResultRow('Number of units', '${_result!['unitCount']}'),
                  ResultRow('Total capacity', '${_result!['totalCapacityBtu']} BTU/h'),
                ],
                note: 'Rule-of-thumb estimate (750 BTU/m² base). Verify with detailed heat load calc for critical spaces.',
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => showSaveCalculationDialog(
                  context,
                  calcType: 'ac',
                  inputData: {
                    'roomType': _roomType,
                    'area': _areaCtrl.text,
                    'height': _heightCtrl.text,
                    'occupants': _occupantsCtrl.text,
                    'sunExposure': _sunExposure,
                    'equipmentLoad': _equipmentLoad,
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
