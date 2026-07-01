import 'package:flutter/material.dart';
import '../utils/calculators.dart';
import '../widgets/result_card.dart';
import '../widgets/save_dialog.dart';

class CableSizingScreen extends StatefulWidget {
  const CableSizingScreen({super.key});

  @override
  State<CableSizingScreen> createState() => _CableSizingScreenState();
}

class _CableSizingScreenState extends State<CableSizingScreen> {
  final _ampsCtrl = TextEditingController();
  final _distanceCtrl = TextEditingController();
  String _installationType = 'conduit';
  String _material = 'copper';

  Map<String, String>? _result;

  void _calculate() {
    final amps = double.tryParse(_ampsCtrl.text) ?? 0;
    final distance = double.tryParse(_distanceCtrl.text) ?? 0;
    setState(() {
      _result = Calculators.cableSizing(
        amps: amps,
        distanceMeters: distance,
        installationType: _installationType,
        material: _material,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cable Sizing Tool')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _ampsCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Load (Amps)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _distanceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Distance (meters)'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _installationType,
              decoration: const InputDecoration(labelText: 'Installation Type'),
              items: const [
                DropdownMenuItem(value: 'conduit', child: Text('Conduit')),
                DropdownMenuItem(value: 'tray', child: Text('Cable Tray')),
                DropdownMenuItem(value: 'buried', child: Text('Buried')),
              ],
              onChanged: (v) => setState(() => _installationType = v ?? 'conduit'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _material,
              decoration: const InputDecoration(labelText: 'Conductor Material'),
              items: const [
                DropdownMenuItem(value: 'copper', child: Text('Copper')),
                DropdownMenuItem(value: 'aluminium', child: Text('Aluminium')),
              ],
              onChanged: (v) => setState(() => _material = v ?? 'copper'),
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
                title: 'Cable Sizing Result',
                rows: [
                  ResultRow('Recommended Cable', _result!['cableSize']!),
                ],
                note: '${_result!['voltageDropWarning']}\n${_result!['note']}',
                isWarning: _result!['voltageDropWarning']!.contains('high'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => showSaveCalculationDialog(
                  context,
                  calcType: 'cable',
                  inputData: {
                    'amps': _ampsCtrl.text,
                    'distance': _distanceCtrl.text,
                    'installationType': _installationType,
                    'material': _material,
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
