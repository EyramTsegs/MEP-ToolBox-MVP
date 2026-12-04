import 'package:flutter/material.dart';
import '../utils/calculators.dart';
import '../utils/space_catalog.dart';
import '../widgets/space_picker.dart';
import '../widgets/result_card.dart';
import '../widgets/engineering_input.dart';
import '../widgets/save_dialog.dart';

class LightingDesignScreen extends StatefulWidget {
  const LightingDesignScreen({super.key});

  @override
  State<LightingDesignScreen> createState() => _LightingDesignScreenState();
}

class _LightingDesignScreenState extends State<LightingDesignScreen> {
  final _displayUnits=<String,String>{};
  String _roomType = '', _category='Residential';
  final _areaCtrl = TextEditingController();
  final _luxCtrl=TextEditingController();
  Map<String, dynamic>? _result;

  final _lumensCtrl = TextEditingController(text: '3000');
  final _wattsCtrl = TextEditingController(text: '18');
  final _ufCtrl = TextEditingController(text: '0.7');
  final _mfCtrl = TextEditingController(text: '0.8');
  @override
  void dispose() {
    _areaCtrl.dispose();
    _luxCtrl.dispose();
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
        luxLevel: double.tryParse(_luxCtrl.text) ?? double.nan,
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
            SpacePicker(onChanged:(category,room)=>setState((){_category=category;_roomType=room;_luxCtrl.text=illustrativeLux[room]?.toString()??'';_result=null;})),
            const SizedBox(height:12),
            CanonicalEngineeringInput(controller:_areaCtrl,label:'Area',unit:'m²',onChanged:()=>setState(()=>_result=null),onUnit:(v)=>_displayUnits['Area']=v),
            const SizedBox(height: 12),
            TextField(controller:_luxCtrl,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Target illuminance (lux)'),onChanged:(_)=>setState(()=>_result=null)),
            const Text('Room suggestions are illustrative, not Ghanaian code minima. Verify the task plane, applicable guidance and outdoor uniformity.'),
            CanonicalEngineeringInput(controller:_lumensCtrl,label:'Lumens per fitting',unit:'lm',onChanged:()=>setState(()=>_result=null),onUnit:(v)=>_displayUnits['Lumens per fitting']=v),
            const SizedBox(height: 12),
            CanonicalEngineeringInput(controller:_wattsCtrl,label:'Watts per fitting',unit:'W',onChanged:()=>setState(()=>_result=null),onUnit:(v)=>_displayUnits['Watts per fitting']=v),
            const SizedBox(height: 12),
            CanonicalEngineeringInput(controller:_ufCtrl,label:'Utilisation factor',unit:'0–1',onChanged:()=>setState(()=>_result=null),onUnit:(v)=>_displayUnits['Utilisation factor']=v),
            const SizedBox(height: 12),
            CanonicalEngineeringInput(controller:_mfCtrl,label:'Maintenance factor',unit:'0–1',onChanged:()=>setState(()=>_result=null),onUnit:(v)=>_displayUnits['Maintenance factor']=v),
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
                    'selectedUnits':_displayUnits,
                    'lumens': _lumensCtrl.text, 'watts': _wattsCtrl.text, 'uf': _ufCtrl.text, 'mf': _mfCtrl.text,
                    'buildingCategory':_category,'roomType': _roomType,
                    'area': _areaCtrl.text,
                    'lux': double.parse(_luxCtrl.text),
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
