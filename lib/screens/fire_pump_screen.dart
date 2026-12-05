import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/storage_service.dart';
import '../utils/fire_pump_selection.dart';
import '../widgets/result_card.dart';
import '../widgets/save_dialog.dart';
import 'equipment_library_screen.dart';

class FirePumpScreen extends StatefulWidget{
 const FirePumpScreen({super.key});
 @override State<FirePumpScreen> createState()=>_FirePumpScreenState();
}
class _FirePumpScreenState extends State<FirePumpScreen>{
 final settings={'basis':'','flow':'','head':'','upstream':'','minSuction':'','maxSuction':'','maxDischarge':'','overload':'','overloadHead':'','churn':''};
 final models=<Map<String,String>>[];
 List<Map<String,dynamic>>? result;
 Map<String,dynamic>? inputs;
 String? error,sourceRecord;
 int formRevision=0;
 void clear(){result=null;inputs=null;error=null;}
 double n(String? s,String label){final v=double.tryParse(s??'');if(v==null||!v.isFinite)throw ArgumentError('Enter valid $label.');return v;}
 Widget field(Map<String,String> m,String k,String label,{bool numeric=true,int lines=1})=>Padding(padding:const EdgeInsets.only(bottom:8),child:TextFormField(key:ValueKey(k),initialValue:m[k],maxLines:lines,keyboardType:numeric?const TextInputType.numberWithOptions(decimal:true,signed:true):TextInputType.multiline,decoration:InputDecoration(labelText:label),onChanged:(v)=>setState((){m[k]=v;if(identical(m,settings)&&['flow','head'].contains(k))sourceRecord=null;clear();})));
 Future<void> loadModel()async{try{final r=await chooseEquipment(context,'Fire pump');if(r!=null&&mounted)setState((){models.add({'model':'${r.title} — ${r.conditions}','source':'${r.source} · ${r.revision}',for(final k in ['ratedFlow','ratedHead','driver','peakPower','listing','curve'])k:r.data[k]??''});clear();});}catch(e){if(mounted)setState(()=>error='Unable to load equipment reference.');}}
 Future<void> importDuty()async{
  try{
   final all=await StorageService.instance.getAllCalculations(),projects=await StorageService.instance.getProjects();
   final records=all.where((r)=>['Fire hydraulic network','Sprinkler line hydraulics'].contains(r.type)).toList();
   if(!mounted)return;
   final picked=await showDialog<CalculationRecord>(context:context,builder:(ctx)=>SimpleDialog(title:const Text('Import hydraulic duty'),children:[
    if(records.isEmpty)const Padding(padding:EdgeInsets.all(16),child:Text('Save a fire network calculation first.')),
    for(final r in records)SimpleDialogOption(onPressed:()=>Navigator.pop(ctx,r),child:Text('${projects.where((p)=>p.id==r.projectId).map((p)=>p.name).firstOrNull??'Project'} — ${r.label.isEmpty?r.type:r.label}')),
    SimpleDialogOption(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),
   ]));
   if(picked==null||!mounted)return;
   final o=jsonDecode(picked.outputJson) as Map<String,dynamic>;
   final flow=o['totalLpm'],head=o['supplyHeadM'];
   if(flow is! num||head is! num||!flow.isFinite||!head.isFinite||flow<=0||head<=0)throw ArgumentError('Invalid saved hydraulic duty.');
   setState((){settings['flow']=(flow*0.06).toStringAsFixed(6);settings['head']=head.toString();sourceRecord=picked.id;formRevision++;clear();});
  }catch(e){if(mounted)setState(()=>error='Unable to import valid hydraulic duty.');}
 }
 void calculate(){setState(clear);try{
  if(settings['basis']!.trim().isEmpty||models.isEmpty)throw ArgumentError('Enter approved selection criteria and at least one candidate.');
  final line=n(settings['head'],'required line head'),upstream=n(settings['upstream'],'upstream losses and elevation allowance'),minSuction=n(settings['minSuction'],'minimum suction head');
  final maxSuction=n(settings['maxSuction'],'maximum suction head');
  if(line<=0||upstream<0||maxSuction<minSuction)throw ArgumentError('Check system head and suction range.');
  final head=line+upstream-minSuction;
  final out=<Map<String,dynamic>>[];
  for(final m in models){
   final points=<FirePumpPoint>[];
   for(final row in m['curve']!.split('\n').where((s)=>s.trim().isNotEmpty)){
    final v=row.split(',');if(v.length!=2)throw ArgumentError('Each curve row requires flow and head.');
    points.add(FirePumpPoint(n(v[0],'curve flow'),n(v[1],'curve head')));
   }
   out.add(checkFirePump(FirePumpModel(m['model']!,m['source']!,m['listing']!,n(m['ratedFlow'],'rated flow'),n(m['ratedHead'],'rated head'),n(m['driver'],'driver power'),n(m['peakPower'],'manufacturer peak power'),points),designFlow:n(settings['flow'],'design flow'),requiredHead:head,overloadPercent:n(settings['overload'],'overload flow percent'),overloadHeadPercent:n(settings['overloadHead'],'minimum overload head percent'),maxChurnPercent:n(settings['churn'],'maximum shutoff head percent'),maxSuctionHead:maxSuction,maxDischargeHead:n(settings['maxDischarge'],'maximum discharge head')));
  }
  out.sort((a,b)=>(b['pass']==true?1:0).compareTo(a['pass']==true?1:0));
  setState((){result=out;inputs={...settings,'requiredPumpHeadM':head,'sourceCalculationId':sourceRecord,'models':models.map((m)=>Map<String,String>.from(m)).toList()};});
 }on ArgumentError catch(e){setState(()=>error=e.message.toString());}}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Fire pump selection')),body:ListView(padding:const EdgeInsets.all(16),children:[
  const Text('Compare actual listed centrifugal fire pump curves with entered approved duty limits. Supply all required criteria from the adopted standard and manufacturer. No automatic compliance or listing verification.'),
  OutlinedButton(onPressed:importDuty,child:const Text('Import saved hydraulic duty')),
  Column(key:ValueKey(formRevision),children:[
   field(settings,'basis','Approved standard / design basis and edition',numeric:false),field(settings,'flow','Required design flow (m³/h)'),field(settings,'head','Required pressure head at line inlet (m)'),field(settings,'upstream','Upstream losses + elevation allowance (m)'),field(settings,'minSuction','Minimum available suction total head (m)'),field(settings,'maxSuction','Maximum suction total head (m)'),field(settings,'maxDischarge','Maximum allowed pump discharge head (m)'),field(settings,'overload','Approved overload flow (% rated)'),field(settings,'overloadHead','Minimum overload head (% rated)'),field(settings,'churn','Maximum shutoff head (% rated)'),
  ]),
  for(var i=0;i<models.length;i++)Card(key:ObjectKey(models[i]),child:Padding(padding:const EdgeInsets.all(12),child:Column(children:[
   field(models[i],'model','Manufacturer model and speed',numeric:false),field(models[i],'source','Datasheet and revision',numeric:false),field(models[i],'listing','Listing / approval reference',numeric:false),field(models[i],'ratedFlow','Rated flow (m³/h)'),field(models[i],'ratedHead','Rated differential head (m)'),field(models[i],'driver','Available driver shaft power (kW)'),field(models[i],'peakPower','Manufacturer peak shaft power across full duty range (kW)'),field(models[i],'curve','Curve rows: m³/h, differential head m',numeric:false,lines:5),
   TextButton(onPressed:()=>setState((){models.removeAt(i);clear();}),child:const Text('Remove candidate')),
  ]))),
  OutlinedButton(onPressed:models.length>=20?null:()=>setState((){models.add({'model':'','source':'','listing':'','ratedFlow':'','ratedHead':'','driver':'','peakPower':'','curve':''});clear();}),child:const Text('Add candidate')),
  OutlinedButton(onPressed:models.length>=20?null:loadModel,child:const Text('Load fire pump from library')),
  FilledButton(onPressed:calculate,child:const Text('Compare fire pumps')),
  if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
  if(result!=null)...[
   Text(result!.any((r)=>r['pass']==true)?'Candidates meeting the entered numerical checks are shown first.':'No candidate passes all entered checks.'),
   for(final r in result!)ResultCard(title:r['model'] as String,isWarning:true,rows:[ResultRow('Numerical result',r['reason'] as String),for(final e in {'dutyHeadM':'Duty differential head (m)','ratedCurveHeadM':'Rated point head (m)','overloadHeadM':'Overload point head (m)','churnHeadM':'Shutoff head (m)','maxDischargeHeadM':'Max discharge head (m)','driverKw':'Driver rating (kW)'}.entries)ResultRow(e.value,r[e.key] is num?(r[e.key] as num).toStringAsFixed(2):'Outside curve'),ResultRow('Listing reference',r['listingReference'] as String)],note:'Verify actual listing, approved supply at rated and overload flows, NPSH/suction conditions, driver site derating, controller, power supply, valves, test arrangements and GNFS approval.'),
   OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:'Fire pump selection',inputData:inputs!,outputData:{'candidates':result!}),child:const Text('Save to project')),
  ],
 ]));
}
