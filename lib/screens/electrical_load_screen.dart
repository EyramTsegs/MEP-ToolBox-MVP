import 'package:flutter/material.dart';
import 'electrical_design_screen.dart';
import '../models/models.dart';
import '../utils/calculators.dart';
import '../utils/load_schedule.dart';
import '../utils/project_loads.dart';
import '../widgets/load_schedule_editor.dart';
import '../widgets/project_load_picker.dart';
import '../widgets/engineering_input.dart';
import '../widgets/result_card.dart';
import '../widgets/save_dialog.dart';
import 'automatic_cable_screen.dart';

class ElectricalLoadScreen extends StatefulWidget{
 const ElectricalLoadScreen({super.key});
 @override
 State<ElectricalLoadScreen> createState()=>_ElectricalLoadScreenState();
}
class _ElectricalLoadScreenState extends State<ElectricalLoadScreen>{
 String mode='Room schedule',unit='kW';
 int voltage=230;
 final fields={for(final e in {'total':'','pf':'0.9','lights':'0','sockets':'0','socketW':'200','ac':'0','heater':'0','other':'0'}.entries)e.key:TextEditingController(text:e.value)};
 List<LoadRoom> rooms=[const LoadRoom(1)];
 List<CalculationRecord> selected=[];
 ElectricalLoadResult? result;
 Map<String,dynamic> inputs={};
 String? error;
 @override
 void dispose(){for(final c in fields.values)c.dispose();super.dispose();}
 void clear(){result=null;inputs={};error=null;}
 double read(String key)=>double.tryParse(fields[key]!.text.trim())??double.nan;
 void calculate(){
  setState(clear);
  try{
   final pf=read('pf');
   double kw;
   final details=<String,dynamic>{'mode':mode,'voltage':voltage,'powerFactor':pf};
   if(mode=='Known total'){
    kw=read('total')*(unit=='kVA'?pf:1);
    details.addAll({'enteredLoad':read('total'),'enteredUnit':unit});
   }else if(mode=='Room schedule'){
    final totals=scheduleTotals(rooms);
    kw=totals['totalKw'] as double;details.addAll(totals);
   }else if(mode=='Import project'){
    if(selected.isEmpty)throw ArgumentError('Select saved electrical loads.');
    kw=selected.fold<double>(0,(s,r)=>s+projectElectricalKw(r)!);
    details['sourceRecords']=[for(final r in selected){'id':r.id,'type':r.type,'room':r.room,'kW':projectElectricalKw(r)}];
   }else{
    final count=read('sockets');
    for(final key in ['lights','sockets','socketW','ac','heater','other']){Calculators.validate(read(key),key);}
    if(count!=count.roundToDouble())throw ArgumentError('Socket count must be a whole number.');
    kw=read('lights')/1000+count*read('socketW')/1000+read('ac')+read('heater')+read('other');
    details.addAll({for(final k in ['lights','sockets','socketW','ac','heater','other'])k:read(k)});
   }
   final r=Calculators.electricalLoad(lightingW:0,socketCount:0,acLoadKw:0,waterHeaterKw:0,otherLoadKw:kw,voltage:voltage,powerFactor:pf);
   FocusScope.of(context).unfocus();
   setState((){result=r;inputs=details;});
  }on ArgumentError catch(e){setState(()=>error=e.message.toString());}
 }
 Widget field(String key,String label,String unit)=>Padding(padding:const EdgeInsets.only(bottom:10),child:CanonicalEngineeringInput(key:ValueKey('$key:$unit'),controller:fields[key]!,label:label,unit:unit,onChanged:()=>setState(clear)));
 @override
 Widget build(BuildContext context){
  final r=result;
  final outputs=r==null?<String,dynamic>{}:{'totalLoadKw':r.totalLoadKw,'totalLoadKva':r.totalLoadKva,'currentAmps':r.currentAmps,'phaseRecommendation':r.phaseRecommendation};
  return Scaffold(appBar:AppBar(title:const Text('Electrical Load Calculator')),body:SingleChildScrollView(padding:const EdgeInsets.all(16),child:Column(spacing:12,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   OutlinedButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ElectricalDesignScreen())),child:const Text('Detailed room, circuit and DB design')),
   DropdownButtonFormField<String>(initialValue:mode,isExpanded:true,decoration:const InputDecoration(labelText:'Load calculation method'),items:[for(final s in ['Known total','Room schedule','Grouped totals','Import project'])DropdownMenuItem(value:s,child:Text(s=='Room schedule'?'Entire building / multiple rooms':s))],onChanged:(v){if(v!=null)setState((){mode=v;selected=[];clear();});}),
   if(mode=='Known total')...[
    DropdownButtonFormField<String>(initialValue:unit,isExpanded:true,items:const [DropdownMenuItem(value:'kW',child:Text('kW')),DropdownMenuItem(value:'kVA',child:Text('kVA'))],onChanged:(v){if(v!=null)setState((){unit=v;fields['total']!.clear();clear();});}),
    field('total','Known simultaneous demand',unit),
   ],
   if(mode=='Room schedule')...[const Text('Add every room and its appliances to calculate the entire building load.'),LoadScheduleEditor(rooms:rooms,onChanged:(v)=>setState((){rooms=v;clear();})),],
   if(mode=='Import project')ProjectLoadPicker(onChanged:(v)=>setState((){selected=v;clear();})),
   if(mode=='Grouped totals')...[
    field('lights','Lighting load','W'),field('sockets','Socket outlet count','No.'),field('socketW','Design watts per socket outlet','W'),
    const Text('Socket wattage is an editable allowance, not a code demand factor.'),
    field('ac','AC electrical input','kW'),field('heater','Water heater electrical input','kW'),field('other','Other electrical loads','kW'),
   ],
   DropdownButtonFormField<int>(initialValue:voltage,isExpanded:true,decoration:const InputDecoration(labelText:'Supply'),items:const [DropdownMenuItem(value:230,child:Text('230 V single phase',overflow:TextOverflow.ellipsis)),DropdownMenuItem(value:400,child:Text('400 V balanced three phase',overflow:TextOverflow.ellipsis))],onChanged:(v){if(v!=null)setState((){voltage=v;clear();});}),
   field('pf','Power factor','0–1'),
   ElevatedButton.icon(onPressed:calculate,icon:const Icon(Icons.calculate),label:const Text('Calculate')),
   if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
   if(r!=null)...[
    ResultCard(title:'Load Summary',rows:[if(inputs['connectedKw'] is num)ResultRow('Total connected load','${(inputs['connectedKw'] as num).toStringAsFixed(3)} kW'),ResultRow('Total simultaneous load','${r.totalLoadKw.toStringAsFixed(3)} kW'),ResultRow('Apparent power','${r.totalLoadKva.toStringAsFixed(3)} kVA'),ResultRow('Design current','${r.currentAmps.toStringAsFixed(2)} A')],note:'Use actual combined power factor and balanced phase loading. Continue with feeder/circuit conditions or save the load alone.'),
    AutomaticCableForm(key:ValueKey(r),embedded:true,initialCurrent:r.currentAmps,initialVoltage:voltage,initialPf:read('pf'),loadInputs:inputs,loadOutputs:outputs),
    OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:'electrical',inputData:inputs,outputData:{...outputs,'selectionStatus':'Load only; cable selection not completed'}),child:const Text('Save load only for generator or feeder design')),
   ],
  ])));
 }
}
