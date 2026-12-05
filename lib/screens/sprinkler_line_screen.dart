import 'package:flutter/material.dart';
import '../utils/fire_hydraulics.dart';
import '../widgets/result_card.dart';
import '../widgets/save_dialog.dart';

class SprinklerLineScreen extends StatefulWidget{
 const SprinklerLineScreen({super.key});
 @override State<SprinklerLineScreen> createState()=>_SprinklerLineScreenState();
}
class _SprinklerLineScreenState extends State<SprinklerLineScreen>{
 final settings={'standard':'','additional':'0','duration':'','usable':'','velocity':''};
 final heads=<Map<String,String>>[];
 Map<String,dynamic>? result,inputs;
 String? error;
 void clear(){result=null;inputs=null;error=null;}
 double n(Map<String,String> m,String k){final v=double.tryParse(m[k]??'');if(v==null||!v.isFinite)throw ArgumentError('Enter valid $k.');return v;}
 Widget field(Map<String,String> m,String k,String label,{bool numeric=true})=>Padding(padding:const EdgeInsets.only(bottom:8),child:TextFormField(initialValue:m[k],keyboardType:numeric?const TextInputType.numberWithOptions(decimal:true,signed:true):TextInputType.text,decoration:InputDecoration(labelText:label),onChanged:(v)=>setState((){m[k]=v;clear();})));
 void calculate(){setState(clear);try{
  if(settings['standard']!.trim().isEmpty)throw ArgumentError('Identify the approved design basis and edition.');
  final r=sprinklerLine(heads:[for(final h in heads)SprinklerNode(h['name']!,n(h,'k'),n(h,'flow'),n(h,'pressure'),n(h,'length'),n(h,'bore'),n(h,'rise'),n(h,'roughness'),n(h,'fittings'))],additionalLpm:n(settings,'additional'),durationMin:n(settings,'duration'),usablePercent:n(settings,'usable'),maxVelocity:n(settings,'velocity'));
  setState((){result=r;inputs={...settings,'heads':heads.map((h)=>Map<String,String>.from(h)).toList()};});
 }on ArgumentError catch(e){setState(()=>error=e.message.toString());}}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Sprinkler line hydraulics')),body:ListView(padding:const EdgeInsets.all(16),children:[
  const Text('Hydraulics for a single serial branch of simultaneously operating sprinklers. Enter heads in order from supply to remote end. Use approved minimum head flows, pressures, actual pipe bores and listed sprinkler K factors. Not a looped network or hazard classification tool.'),
  field(settings,'standard','Approved design basis / standard and edition',numeric:false),field(settings,'additional','Additional flow at supply (L/min)'),field(settings,'duration','Required duration (min)'),field(settings,'usable','Usable tank volume (%)'),field(settings,'velocity','Permitted pipe velocity (m/s)'),
  for(var i=0;i<heads.length;i++)Card(key:ObjectKey(heads[i]),child:Padding(padding:const EdgeInsets.all(12),child:Column(children:[
   Text('Head ${i+1}'),field(heads[i],'name','Head label',numeric:false),field(heads[i],'k','Listed K (L/min / √bar)'),field(heads[i],'flow','Required discharge (L/min)'),field(heads[i],'pressure','Minimum pressure (bar)'),field(heads[i],'length','Length from preceding node (m)'),field(heads[i],'bore','Actual internal bore (mm)'),field(heads[i],'rise','Rise from preceding node (m)'),field(heads[i],'roughness','Absolute roughness (mm)'),field(heads[i],'fittings','Sum of fitting K'),
   if(i==heads.length-1)TextButton(onPressed:()=>setState((){heads.removeLast();clear();}),child:const Text('Remove last head')),
  ]))),
  OutlinedButton(onPressed:heads.length>=80?null:()=>setState((){heads.add({'name':'S${heads.length+1}','k':'','flow':'','pressure':'','length':'','bore':'','rise':'0','roughness':'','fittings':'0'});clear();}),child:const Text('Add sprinkler')),
  FilledButton(onPressed:calculate,child:const Text('Calculate line hydraulics')),
  if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
  if(result!=null)...[
   ResultCard(title:'Calculated branch demand',isWarning:true,rows:[for(final e in {'sprinklerFlowLpm':'Sprinkler flow (L/min)','totalLpm':'Flow with additional supply demand (L/min)','supplyBar':'Required line inlet (bar)','supplyHeadM':'Equivalent line inlet head (m)','grossStorageM3':'Gross water storage (m³)'}.entries)ResultRow(e.value,(result![e.key] as num).toStringAsFixed(2))],note:'Line inlet duty only; add upstream system losses, verify additional flow pressure, supply curve, pipe pressure ratings, approved design area and all other branches. GNFS approval is required where applicable.'),
   for(final h in result!['heads'] as List)ResultCard(title:h['name'] as String,rows:[ResultRow('Pressure (bar)',(h['pressureBar'] as num).toStringAsFixed(3)),ResultRow('Discharge (L/min)',(h['dischargeLpm'] as num).toStringAsFixed(2)),ResultRow('Segment velocity (m/s)',(h['velocityMps'] as num).toStringAsFixed(2))]),
   OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:'Sprinkler line hydraulics',inputData:inputs!,outputData:result!),child:const Text('Save to project')),
  ],
 ]));
}
