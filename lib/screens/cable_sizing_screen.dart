import 'package:flutter/material.dart';
import '../utils/calculators.dart';
import '../widgets/result_card.dart';
import '../widgets/space_picker.dart';
import '../widgets/save_dialog.dart';

class CableSizingScreen extends StatefulWidget {
  const CableSizingScreen({super.key});

  @override
  State<CableSizingScreen> createState() => _CableSizingScreenState();
}

class _CableSizingScreenState extends State<CableSizingScreen> {
  String _category='Residential', _room='';
  final _ampsCtrl = TextEditingController();
  final _distanceCtrl = TextEditingController();
  String _installationType = 'conduit';
  String _material = 'copper';

  Map<String, String>? _result;

  final _areaCtrl = TextEditingController(text: '2.5');
  final _dropCtrl = TextEditingController(text: '3');
  int _voltage = 230;
  @override
  void dispose() {
    _ampsCtrl.dispose();
    _distanceCtrl.dispose();
    _areaCtrl.dispose();
    _dropCtrl.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() => _result = null);
    try {
      if (true) {
        final n = double.tryParse(_ampsCtrl.text.trim());
        if (n == null || !n.isFinite || n <= 0) throw ArgumentError('Check numeric inputs.');
      }
      if (true) {
        final n = double.tryParse(_distanceCtrl.text.trim());
        if (n == null || !n.isFinite || n <= 0) throw ArgumentError('Check numeric inputs.');
      }
      if (true) {
        final n = double.tryParse(_areaCtrl.text.trim());
        if (n == null || !n.isFinite || n <= 0) throw ArgumentError('Check numeric inputs.');
      }
      if (true) {
        final n = double.tryParse(_dropCtrl.text.trim());
        if (n == null || !n.isFinite || n <= 0) throw ArgumentError('Check numeric inputs.');
      }
    final amps = double.tryParse(_ampsCtrl.text) ?? 0;
    final distance = double.tryParse(_distanceCtrl.text) ?? 0;
    setState(() {
      _result = Calculators.cableSizing(
        amps: amps,
        distanceMeters: distance,
        installationType: _installationType,
        material: _material,
        areaMm2: double.parse(_areaCtrl.text),
        maxDropPercent: double.parse(_dropCtrl.text),
        voltage: _voltage,
      );
    });
    } on ArgumentError catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message.toString())));
    }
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
            SpacePicker(onChanged:(category,room)=>setState((){_category=category;_room=room;_result=null;})),
            TextField(
              controller: _ampsCtrl,
              onChanged: (_) { if (_result != null) setState(() => _result = null); },
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Load (Amps)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _distanceCtrl,
              onChanged: (_) { if (_result != null) setState(() => _result = null); },
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'One-way length (m)'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _installationType,
              decoration: const InputDecoration(labelText: 'Installation Type'),
              items: const [
                DropdownMenuItem(value: 'conduit', child: Text('Conduit')),
                DropdownMenuItem(value: 'tray', child: Text('Cable Tray')),
                DropdownMenuItem(value: 'buried', child: Text('Buried')),
              ],
              onChanged: (v) => setState(() { _installationType = v ?? 'conduit'; _result = null; }),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _material,
              decoration: const InputDecoration(labelText: 'Conductor Material'),
              items: const [
                DropdownMenuItem(value: 'copper', child: Text('Copper')),
                DropdownMenuItem(value: 'aluminium', child: Text('Aluminium')),
              ],
              onChanged: (v) => setState(() { _material = v ?? 'copper'; _result = null; }),
            ),
            TextField(controller: _areaCtrl,
              onChanged: (_) { if (_result != null) setState(() => _result = null); }, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Trial conductor area (mm²)')),
            const SizedBox(height: 12),
            TextField(controller: _dropCtrl,
              onChanged: (_) { if (_result != null) setState(() => _result = null); }, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Voltage drop limit (%)')),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(initialValue: _voltage, decoration: const InputDecoration(labelText: 'Supply'), items: const [DropdownMenuItem(value: 230, child: Text('230 V single phase')), DropdownMenuItem(value: 400, child: Text('400 V three phase'))], onChanged: (v) => setState(() { _voltage = v ?? 230; _result = null; })),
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
                  ResultRow('Trial conductor', _result!['cableSize']!),
                  ResultRow('Voltage drop', _result!['voltageDrop']!),
                  ResultRow('Drop (%)', _result!['voltageDropPercent']!),
                ],
                note: '${_result!['voltageDropWarning']}\n${_result!['note']}',
                isWarning: _result!['voltageDropWarning']!.contains('Exceeds'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => showSaveCalculationDialog(
                  context,
                  calcType: 'cable',
                  inputData: {
                    'buildingCategory':_category,'roomType':_room,
                    'areaMm2': _areaCtrl.text, 'dropLimit': _dropCtrl.text, 'voltage': _voltage,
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
