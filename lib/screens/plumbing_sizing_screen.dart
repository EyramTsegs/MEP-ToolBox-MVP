import 'package:flutter/material.dart';
import '../utils/calculators.dart';
import '../widgets/result_card.dart';
import '../widgets/space_picker.dart';
import '../widgets/save_dialog.dart';

class PlumbingSizingScreen extends StatefulWidget {
  const PlumbingSizingScreen({super.key});

  @override
  State<PlumbingSizingScreen> createState() => _PlumbingSizingScreenState();
}

class _PlumbingSizingScreenState extends State<PlumbingSizingScreen> {
  String _category='Residential', _room='';
  String _fixtureType = 'sink';
  final _qtyCtrl = TextEditingController();
  final _flowCtrl=TextEditingController(text:'0.15');
  final _customCtrl=TextEditingController();
  static const fixtureExamples=<String,double>{'sink':0.15,'wc':0.10,'shower':0.15,'basin':0.10};
  String _material = 'PVC';

  Map<String, String>? _result;


  @override
  void dispose() {
    _qtyCtrl.dispose();_flowCtrl.dispose();_customCtrl.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() => _result = null);
    try {
      if (true) {
        final n = int.tryParse(_qtyCtrl.text.trim());
        if (n == null || !n.isFinite || n <= 0) throw ArgumentError('Check numeric inputs.');
      }
    final qty = int.tryParse(_qtyCtrl.text) ?? 0;
    final flow=double.tryParse(_flowCtrl.text.trim());
    if(flow==null||!flow.isFinite||flow<=0)throw ArgumentError('Enter a verified positive fixture flow.');
    if(_fixtureType=='custom'&&_customCtrl.text.trim().isEmpty)throw ArgumentError('Enter a custom fixture name.');
    setState(() {
      _result = Calculators.plumbingSizing(
        fixtureType: _fixtureType,
        quantity: qty,flowPerFixture:flow,
      );
    });
    } on ArgumentError catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plumbing Sizing Tool')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SpacePicker(onChanged:(category,room)=>setState((){_category=category;_room=room;_result=null;})),
            DropdownButtonFormField<String>(
              initialValue: _fixtureType,
              decoration: const InputDecoration(labelText: 'Fixture Type'),
              items: const [
                DropdownMenuItem(value: 'sink', child: Text('Sink')),
                DropdownMenuItem(value: 'wc', child: Text('WC (Toilet)')),
                DropdownMenuItem(value: 'shower', child: Text('Shower')),
                DropdownMenuItem(value: 'basin', child: Text('Basin')),
                DropdownMenuItem(value:'bath',child:Text('Bath')),
                DropdownMenuItem(value:'bidet',child:Text('Bidet')),
                DropdownMenuItem(value:'urinal',child:Text('Urinal')),
                DropdownMenuItem(value:'washing machine',child:Text('Washing machine')),
                DropdownMenuItem(value:'dishwasher',child:Text('Dishwasher')),
                DropdownMenuItem(value:'utility sink',child:Text('Utility sink')),
                DropdownMenuItem(value:'hose bib',child:Text('Outdoor tap / hose bib')),
                DropdownMenuItem(value:'custom',child:Text('Custom fixture')),
              ],
              onChanged: (v) => setState(() { _fixtureType = v ?? 'sink';_flowCtrl.text=fixtureExamples[_fixtureType]?.toString()??''; _result = null; }),
            ),
            if(_fixtureType=='custom') TextField(controller:_customCtrl,decoration:const InputDecoration(labelText:'Custom fixture name'),onChanged:(_)=>setState(()=>_result=null)),
            TextField(controller:_flowCtrl,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Flow per fixture (L/s)'),onChanged:(_)=>setState(()=>_result=null)),
            const Text('Existing fixture flow suggestions are illustrative; enter manufacturer or verified project flow.'),
            const SizedBox(height: 12),
            TextField(
              controller: _qtyCtrl,
              onChanged: (_) { if (_result != null) setState(() => _result = null); },
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Quantity'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _material,
              decoration: const InputDecoration(labelText: 'Pipe Material'),
              items: const [
                DropdownMenuItem(value: 'PVC', child: Text('PVC')),
                DropdownMenuItem(value: 'PPR', child: Text('PPR')),
                DropdownMenuItem(value: 'Copper', child: Text('Copper')),
              ],
              onChanged: (v) => setState(() { _material = v ?? 'PVC'; _result = null; }),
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
                title: 'Plumbing Sizing Result',
                rows: [
                  ResultRow('Theoretical internal bore', _result!['pipeDiameter']!),
                ],
                note: _result!['flowEstimate'],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => showSaveCalculationDialog(
                  context,
                  calcType: 'plumbing',
                  inputData: {
                    'buildingCategory':_category,'roomType':_room,
                    'fixtureType': _fixtureType=='custom'?_customCtrl.text.trim():_fixtureType,
                    'flowPerFixtureL/s':_flowCtrl.text,
                    'quantity': _qtyCtrl.text,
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
