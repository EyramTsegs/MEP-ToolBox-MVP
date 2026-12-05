import 'package:flutter/material.dart';
import '../utils/equipment_selection.dart';
import '../widgets/result_card.dart';
import '../widgets/save_dialog.dart';

class AutomaticCableScreen extends StatefulWidget{
 final double? initialCurrent,initialPf;
 final int initialVoltage;
 const AutomaticCableScreen({super.key,this.initialCurrent,this.initialPf,this.initialVoltage=230});
 @override
 State<AutomaticCableScreen> createState()=>_AutomaticCableScreenState();
}
class _AutomaticCableScreenState extends State<AutomaticCableScreen>{
 late final Map<String,TextEditingController> fields;
 String method='B1';
 int voltage=230,temp=30,groups=1;
 Map<String,dynamic>? result,inputs;
 String? error;
 @override
 void initState(){super.initState();voltage=widget.initialVoltage;fields={
  'current':TextEditingController(text:widget.initialCurrent?.toString()??''),
  'length':TextEditingController(),
  'pf':TextEditingController(text:widget.initialPf?.toString()??''),
  'drop':TextEditingController(),'min':TextEditingController(),
  'fault':TextEditingController(),'breaking':TextEditingController(),'energy':TextEditingController(),
 };}
 @override
 void dispose(){for(final c in fields.values){c.dispose();}super.dispose();}
 void clear(){setState((){result=null;inputs=null;error=null;});}
 double read(String key)=>double.tryParse(fields[key]!.text.trim())??double.nan;
 double? optional(String key)=>fields[key]!.text.trim().isEmpty?null:read(key);
 void calculate(){
  clear();
  try{
   final r=selectCable(current:read('current'),length:read('length'),voltage:voltage,pf:read('pf'),method:method,temperature:temp,circuits:groups,dropLimit:read('drop'),minArea:read('min'),faultKa:optional('fault'),breakerKa:optional('breaking'),letThrough:optional('energy'));
   setState((){result=r;inputs={'material':'Copper','insulation':'PVC','method':method,'voltage':voltage,'temperatureC':temp,'groupedCircuits':groups,for(final e in fields.entries)e.key:e.value.text};});
  }on ArgumentError catch(e){setState(()=>error=e.message.toString());}
 }
 Widget field(String key,String label)=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextField(controller:fields[key],keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:label),onChanged:(_)=>clear()));
 Widget choice<T>(String label,T value,Map<T,String> options,ValueChanged<T> change)=>DropdownButtonFormField<T>(initialValue:value,isExpanded:true,decoration:InputDecoration(labelText:label),items:[for(final e in options.entries)DropdownMenuItem(value:e.key,child:Text(e.value))],onChanged:(v){if(v!=null){change(v);clear();}});
 @override
 Widget build(BuildContext context){
  final r=result;
  return Scaffold(appBar:AppBar(title:const Text('Automatic cable selection')),body:ListView(padding:const EdgeInsets.all(16),children:[
   const Text('Supported: copper PVC radial circuits, 2 or 3 loaded conductors, in air, up to 63 A. Not for buried cables, thermal insulation, ring circuits, parallel cables or significant neutral harmonics. Use the worst route conditions.'),
   field('current','Design current (A)'),field('length','One-way cable length (m)'),
   choice('Supply',voltage,{230:'230 V single phase',400:'400 V balanced three phase'},(v)=>voltage=v),
   field('pf','Lagging power factor (0–1)'),
   choice('Installation method',method,{'B1':'B1 – insulated singles in conduit','B2':'B2 – multicore in conduit','C':'C – clipped direct on wall'},(v)=>method=v),
   const Text('B1/B2: conduit on or in a non-insulating wall; grouped enclosed circuits. C: one layer on wall. Select only if actual arrangement matches.'),
   choice('Maximum ambient air temperature',temp,{for(final t in cableTemps.keys)t:'$t °C'},(v)=>temp=v),
   const Text('If between listed temperatures, choose the next higher value.'),
   choice('Grouped circuits (including this circuit)',groups,{for(final n in cableGroups)n:'$n circuits'},(v)=>groups=v),
   const Text('If between listed group counts, choose the next higher count. More than 9 circuits is outside this tool.'),
   field('drop','Permitted circuit voltage drop (%)'),field('min','Required minimum conductor area (mm²)'),
   const Text('Optional device-specific fault checks. Enter values for the proposed breaker and fault location.'),
   field('fault','Prospective fault current (kA)'),field('breaking','Device breaking capacity (kA)'),field('energy','Device let-through energy (A²s)'),
   FilledButton(onPressed:calculate,child:const Text('Select cable and breaker')),
   if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
   if(r!=null)...[
    ResultCard(title:'Preliminary conductor and breaker selection',isWarning:true,rows:[
     ResultRow('Cable','${r['areaMm2']} mm² Cu/PVC'),ResultRow('Trial breaker','${r['breakerA']} A'),
     ResultRow('Reference ampacity','${r['referenceA']} A'),ResultRow('Corrected ampacity','${(r['correctedA'] as double).toStringAsFixed(2)} A'),
     ResultRow('Temperature factor','${r['temperatureFactor']}'),ResultRow('Grouping factor','${r['groupFactor']}'),
     ResultRow('Voltage drop','${(r['dropPercent'] as double).toStringAsFixed(2)}%'),
     ResultRow('Breaking capacity',r['breakingCapacityChecked']==true?'Entered rating passes':'Not checked'),
     ResultRow('Thermal withstand',r['thermalChecked']==true?'Entered energy passes':'Not checked'),
    ],note:'Load/ampacity/steady-state drop checks passed. Trial breaker assumes applicable overload characteristic; verify actual device rating and let-through for this cable, disconnection time, earth loop/RCD, neutral and PE, local code and upstream drop. Not final installation approval.'),
    const Text(cableSource),const SelectableText(cableSourceUrl),const SelectableText(cableTwoSourceUrl),const SelectableText(cableGroupSourceUrl),const SelectableText(cableDropSourceUrl),
    OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:'Automatic cable selection',inputData:inputs!,outputData:r),child:const Text('Save to project')),
   ],
  ]));
 }
}
