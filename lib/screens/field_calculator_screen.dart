import 'package:flutter/material.dart';
import '../widgets/result_card.dart';
import '../widgets/space_picker.dart';
import '../widgets/engineering_input.dart';
import '../widgets/save_dialog.dart';

class FieldInput {
  final String key, label, unit, initial;
  const FieldInput(this.key,this.label,this.unit,[this.initial='']);
}
class FieldOutput {
  final String key, label, unit;
  const FieldOutput(this.key,this.label,this.unit);
}
class FieldTool {
  final String title, formula, note;
  final List<FieldInput> inputs;
  final List<FieldOutput> outputs;
  final Map<String,double> Function(Map<String,double>) calculate;
  const FieldTool(this.title,this.formula,this.note,this.inputs,this.outputs,this.calculate);
}
class FieldCalculatorScreen extends StatefulWidget {
  final FieldTool tool;
  const FieldCalculatorScreen({super.key,required this.tool});
  @override
  State<FieldCalculatorScreen> createState()=>_FieldCalculatorScreenState();
}
class _FieldCalculatorScreenState extends State<FieldCalculatorScreen> {
  final _form=GlobalKey<FormState>();
  late final Map<String,TextEditingController> _controllers;
  Map<String,double>? _result;
  String _category='Residential', _room='';
  late final Map<String,String> _units;
  String? _error;
  @override
  void initState(){
    super.initState();
    _units={for(final f in widget.tool.inputs) f.key:f.unit};
    _controllers={for(final f in widget.tool.inputs) f.key:TextEditingController(text:f.initial)};
  }
  @override
  void dispose(){
    for(final c in _controllers.values){c.dispose();}
    super.dispose();
  }
  void _clear()=>setState((){_result=null;_error=null;});
  void _calculate(){
    _clear();
    if(!(_form.currentState?.validate()??false))return;
    final inputs={for(final f in widget.tool.inputs) f.key:double.parse(_controllers[f.key]!.text.trim())*engineeringUnits(f.unit)[_units[f.key]]!};
    try{
      final result=widget.tool.calculate(inputs);
      setState((){_result=result;});
      FocusScope.of(context).unfocus();
    } on ArgumentError catch(e){setState(()=>_error=e.message.toString());}
  }
  @override
  Widget build(BuildContext context){
    final tool=widget.tool;
    return Scaffold(appBar:AppBar(title:Text(tool.title)),
      body:SafeArea(child:SingleChildScrollView(padding:const EdgeInsets.all(16),
        child:Form(key:_form,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,
          children:[
            Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(
              crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text('Formula',style:Theme.of(context).textTheme.titleMedium),
                const SizedBox(height:8),Text(tool.formula),
                const SizedBox(height:8),Text(tool.note)]))),
            const SizedBox(height:16),
            SpacePicker(onChanged:(category,room){_category=category;_room=room;_clear();}),
            for(final f in tool.inputs)...[
              EngineeringInput(controller:_controllers[f.key]!,label:f.label,unit:f.unit,selectedUnit:_units[f.key]!,
                onUnit:(u){final c=_controllers[f.key]!;final n=double.tryParse(c.text.trim());final factors=engineeringUnits(f.unit);if(n!=null&&n.isFinite)c.text=(n*factors[_units[f.key]]!/factors[u]!).toStringAsPrecision(12);_units[f.key]=u;_clear();},
                onChanged:(_)=>_clear(),
                validator:(s){final n=double.tryParse((s??'').trim());
                  return n==null||!n.isFinite||n<0?'Enter a valid number.':null;}),
              const SizedBox(height:12),
            ],
            ElevatedButton.icon(onPressed:_calculate,icon:const Icon(Icons.calculate),label:const Text('Calculate')),
            if(_error!=null)...[const SizedBox(height:12),Text(_error!,style:TextStyle(color:Theme.of(context).colorScheme.error))],
            if(_result!=null)...[
              const SizedBox(height:16),
              ResultCard(title:'Calculation results',rows:[
                for(final o in tool.outputs) ResultRow(o.label,'${_result![o.key]!.toStringAsFixed(3)} ${o.unit}'),
              ],note:tool.note),
              const SizedBox(height:12),
              OutlinedButton.icon(onPressed:()=>showSaveCalculationDialog(context,
                calcType:tool.title,inputData:{'Building category':_category,'Room':_room,for(final f in tool.inputs)'${f.label} (${_units[f.key]})':double.parse(_controllers[f.key]!.text.trim())},
                outputData:{for(final o in tool.outputs)'${o.label} (${o.unit})':_result![o.key],
                  'Formula':tool.formula,'Assumptions':tool.note}),
                icon:const Icon(Icons.save_outlined),label:const Text('Save to project')),
            ],
          ],
        )),
      )),
    );
  }
}
