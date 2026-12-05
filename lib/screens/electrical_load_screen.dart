import 'package:flutter/material.dart';
import '../utils/calculators.dart';
import 'automatic_cable_screen.dart';
import '../widgets/result_card.dart';
import '../widgets/engineering_input.dart';
import '../widgets/save_dialog.dart';

class ElectricalLoadScreen extends StatefulWidget {
  const ElectricalLoadScreen({super.key});

  @override
  State<ElectricalLoadScreen> createState() => _ElectricalLoadScreenState();
}

class _ElectricalLoadScreenState extends State<ElectricalLoadScreen> {
  final _displayUnits=<String,String>{};
  final _lightingCtrl = TextEditingController();
  final _socketCtrl = TextEditingController();
  final _socketWattsCtrl = TextEditingController(text:'200');
  final _acCtrl = TextEditingController();
  final _heaterCtrl = TextEditingController();
  final _otherCtrl = TextEditingController();
  int _voltage = 230;

  ElectricalLoadResult? _result;

  final _pfCtrl = TextEditingController(text: '0.9');
  @override
  void dispose() {
    _lightingCtrl.dispose();
    _socketCtrl.dispose();
    _socketWattsCtrl.dispose();
    _acCtrl.dispose();
    _heaterCtrl.dispose();
    _otherCtrl.dispose();
    _pfCtrl.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() => _result = null);
    try {
      if (_lightingCtrl.text.trim().isNotEmpty) {
        final n = double.tryParse(_lightingCtrl.text.trim());
        if (n == null || !n.isFinite || n < 0) throw ArgumentError('Check numeric inputs.');
      }
      if (_socketCtrl.text.trim().isNotEmpty) {
        final n = int.tryParse(_socketCtrl.text.trim());
        if (n == null || !n.isFinite || n < 0) throw ArgumentError('Check numeric inputs.');
      }
      if (_acCtrl.text.trim().isNotEmpty) {
        final n = double.tryParse(_acCtrl.text.trim());
        if (n == null || !n.isFinite || n < 0) throw ArgumentError('Check numeric inputs.');
      }
      if (_heaterCtrl.text.trim().isNotEmpty) {
        final n = double.tryParse(_heaterCtrl.text.trim());
        if (n == null || !n.isFinite || n < 0) throw ArgumentError('Check numeric inputs.');
      }
      if (_otherCtrl.text.trim().isNotEmpty) {
        final n = double.tryParse(_otherCtrl.text.trim());
        if (n == null || !n.isFinite || n < 0) throw ArgumentError('Check numeric inputs.');
      }
      if (true) {
        final n = double.tryParse(_pfCtrl.text.trim());
        if (n == null || !n.isFinite || n <= 0) throw ArgumentError('Check numeric inputs.');
      }
    final lighting = double.tryParse(_lightingCtrl.text) ?? 0;
    final sockets = int.tryParse(_socketCtrl.text) ?? 0;
    final ac = double.tryParse(_acCtrl.text) ?? 0;
    final heater = double.tryParse(_heaterCtrl.text) ?? 0;
    final other = double.tryParse(_otherCtrl.text) ?? 0;

    setState(() {
      _result = Calculators.electricalLoad(
        lightingW: lighting,
        socketCount: sockets,
        socketWattEach: double.tryParse(_socketWattsCtrl.text)??double.nan,
        acLoadKw: ac,
        waterHeaterKw: heater,
        otherLoadKw: other,
        voltage: _voltage,
        powerFactor: double.parse(_pfCtrl.text),
      );
    });
    } on ArgumentError catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Electrical Load Calculator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CanonicalEngineeringInput(controller:_lightingCtrl,label:'Lighting load',unit:'W',onChanged:()=>setState(()=>_result=null),onUnit:(v)=>_displayUnits['Lighting load']=v),
            const SizedBox(height: 12),
            TextField(
              controller: _socketCtrl,
              onChanged: (_) { if (_result != null) setState(() => _result = null); },
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Socket outlet count'),
            ),
            CanonicalEngineeringInput(controller:_socketWattsCtrl,label:'Design watts per socket outlet',unit:'W',onChanged:()=>setState(()=>_result=null),onUnit:(v)=>_displayUnits['Socket watts']=v),
            const Text('Editable planning allowance; enter the actual simultaneous socket load where known.'),
            const SizedBox(height: 12),
            CanonicalEngineeringInput(controller:_acCtrl,label:'AC electrical input (not cooling capacity)',unit:'kW',onChanged:()=>setState(()=>_result=null),onUnit:(v)=>_displayUnits['AC electrical input (not cooling capacity)']=v),
            const SizedBox(height: 12),
            CanonicalEngineeringInput(controller:_heaterCtrl,label:'Water heater electrical input',unit:'kW',onChanged:()=>setState(()=>_result=null),onUnit:(v)=>_displayUnits['Water heater electrical input']=v),
            const SizedBox(height: 12),
            CanonicalEngineeringInput(controller:_otherCtrl,label:'Other loads',unit:'kW',onChanged:()=>setState(()=>_result=null),onUnit:(v)=>_displayUnits['Other loads']=v),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _voltage,
              decoration: const InputDecoration(labelText: 'Voltage'),
              items: const [
                DropdownMenuItem(value: 230, child: Text('230V (Single-Phase)')),
                DropdownMenuItem(value: 400, child: Text('400V (Three-Phase)')),
              ],
              onChanged: (v) => setState(() { _voltage = v ?? 230; _result = null; }),
            ),
            CanonicalEngineeringInput(controller:_pfCtrl,label:'Power factor',unit:'0–1',onChanged:()=>setState(()=>_result=null),onUnit:(v)=>_displayUnits['Power factor']=v),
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
                title: 'Load Summary',
                rows: [
                  ResultRow('Total Load', '${_result!.totalLoadKw.toStringAsFixed(2)} kW'),
                  ResultRow('Apparent Power', '${_result!.totalLoadKva.toStringAsFixed(2)} kVA'),
                  ResultRow('Current', '${_result!.currentAmps.toStringAsFixed(1)} A'),
                ],
                note: 'Continue below to select a cable and breaker for this design current, or save the load alone for a building-level calculation.',
              ),
              const SizedBox(height: 12),
              AutomaticCableForm(key:ValueKey(_result),embedded:true,initialCurrent:_result!.currentAmps,initialVoltage:_voltage,initialPf:double.parse(_pfCtrl.text),
                loadInputs:{'selectedUnits':Map<String,String>.from(_displayUnits),'powerFactor':_pfCtrl.text,'lightingW':_lightingCtrl.text,'sockets':_socketCtrl.text,'socketWattsEach':_socketWattsCtrl.text,'acKw':_acCtrl.text,'heaterKw':_heaterCtrl.text,'otherKw':_otherCtrl.text,'voltage':_voltage},
                loadOutputs:{'totalLoadKw':_result!.totalLoadKw,'totalLoadKva':_result!.totalLoadKva,'currentAmps':_result!.currentAmps,'phaseRecommendation':_result!.phaseRecommendation}),
              const SizedBox(height:12),
              OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:'electrical',inputData:{'powerFactor':_pfCtrl.text,'lightingW':_lightingCtrl.text,'sockets':_socketCtrl.text,'socketWattsEach':_socketWattsCtrl.text,'acKw':_acCtrl.text,'heaterKw':_heaterCtrl.text,'otherKw':_otherCtrl.text,'voltage':_voltage},outputData:{'totalLoadKw':_result!.totalLoadKw,'totalLoadKva':_result!.totalLoadKva,'currentAmps':_result!.currentAmps,'selectionStatus':'Load only; cable selection not completed'}),child:const Text('Save load only for generator or feeder design')),
            ],
          ],
        ),
      ),
    );
  }
}
