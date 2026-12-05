import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/storage_service.dart';
import '../utils/equipment_selection.dart';
import '../utils/load_schedule.dart';
import '../widgets/load_schedule_editor.dart';
import 'dart:math' as math;
import '../widgets/result_card.dart';
import '../widgets/save_dialog.dart';

class GeneratorCapacityScreen extends StatefulWidget{
 const GeneratorCapacityScreen({super.key});
 @override
 State<GeneratorCapacityScreen> createState()=>_GeneratorCapacityScreenState();
}
class _GeneratorCapacityScreenState extends State<GeneratorCapacityScreen>{
 String mode='Known total',unit='kW';
 final controls={for(final e in {'load':'','pf':'0.8','ratedPf':'0.8','loading':'80','reserve':'0','site':'1','start':''}.entries)e.key:TextEditingController(text:e.value)};
 List<LoadRoom> rooms=[];
 int voltage=230;
 List<Project> projects=[];
 List<CalculationRecord> records=[];
 Project? project;
 final selected=<String>{};
 bool busy=false;
 String? error;
 Map<String,dynamic>? result,inputs;
 @override
 void dispose(){for(final c in controls.values){c.dispose();}super.dispose();}
 void clear(){result=null;inputs=null;error=null;}
 double read(String k)=>double.tryParse(controls[k]!.text.trim())??double.nan;
 Future<void> loadProjects()async{
  setState(()=>busy=true);
  try{final p=await StorageService.instance.getProjects();if(mounted)setState(()=>projects=p);}
  catch(e){if(mounted)setState(()=>error='Unable to load projects.');}
  finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> open(Project p)async{
  setState((){project=p;records=[];selected.clear();busy=true;clear();});
  try{final list=await StorageService.instance.getCalculationsForProject(p.id);
   if(mounted&&project?.id==p.id)setState(()=>records=list.where((r)=>r.type=='electrical').toList());}
  catch(e){if(mounted)setState(()=>error='Unable to load saved electrical loads.');}
  finally{if(mounted)setState(()=>busy=false);}
 }
 double? savedKw(CalculationRecord r){
  try{final v=(jsonDecode(r.outputJson) as Map)['totalLoadKw'];if(v is num&&v.isFinite&&v>=0)return v.toDouble();}catch(_){}
  return null;
 }
 void calculate(){
  setState(clear);
  try{
   double kw=read('load');
   if(mode=='Known total'&&unit=='kVA')kw*=read('pf');
   if(mode=='Room schedule'){
    kw=scheduleTotals(rooms,backupOnly:true)['totalKw'] as double;
   }
   if(mode=='Import project'){
    if(selected.isEmpty)throw ArgumentError('Select saved electrical loads.');
    kw=records.where((r)=>selected.contains(r.id)).fold<double>(0,(sum,r)=>sum+(savedKw(r)??double.nan));
   }
   final r=sizeGenerator(runningKw:kw,loadPf:read('pf'),ratedPf:read('ratedPf'),loadingPercent:read('loading'),reservePercent:read('reserve'),siteFactor:read('site'),extraStartingKva:read('start'));
   final trial=r['trialKva'] as double?;
   r['nominalOutputCurrentA']=trial==null?null:trial*1000/(voltage*(voltage==400?math.sqrt(3):1));
   setState((){result=r;inputs={'mode':mode,'knownLoadUnit':unit,'runningKw':kw,'voltage':voltage,for(final e in controls.entries)e.key:e.value.text,if(mode=='Room schedule')'rooms':rooms.map((r)=>r.toJson()).toList(),if(mode=='Import project')'selectedLoads':records.where((r)=>selected.contains(r.id)).map((r)=>{'id':r.id,'label':r.label,'room':r.room,'kW':savedKw(r)}).toList()};});
  }on ArgumentError catch(e){setState(()=>error=e.message.toString());}
 }
 Widget number(String key,String label)=>Padding(padding:const EdgeInsets.only(bottom:10),child:TextField(controller:controls[key],keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:label),onChanged:(_)=>setState(clear)));
 String fmt(dynamic n)=>n is num?n.toStringAsFixed(2):'Outside catalogue';
 @override
 Widget build(BuildContext context){
  final r=result;
  return Scaffold(appBar:AppBar(title:const Text('Generator capacity')),body:ListView(padding:const EdgeInsets.all(16),children:[
   DropdownButtonFormField<String>(initialValue:mode,isExpanded:true,decoration:const InputDecoration(labelText:'Load calculation method'),items:[for(final s in ['Known total','Room schedule','Import project'])DropdownMenuItem(value:s,child:Text(s))],onChanged:(v){if(v==null)return;setState((){mode=v;clear();});if(v=='Import project')loadProjects();}),
   if(mode=='Known total')...[
    DropdownButtonFormField<String>(initialValue:unit,items:const [DropdownMenuItem(value:'kW',child:Text('kW')),DropdownMenuItem(value:'kVA',child:Text('kVA'))],onChanged:(v){if(v!=null)setState((){unit=v;controls['load']!.clear();clear();});}),
    number('load','Total simultaneous running load ($unit)'),
   ],
   if(mode=='Room schedule')LoadScheduleEditor(rooms:rooms,backupOnly:true,onChanged:(v)=>setState((){rooms=v;clear();})),
   if(mode=='Import project')...[
    const Text('Select only non-overlapping electrical records. Do not count room totals and a building total together.'),
    if(busy)const LinearProgressIndicator(),
    DropdownButton<Project>(isExpanded:true,value:projects.contains(project)?project:null,items:[for(final p in projects)DropdownMenuItem(value:p,child:Text(p.name))],onChanged:busy?null:(p){if(p!=null)open(p);}),
    if(projects.isEmpty&&!busy)const Text('No projects available.'),
    for(final c in records)CheckboxListTile(value:selected.contains(c.id),title:Text(c.label.isEmpty?c.type:c.label),subtitle:Text('${c.room} — ${fmt(savedKw(c))} kW'),onChanged:savedKw(c)==null?null:(v)=>setState((){if(v==true){selected.add(c.id);}else{selected.remove(c.id);}clear();})),
   ],
   const SizedBox(height:10),
   DropdownButtonFormField<int>(initialValue:voltage,decoration:const InputDecoration(labelText:'Generator supply'),items:const [DropdownMenuItem(value:230,child:Text('230 V single phase')),DropdownMenuItem(value:400,child:Text('400 V balanced three phase'))],onChanged:(v){if(v!=null)setState((){voltage=v;clear();});}),
   number('pf','Combined load power factor'),number('ratedPf','Generator rated power factor'),
   number('loading','Permitted continuous loading (%)'),number('reserve','Future load allowance (%)'),
   number('site','Manufacturer combined site derating factor (0–1)'),
   number('start','Additional coincident starting load (kVA; enter 0 if none)'),
   const Text('Enter manufacturer site derating (altitude, temperature and duty); starting headroom is not a motor transient simulation.'),
   FilledButton(onPressed:calculate,child:const Text('Calculate generator capacity')),
   if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
   if(r!=null)...[
    ResultCard(title:'Generator capacity screening',isWarning:true,rows:[
     ResultRow('Running load','${fmt(r['runningKw'])} kW'),ResultRow('Design load','${fmt(r['designKw'])} kW'),
     ResultRow('Continuous rating','${fmt(r['minimumContinuousKva'])} kVA'),ResultRow('Starting screen','${fmt(r['startingScreenKva'])} kVA'),
     ResultRow('Trial commercial rating',r['trialKva']==null?'Outside catalogue':'${fmt(r['trialKva'])} kVA'),
     ResultRow('Trial rated power',r['trialKw']==null?'Outside catalogue':'${fmt(r['trialKw'])} kW'),
     if(r['nominalOutputCurrentA']!=null)ResultRow('Nominal output current','${fmt(r['nominalOutputCurrentA'])} A'),
    ],note:'Illustrative commercial rating, not manufacturer selection. Confirm transient voltage/frequency dip, load steps, phase balance, harmonics, standby/prime duty, fuel and site rating.'),
    OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:'Generator capacity',inputData:inputs!,outputData:r),child:const Text('Save to project')),
   ],
  ]));
 }
}
