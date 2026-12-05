import 'package:flutter/material.dart';
import 'dart:convert';
import '../utils/detailed_generator.dart';
import 'electrical_design_screen.dart';
import '../models/models.dart';
import '../models/equipment_record.dart';
import '../utils/catalogue_matches.dart';
import '../widgets/catalogue_candidates.dart';
import '../utils/equipment_selection.dart';
import '../utils/load_schedule.dart';
import '../widgets/load_schedule_editor.dart';
import '../utils/project_loads.dart';
import '../widgets/project_load_picker.dart';
import 'dart:math' as math;
import '../widgets/result_card.dart';
import '../widgets/save_dialog.dart';

class GeneratorCapacityScreen extends StatefulWidget{
 const GeneratorCapacityScreen({super.key});
 @override
 State<GeneratorCapacityScreen> createState()=>_GeneratorCapacityScreenState();
}
class _GeneratorCapacityScreenState extends State<GeneratorCapacityScreen>{
 String mode='Known total',unit='kW',duty='prime';
 EquipmentRecord? selectedModel;
 final controls={for(final e in {'load':'','pf':'0.8','ratedPf':'0.8','loading':'80','reserve':'0','site':'1','start':''}.entries)e.key:TextEditingController(text:e.value)};
 List<LoadRoom> rooms=[];
 int voltage=230;
 List<CalculationRecord> selected=[];
 String? error;
 Map<String,dynamic>? result,inputs;
 @override
 void dispose(){for(final c in controls.values){c.dispose();}super.dispose();}
 void clear(){result=null;inputs=null;error=null;selectedModel=null;}
 double read(String k)=>double.tryParse(controls[k]!.text.trim())??double.nan;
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
    kw=selected.fold<double>(0,(sum,r)=>sum+(projectElectricalKw(r)??double.nan));
   }
   Map<String,dynamic>? detailed;
   if(mode=='Detailed project schedule'){
    if(selected.length!=1)throw ArgumentError('Select one saved detailed room electrical design.');
    detailed=jsonDecode(selected.single.outputJson) as Map<String,dynamic>;
    voltage=detailed['voltage'] as int;
    kw=(detailed['backupKw'] as num).toDouble();
   }
   final r=detailed!=null?sizeGeneratorFromDetailedDesign(detailed,ratedPf:read('ratedPf'),loadingPercent:read('loading'),reservePercent:read('reserve'),siteFactor:read('site'),extraStartingEquivalentKva:read('start')):sizeGenerator(runningKw:kw,loadPf:read('pf'),ratedPf:read('ratedPf'),loadingPercent:read('loading'),reservePercent:read('reserve'),siteFactor:read('site'),extraStartingKva:read('start'));
   final trial=r['trialKva'] as double?;
   r['nominalOutputCurrentA']=trial==null?null:trial*1000/(voltage*(voltage==400?math.sqrt(3):1));
   setState((){result=r;inputs={'mode':mode,'knownLoadUnit':unit,'runningKw':kw,'voltage':voltage,'manufacturerDuty':duty,for(final e in controls.entries)e.key:e.value.text,if(mode=='Room schedule')'rooms':rooms.map((r)=>r.toJson()).toList(),if(mode=='Detailed project schedule')'sourceDesignId':selected.single.id,if(mode=='Import project')'selectedLoads':selected.map((r)=>{'id':r.id,'label':r.label,'room':r.room,'kW':projectElectricalKw(r)}).toList()};});
  }on ArgumentError catch(e){setState(()=>error=e.message.toString());}catch(_){setState(()=>error='Invalid saved detailed load data.');}
 }
 Widget number(String key,String label)=>Padding(padding:const EdgeInsets.only(bottom:10),child:TextField(controller:controls[key],keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:label),onChanged:(_)=>setState(clear)));
 String fmt(dynamic n)=>n is num?n.toStringAsFixed(2):'Outside catalogue';
 @override
 Widget build(BuildContext context){
  final r=result;
  return Scaffold(appBar:AppBar(title:const Text('Generator capacity')),body:ListView(padding:const EdgeInsets.all(16),children:[
   OutlinedButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ElectricalDesignScreen())),child:const Text('Detailed room, circuit and DB design')),
   DropdownButtonFormField<String>(initialValue:mode,isExpanded:true,decoration:const InputDecoration(labelText:'Load calculation method'),items:[for(final s in ['Known total','Room schedule','Detailed project schedule','Import project'])DropdownMenuItem(value:s,child:Text(s=='Room schedule'?'Quick room list':s,overflow:TextOverflow.ellipsis))],onChanged:(v){if(v==null)return;setState((){mode=v;selected=[];clear();});}),
   if(mode=='Known total')...[
    DropdownButtonFormField<String>(initialValue:unit,isExpanded:true,items:const [DropdownMenuItem(value:'kW',child:Text('kW')),DropdownMenuItem(value:'kVA',child:Text('kVA'))],onChanged:(v){if(v!=null)setState((){unit=v;controls['load']!.clear();clear();});}),
    number('load','Total simultaneous running load ($unit)'),
   ],
   if(mode=='Room schedule')LoadScheduleEditor(rooms:rooms,backupOnly:true,onChanged:(v)=>setState((){rooms=v;clear();})),
   if(mode=='Detailed project schedule')ProjectLoadPicker(key:const ValueKey('detailed'),detailedOnly:true,onChanged:(v)=>setState((){selected=v;clear();})),
   if(mode=='Import project')ProjectLoadPicker(key:const ValueKey('legacy'),onChanged:(v)=>setState((){selected=v;clear();})),
   const SizedBox(height:10),
   if(mode!='Detailed project schedule')DropdownButtonFormField<int>(initialValue:voltage,isExpanded:true,decoration:const InputDecoration(labelText:'Generator supply'),items:const [DropdownMenuItem(value:230,child:Text('230 V single phase',overflow:TextOverflow.ellipsis)),DropdownMenuItem(value:400,child:Text('400 V balanced three phase',overflow:TextOverflow.ellipsis))],onChanged:(v){if(v!=null)setState((){voltage=v;clear();});}),
   DropdownButtonFormField<String>(initialValue:duty,isExpanded:true,decoration:const InputDecoration(labelText:'Manufacturer duty rating'),items:const [DropdownMenuItem(value:'prime',child:Text('Prime')),DropdownMenuItem(value:'standby',child:Text('Standby'))],onChanged:(v){if(v!=null)setState((){duty=v;clear();});}),
   if(mode!='Detailed project schedule')number('pf','Combined load power factor'),number('ratedPf','Generator rated power factor'),
   number('loading','Permitted continuous loading (%)'),number('reserve','Future load allowance (%)'),
   number('site','Manufacturer combined site derating factor (0–1)'),
   number('start',mode=='Detailed project schedule'?'Extra phase-equivalent starting allowance (kVA; 0 if none)':'Additional coincident starting load (kVA; enter 0 if none)'),
   const Text('Enter manufacturer site derating (altitude, temperature and duty); starting headroom is not a motor transient simulation.'),
   FilledButton(onPressed:calculate,child:const Text('Calculate generator capacity')),
   if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
   if(r!=null)...[
    ResultCard(title:'Generator capacity screening',isWarning:true,rows:[
     ResultRow('Running load','${fmt(r['runningKw'])} kW'),ResultRow('Design load','${fmt(r['designKw'])} kW'),
     if(r['backupPhaseEquivalentKva']!=null)...[ResultRow('Worst-phase equivalent backup kVA',fmt(r['backupPhaseEquivalentKva'])),ResultRow('Starting phase-equivalent kVA',fmt(r['backupStartingPhaseEquivalentKva']))],
     ResultRow('Continuous rating','${fmt(r['minimumContinuousKva'])} kVA'),ResultRow('Starting screen','${fmt(r['startingScreenKva'])} kVA'),
     ResultRow('Trial commercial rating',r['trialKva']==null?'Outside catalogue':'${fmt(r['trialKva'])} kVA'),
     ResultRow('Trial rated power',r['trialKw']==null?'Outside catalogue':'${fmt(r['trialKw'])} kW'),
     if(r['nominalOutputCurrentA']!=null)ResultRow('Nominal output current','${fmt(r['nominalOutputCurrentA'])} A'),
    ],note:'Illustrative commercial rating, not manufacturer selection. Confirm transient voltage/frequency dip, load steps, phase balance, harmonics, standby/prime duty, fuel and site rating.'),
    if(r['backupRooms'] is List)for(final room in r['backupRooms'] as List)ResultCard(title:[room['building'],room['floor'],room['room']].where((v)=>v!=null&&v.toString().isNotEmpty).join(' / '),rows:[ResultRow('Backup room demand','${fmt(room['backupKw'])} kW / ${fmt(room['backupKva'])} kVA'),ResultRow('Extra starting kVA',fmt(room['backupStartingExtraKva'])),for(final item in room['items'] as List)ResultRow('${item['equipment']} × ${item['quantity']} — ${item['phase']}','${fmt(item['demandKw'])} kW / ${fmt(item['demandKva'])} kVA')]),
    CatalogueCandidates(title:'Manufacturer nameplate candidates',note:'50 Hz ${duty} ratings. Matching kW and kVA only; verify the exact voltage/phase, site derating, permitted duty and transient response for the selected model.',matches:(records)=>generatorMatches(records,minimumKva:(r['minimumNominalKva'] as num).toDouble(),minimumKw:(r['designKw'] as num).toDouble()/(read('loading')/100*read('site')),duty:duty),selected:selectedModel,onSelected:(v)=>setState(()=>selectedModel=v)),
    OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:'Generator capacity',inputData:inputs!,outputData:{...r,if(selectedModel!=null)'manufacturerCandidate':selectedModel!.toJson(),if(selectedModel!=null)'manufacturerDuty':duty}),child:const Text('Save to project')),
   ],
  ]));
 }
}
