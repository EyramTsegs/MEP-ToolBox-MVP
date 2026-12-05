import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../utils/fire_network.dart';
import '../widgets/result_card.dart';
import '../widgets/save_dialog.dart';

Map<String,dynamic> _solveRequest(Map<String,dynamic> a)=>fireNetwork(nodes:a['nodes'] as List<FireNode>,links:a['links'] as List<FireLink>,supplyElevation:a['elevation'] as double,maxSupplyBar:a['pressure'] as double,maxVelocity:a['velocity'] as double,additionalLpm:a['additional'] as double,durationMin:a['duration'] as double,usablePercent:a['usable'] as double);

class FireNetworkScreen extends StatefulWidget{
 const FireNetworkScreen({super.key});
 @override State<FireNetworkScreen> createState()=>_FireNetworkScreenState();
}
class _FireNetworkScreenState extends State<FireNetworkScreen>{
 final settings={'basis':'','elevation':'0','pressure':'','velocity':'','additional':'0','duration':'','usable':''};
 final nodes=<Map<String,String>>[],pipes=<Map<String,String>>[];
 Map<String,dynamic>? result,inputs;
 String? error;
 bool solving=false;
 int revision=0;
 void clear(){result=null;inputs=null;error=null;revision++;}
 double n(Map<String,String> m,String k){final v=double.tryParse(m[k]??'');if(v==null||!v.isFinite)throw ArgumentError('Enter valid $k.');return v;}
 int index(Map<String,String> m,String k){final v=int.tryParse(m[k]??'');if(v==null)throw ArgumentError('Enter a whole node number.');return v;}
 Widget field(Map<String,String> m,String k,String label,{bool numeric=true})=>Padding(padding:const EdgeInsets.only(bottom:8),child:TextFormField(initialValue:m[k],keyboardType:numeric?const TextInputType.numberWithOptions(decimal:true,signed:true):TextInputType.text,decoration:InputDecoration(labelText:label),onChanged:(v)=>setState((){m[k]=v;clear();})));
 Future<void> calculate()async{setState((){clear();solving=true;});final token=revision;try{
  if(settings['basis']!.trim().isEmpty)throw ArgumentError('Identify the approved design basis and revision.');
  final request=<String,dynamic>{'nodes':[for(final m in nodes)FireNode(m['name']!,n(m,'elevation'),n(m,'k'),n(m,'flow'),n(m,'pressure'))],'links':[for(final m in pipes)FireLink(index(m,'from'),index(m,'to'),n(m,'length'),n(m,'bore'),n(m,'c'))],for(final k in ['elevation','pressure','velocity','additional','duration','usable'])k:n(settings,k)};
  final snapshot=<String,dynamic>{...settings,'nodes':nodes.map((m)=>Map<String,String>.from(m)).toList(),'pipes':pipes.map((m)=>Map<String,String>.from(m)).toList()};
  final r=await compute(_solveRequest,request);
  if(!mounted||token!=revision)return;
  setState((){result=r;inputs=snapshot;});
 }on ArgumentError catch(e){if(mounted&&token==revision)setState(()=>error=e.message.toString());}
 catch(e){if(mounted&&token==revision)setState(()=>error='Unable to solve the hydraulic network.');}
 finally{if(mounted)setState(()=>solving=false);}}
 String fmt(dynamic n)=>(n as num).toStringAsFixed(3);
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Fire hydraulic network')),body:ListView(padding:const EdgeInsets.all(16),children:[
  const Text('Steady-state branched or looped sprinkler network. Node 0 is the supply. Use actual internal bores, equivalent lengths including fittings and applicable Hazen-Williams C. Enter approved operating heads and their listed K factors. Does not establish hazard, design area, pipe rating, water supply curve or approval.'),
  field(settings,'basis','Approved design basis / edition',numeric:false),field(settings,'elevation','Supply elevation (m)'),field(settings,'pressure','Maximum trial inlet pressure (bar)'),field(settings,'velocity','Maximum pipe velocity (m/s)'),field(settings,'additional','Additional simultaneous flow at supply (L/min)'),field(settings,'duration','Approved duration (min)'),field(settings,'usable','Usable storage (%)'),
  for(var i=0;i<nodes.length;i++)Card(key:ObjectKey(nodes[i]),child:Padding(padding:const EdgeInsets.all(12),child:Column(children:[
   Text('Node ${i+1}'),field(nodes[i],'name','Node name',numeric:false),field(nodes[i],'elevation','Elevation (m)'),field(nodes[i],'k','Sprinkler K (L/min / √bar; 0 for junction)'),field(nodes[i],'flow','Required flow (L/min; 0 for junction)'),field(nodes[i],'pressure','Minimum pressure (bar)'),
   if(i==nodes.length-1&&pipes.isEmpty)TextButton(onPressed:()=>setState((){nodes.removeLast();clear();}),child:const Text('Remove last node')),
  ]))),
  OutlinedButton(onPressed:nodes.length>=40?null:()=>setState((){nodes.add({'name':'Node ${nodes.length+1}','elevation':'0','k':'','flow':'','pressure':''});clear();}),child:const Text('Add node')),
  for(var i=0;i<pipes.length;i++)Card(key:ObjectKey(pipes[i]),child:Padding(padding:const EdgeInsets.all(12),child:Column(children:[
   Text('Pipe ${i+1}'),field(pipes[i],'from','From node'),field(pipes[i],'to','To node'),field(pipes[i],'length','Equivalent pipe length (m)'),field(pipes[i],'bore','Actual internal bore (mm)'),field(pipes[i],'c','Hazen-Williams C'),
   TextButton(onPressed:()=>setState((){pipes.removeAt(i);clear();}),child:const Text('Remove pipe')),
  ]))),
  OutlinedButton(onPressed:pipes.length>=80?null:()=>setState((){pipes.add({'from':'0','to':'','length':'','bore':'','c':''});clear();}),child:const Text('Add pipe')),
  FilledButton(onPressed:solving?null:calculate,child:Text(solving?'Solving…':'Solve network')),
  if(solving)const LinearProgressIndicator(),
  if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
  if(result!=null)...[
   ResultCard(title:'Calculated inlet duty',isWarning:true,rows:[for(final e in {'inletBar':'Minimum trial inlet (bar)','sprinklerFlowLpm':'Sprinkler flow (L/min)','totalLpm':'Total with added supply demand (L/min)','grossStorageM3':'Gross storage (m³)','maxContinuityResidualLpm':'Maximum node imbalance (L/min)','maxEnergyResidualM':'Maximum energy residual (m)'}.entries)ResultRow(e.value,fmt(result![e.key]))],note:'Hydraulic solution only. Verify approved design area and actual water supply, additional-flow pressure, pipe rating, upstream losses and pump curve.'),
   for(final r in result!['nodes'] as List)ResultCard(title:r['name'] as String,rows:[ResultRow('Pressure (bar)',fmt(r['pressureBar'])),ResultRow('Discharge (L/min)',fmt(r['flowLpm']))]),
   for(final p in result!['pipes'] as List)ResultCard(title:'Pipe ${p['from']} → ${p['to']}',rows:[ResultRow('Signed flow (L/min)',fmt(p['flowLpm'])),ResultRow('Velocity (m/s)',fmt(p['velocityMps']))]),
   OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:'Fire hydraulic network',inputData:inputs!,outputData:result!),child:const Text('Save to project')),
  ],
 ]));
}
