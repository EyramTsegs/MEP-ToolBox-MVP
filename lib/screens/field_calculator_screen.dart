import 'package:flutter/material.dart';
import '../widgets/result_card.dart';
import '../widgets/engineering_input.dart';
import '../widgets/save_dialog.dart';
import '../utils/duty_transfers.dart';
import '../services/storage_service.dart';
import '../models/equipment_record.dart';
import '../utils/catalogue_matches.dart';
import '../widgets/catalogue_candidates.dart';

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
  late final Map<String,String> _units;
  String? _error;
  bool _importing=false;
  EquipmentRecord? _selectedModel;
  final _sources=<String,Map<String,dynamic>>{};
  Future<void> _importDuty()async{
    setState(()=>_importing=true);
    try{
      final records=await StorageService.instance.getAllCalculations(),projects=await StorageService.instance.getProjects();
      final choices=[for(final r in records)for(final t in dutyTransfers(widget.tool.title,r))(record:r,transfer:t)];
      if(!mounted)return;
      final index=await showDialog<int>(context:context,builder:(ctx)=>SimpleDialog(title:const Text('Choose saved calculation input'),children:[
        const Padding(padding:EdgeInsets.all(16),child:Text('Transfer the selected duty only. Check that project, system and design conditions match; other inputs remain editable.')),
        if(choices.isEmpty)const Padding(padding:EdgeInsets.all(16),child:Text('No compatible saved calculations.')),
        for(var i=0;i<choices.length;i++)SimpleDialogOption(onPressed:()=>Navigator.pop(ctx,i),child:Text('${projects.where((p)=>p.id==choices[i].record.projectId).map((p)=>p.name).firstOrNull??'Project'} — ${choices[i].record.label.isEmpty?choices[i].record.type:choices[i].record.label}\n${choices[i].transfer.label}')),
        SimpleDialogOption(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),
      ]));
      if(index==null||!mounted)return;
      final chosen=choices[index];
      setState((){for(final entry in chosen.transfer.inputs.entries){final field=widget.tool.inputs.where((f)=>f.key==entry.key).firstOrNull;if(field==null)continue;_units[field.key]=field.unit;_controllers[field.key]!.text=entry.value.toString();_sources[field.key]={'recordId':chosen.record.id,'projectId':chosen.record.projectId,'scope':chosen.transfer.label,'value':entry.value,'unit':field.unit};}_result=null;_error=null;_selectedModel=null;});
    }catch(e){if(mounted)setState(()=>_error='Unable to load compatible saved calculation.');}
    finally{if(mounted)setState(()=>_importing=false);}
  }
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
        child:Form(key:_form,child:Column(spacing:12,crossAxisAlignment:CrossAxisAlignment.stretch,
          children:[
            Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(
              crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text('Formula',style:Theme.of(context).textTheme.titleMedium),
                const SizedBox(height:8),Text(tool.formula),
                const SizedBox(height:8),Text(tool.note)]))),
            const SizedBox(height:16),
            if(dutyImportTools.contains(tool.title))OutlinedButton(onPressed:_importing?null:_importDuty,child:const Text('Import compatible saved calculation')),
            if(_sources.isNotEmpty)const Text('Imported fields are editable. Confirm the calculation scope before use.'),
            for(final f in tool.inputs)...[
              EngineeringInput(controller:_controllers[f.key]!,label:f.label,unit:f.unit,selectedUnit:_units[f.key]!,
                onUnit:(u){final c=_controllers[f.key]!;final n=double.tryParse(c.text.trim());final factors=engineeringUnits(f.unit);if(n!=null&&n.isFinite)c.text=(n*factors[_units[f.key]]!/factors[u]!).toStringAsPrecision(12);_units[f.key]=u;_clear();},
                onChanged:(_){_sources.remove(f.key);_clear();},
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
              if(tool.title=='UPS battery energy')CatalogueCandidates(title:'Manufacturer UPS nameplate candidates',note:'230 V models, output capacity screening only. Manufacturer battery runtime, voltage configuration, surge and installation checks remain required.',matches:(records)=>upsMatches(records,minimumKva:_result!['upsKva']!,minimumKw:double.parse(_controllers['kw']!.text)*engineeringUnits('kW')[_units['kw']]!*(1+double.parse(_controllers['r']!.text)/100)/(double.parse(_controllers['l']!.text)/100)),selected:_selectedModel,onSelected:(v)=>setState(()=>_selectedModel=v)),
              const SizedBox(height:12),
              OutlinedButton.icon(onPressed:()=>showSaveCalculationDialog(context,
                calcType:tool.title,inputData:{if(_sources.isNotEmpty)'sourceInputs':_sources,for(final f in tool.inputs)'${f.label} (${_units[f.key]})':double.parse(_controllers[f.key]!.text.trim())},
                outputData:{if(_selectedModel!=null)'manufacturerCandidate':_selectedModel!.toJson(),'canonicalOutputs':_result!,for(final o in tool.outputs)'${o.label} (${o.unit})':_result![o.key],
                  'Formula':tool.formula,'Assumptions':tool.note}),
                icon:const Icon(Icons.save_outlined),label:const Text('Save to project')),
            ],
          ],
        )),
      )),
    );
  }
}
