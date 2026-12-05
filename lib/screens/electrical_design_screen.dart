import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/storage_service.dart';
import '../utils/cable_reference.dart';
import '../utils/equipment_selection.dart';
import '../utils/electrical_design.dart';
import '../utils/load_schedule.dart';
import '../utils/equipment_load_import.dart';
import '../widgets/load_schedule_editor.dart';
import '../widgets/result_card.dart';
import '../widgets/save_dialog.dart';

class ElectricalDesignScreen extends StatefulWidget{
 const ElectricalDesignScreen({super.key});
 @override State<ElectricalDesignScreen> createState()=>_ElectricalDesignScreenState();
}
Map<String,String> _routeDefaults({required bool feeder})=>{'length':'','drop':feeder?'1':'2','min':feeder?'4':'1.5','temperature':'30','groups':'1','method':'B1','material':'Copper','insulation':'PVC','terminals90':'false','other':'1','soil':'2.5','depth':'0.7','fault':'','breaking':'','energy':'','breaker':''};
class _ElectricalDesignScreenState extends State<ElectricalDesignScreen>{
 int voltage=400,boardId=2,circuitId=2,revision=0;
 bool sizeRoutes=false,loading=false;
 final settings={'spare':'25','pathDrop':'5'};
 Map<String,String> main=_routeDefaults(feeder:true);
 List<Map<String,String>> boards=[{'id':'DB1','name':'DB1',..._routeDefaults(feeder:true)}],circuits=[{'id':'C1','name':'Lighting','board':'DB1','phase':'Auto',..._routeDefaults(feeder:false)}];
 List<LoadRoom> rooms=[const LoadRoom(1)];
 Map<String,dynamic>? result,snapshot;
 String? error;
 void clear(){result=null;snapshot=null;error=null;}
 double n(Map<String,String> m,String key){final v=double.tryParse(m[key]??'');if(v==null||!v.isFinite)throw ArgumentError('Enter valid $key.');return v;}
 double? optional(Map<String,String> m,String key)=>m[key]?.trim().isNotEmpty==true?n(m,key):null;
 int whole(Map<String,String> m,String key){final v=int.tryParse(m[key]??'');if(v==null)throw ArgumentError('Enter a whole number for $key.');return v;}
 DesignRoute route(Map<String,String> m)=>DesignRoute(length:n(m,'length'),drop:n(m,'drop'),minArea:n(m,'min'),temperature:whole(m,'temperature'),groups:m['method']!.startsWith('D')?1:whole(m,'groups'),method:m['method']!,material:m['material']!,insulation:m['insulation']!,terminals90:m['terminals90']=='true',otherFactor:n(m,'other'),soil:m['method']!.startsWith('D')?n(m,'soil'):2.5,depth:m['method']!.startsWith('D')?n(m,'depth'):0.7,faultKa:optional(m,'fault'),breakingKa:optional(m,'breaking'),letThrough:optional(m,'energy'),breakerOverride:optional(m,'breaker'));
 Map<String,dynamic> raw()=>{'designVersion':1,'voltage':voltage,'sizeRoutes':sizeRoutes,'settings':Map<String,String>.from(settings),'main':Map<String,String>.from(main),'boards':boards.map((m)=>Map<String,String>.from(m)).toList(),'circuits':circuits.map((m)=>Map<String,String>.from(m)).toList(),'rooms':[for(final r in rooms){'id':r.id,'name':r.name,'building':r.building,'floor':r.floor,'items':[for(final i in r.items){'id':i.id,'kind':i.kind,'name':i.name,'quantity':i.quantity,'watts':i.watts,'simultaneous':i.simultaneous,'backup':i.backup,'circuit':i.circuit,'powerFactor':i.powerFactor,'startingKva':i.startingKva,'connection':i.connection,'sourceRef':i.sourceRef}]}]};
 Future<void> restore()async{
  setState(()=>loading=true);
  try{
   final all=await StorageService.instance.getAllCalculations(),projects=await StorageService.instance.getProjects();
   final records=all.where((r)=>r.type=='Room electrical design').toList();
   if(!mounted)return;
   final picked=await showDialog<CalculationRecord>(context:context,builder:(ctx)=>SimpleDialog(title:const Text('Open saved room electrical design'),children:[
    if(records.isEmpty)const Padding(padding:EdgeInsets.all(16),child:Text('No detailed electrical design records saved yet.')),
    for(final r in records)SimpleDialogOption(onPressed:()=>Navigator.pop(ctx,r),child:Text('${projects.where((p)=>p.id==r.projectId).map((p)=>p.name).firstOrNull??'Project'} — ${r.label.isEmpty?r.createdAt.toLocal().toString():r.label}')),
    SimpleDialogOption(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),
   ]));
   if(picked==null||!mounted)return;
   final d=jsonDecode(picked.inputJson) as Map<String,dynamic>;
   if(d['designVersion']!=1)throw ArgumentError('Unsupported saved design version.');
   final bs=(d['boards'] as List).map((m)=>Map<String,String>.from(m as Map)).toList(),cs=(d['circuits'] as List).map((m)=>Map<String,String>.from(m as Map)).toList();
   final rs=[for(final r in d['rooms'] as List)LoadRoom(r['id'] as int,name:r['name'] as String,building:r['building'] as String,floor:r['floor'] as String,items:[for(final i in r['items'] as List)LoadItem(id:i['id'] as int,kind:i['kind'] as String,name:i['name'] as String,quantity:i['quantity'] as String,watts:i['watts'] as String,simultaneous:i['simultaneous'] as String,backup:i['backup'] as bool,circuit:i['circuit'] as String,powerFactor:i['powerFactor'] as String,startingKva:i['startingKva'] as String,connection:i['connection'] as String? ?? '230V',sourceRef:i['sourceRef'] as String? ?? '')])];
   setState((){voltage=d['voltage'] as int;sizeRoutes=d['sizeRoutes'] as bool;settings.addAll(Map<String,String>.from(d['settings'] as Map));main=Map<String,String>.from(d['main'] as Map);boards=bs;circuits=cs;rooms=rs;boardId=1;while(boards.any((b)=>b['id']=='DB$boardId')){boardId++;}circuitId=1;while(circuits.any((c)=>c['id']=='C$circuitId')){circuitId++;}revision++;clear();});
  }catch(_){if(mounted)setState(()=>error='Unable to reopen detailed electrical schedule.');}
  finally{if(mounted)setState(()=>loading=false);}
 }
 Future<void> importEquipment()async{
  if(rooms.isEmpty||circuits.isEmpty){setState(()=>error='Add a room and a final circuit first.');return;}
  setState(()=>loading=true);
  try{
   final all=await StorageService.instance.getAllCalculations(),projects=await StorageService.instance.getProjects();
   final used=rooms.expand((r)=>r.items).map((i)=>i.sourceRef).toSet();
   final options=[for(final record in all)for(final item in equipmentLoads(record))if(!used.contains(item.ref))(record:record,item:item)];
   if(!mounted)return;
   final picked=await showDialog<int>(context:context,builder:(ctx)=>SimpleDialog(title:const Text('Import saved lighting or AC load'),children:[
    const Padding(padding:EdgeInsets.all(16),child:Text('Only records with established electrical input are shown. Select the correct project and room, and do not import overlapping revisions.')),
    if(options.isEmpty)const Padding(padding:EdgeInsets.all(16),child:Text('No new compatible equipment-zone records.')),
    for(var i=0;i<options.length;i++)SimpleDialogOption(onPressed:()=>Navigator.pop(ctx,i),child:Text('${projects.where((p)=>p.id==options[i].record.projectId).map((p)=>p.name).firstOrNull??'Project'} — ${options[i].item.name}: ${options[i].item.quantity} × ${options[i].item.wattsEach.toStringAsFixed(1)} W')),
    SimpleDialogOption(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),
   ]));
   if(picked==null||!mounted)return;
   final item=options[picked].item;
   var target=rooms.where((r)=>r.name.trim().toLowerCase()==item.room.trim().toLowerCase()).firstOrNull?.id??rooms.first.id;
   var circuit=circuits.first['id']!;
   final confirmed=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,refresh)=>AlertDialog(title:const Text('Assign imported equipment'),content:Column(mainAxisSize:MainAxisSize.min,children:[
    Text(item.name),
    DropdownButtonFormField<int>(initialValue:target,isExpanded:true,decoration:const InputDecoration(labelText:'Room'),items:[for(final r in rooms)DropdownMenuItem(value:r.id,child:Text([r.building,r.floor,r.name.isEmpty?'Room ${r.id}':r.name].where((v)=>v.isNotEmpty).join(' / '),overflow:TextOverflow.ellipsis))],onChanged:(v){if(v!=null)refresh(()=>target=v);}),
    DropdownButtonFormField<String>(initialValue:circuit,isExpanded:true,decoration:const InputDecoration(labelText:'Final circuit'),items:[for(final c in circuits)DropdownMenuItem(value:c['id']!,child:Text('${c['id']} — ${c['name']}',overflow:TextOverflow.ellipsis))],onChanged:(v){if(v!=null)refresh(()=>circuit=v);}),
    const Text('Confirm actual equipment supply, power factor and backup requirements after import.'),
   ]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Import'))])));
   if(confirmed!=true||!mounted)return;
   final next=[0,...rooms.map((r)=>r.id),...rooms.expand((r)=>r.items.map((i)=>i.id))].reduce((a,b)=>a>b?a:b)+1;
   setState((){rooms=rooms.map((r)=>r.id==target?r.copy(items:[...r.items,item.toItem(next,circuit)]):r).toList();clear();});
  }catch(_){if(mounted)setState(()=>error='Unable to import saved equipment loads.');}
  finally{if(mounted)setState(()=>loading=false);}
 }
 void calculate(){setState(clear);try{
  final r=roomElectricalDesign(rooms:rooms,circuits:[for(final c in circuits)DesignCircuit(c['id']!,c['name']!,c['board']!,c['phase']!,route:sizeRoutes?route(c):null)],boards:[for(final b in boards)DesignBoard(b['id']!,b['name']!,route:sizeRoutes?route(b):null)],voltage:voltage,sparePercent:n(settings,'spare'),maximumPathDrop:n(settings,'pathDrop'),mainRoute:sizeRoutes?route(main):null,sizeRoutes:sizeRoutes);
  setState((){result=r;snapshot=raw();});FocusScope.of(context).unfocus();
 }on ArgumentError catch(e){setState(()=>error=e.message.toString());}}
 Widget field(Map<String,String> m,String k,String label,{bool numeric=true})=>Padding(padding:const EdgeInsets.only(bottom:8),child:TextFormField(key:ValueKey(k=='temperature'?'temperature:${m['method']}':k),initialValue:m[k],keyboardType:numeric?const TextInputType.numberWithOptions(decimal:true):TextInputType.text,decoration:InputDecoration(labelText:label),onChanged:(v)=>setState((){m[k]=v;clear();})));
 Widget choice(Map<String,String> m,String k,String label,Map<String,String> options,{VoidCallback? after})=>DropdownButtonFormField<String>(key:ValueKey('$k:${m[k]}'),initialValue:options.containsKey(m[k])?m[k]:null,isExpanded:true,decoration:InputDecoration(labelText:label),items:[for(final e in options.entries)DropdownMenuItem(value:e.key,child:Text(e.value,overflow:TextOverflow.ellipsis))],onChanged:(v){if(v!=null)setState((){m[k]=v;after?.call();clear();});});
 Widget routeFields(Map<String,String> m)=>ExpansionTile(title:const Text('Cable route and installation'),children:[
  field(m,'length','One-way route length (m)'),choice(m,'material','Conductor',{'Copper':'Copper','Aluminium':'Aluminium'}),choice(m,'insulation','Insulation',{'PVC':'PVC','XLPE':'XLPE','EPR':'EPR'}),
  if(m['insulation']!='PVC')CheckboxListTile(value:m['terminals90']=='true',title:const Text('All terminations rated 90°C'),onChanged:(v)=>setState((){m['terminals90']=(v??false).toString();clear();})),
  choice(m,'method','Installation method',cableMethods,after:(){m['temperature']=m['method']!.startsWith('D')?'20':'30';}),
  field(m,'temperature','Design ambient / ground temperature (°C)'),
  if(m['method']!.startsWith('D'))...[field(m,'soil','Soil thermal resistivity (K·m/W)'),field(m,'depth','Burial depth (m)')]else choice(m,'groups','Grouped circuits',{for(final g in cableGroups)'$g':'$g'}),
  field(m,'min','Minimum permitted conductor area (mm²)'),field(m,'drop','Allocated route voltage drop (%)'),field(m,'other','Other verified correction factor (0–1)'),
  ExpansionTile(title:const Text('Optional verified protection inputs'),children:[field(m,'breaker','Custom protective-device rating (A)'),field(m,'fault','Prospective fault current (kA)'),field(m,'breaking','Device breaking capacity (kA)'),field(m,'energy','Device let-through energy (A²s)')]),
 ]);
 void addBoard(){setState((){while(boards.any((b)=>b['id']=='DB$boardId')){boardId++;}final id='DB${boardId++}';boards.add({'id':id,'name':id,..._routeDefaults(feeder:true)});clear();});}
 void addCircuit(){setState((){while(circuits.any((c)=>c['id']=='C$circuitId')){circuitId++;}final id='C${circuitId++}';circuits.add({'id':id,'name':id,'board':boards.first['id']!,'phase':'Auto',..._routeDefaults(feeder:false)});clear();});}
 String f(dynamic v)=>v is num?v.toStringAsFixed(2):'Outside example range';
 String phases(dynamic values)=>(values as List).asMap().entries.map((e)=>'L${e.key+1}: ${f(e.value)}').join(' · ');
 List<ResultRow> cableRows(dynamic data)=>data is Map?[ResultRow('Selected conductor','${data['areaMm2']} mm² ${data['material']} / ${data['insulation']}'),ResultRow('Trial breaker','${data['breakerA']} A'),ResultRow('Corrected ampacity','${f(data['correctedA'])} A'),ResultRow('Route drop screen','${f(data['routeDropScreenPercent'])}%'),ResultRow('Breaking capacity',data['breakingCapacityChecked']==true?'Entered rating passes':'Not checked'),ResultRow('Thermal withstand',data['thermalChecked']==true?'Entered energy passes':'Not checked')]:[];
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Room-by-room electrical design')),body:SingleChildScrollView(padding:const EdgeInsets.all(16),child:Column(key:ValueKey(revision),crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  const Text('One detailed room schedule supplies load totals, final circuits, distribution boards, incoming and outgoing feeders and generator backup duty. Main DB feeds one tier of sub-DBs; all DBs use the selected supply.'),
  OutlinedButton(onPressed:loading?null:restore,child:const Text('Reopen saved detailed design')),
  DropdownButtonFormField<int>(key:ValueKey(voltage),initialValue:voltage,isExpanded:true,decoration:const InputDecoration(labelText:'Building supply'),items:const [DropdownMenuItem(value:230,child:Text('230 V single phase')),DropdownMenuItem(value:400,child:Text('400/230 V three phase'))],onChanged:(v){if(v!=null)setState((){voltage=v;if(v==230){for(final c in circuits){c['phase']='Auto';}}clear();});}),
  field(settings,'spare','Spare DB ways (%)'),field(settings,'pathDrop','Maximum end-to-end voltage drop (%)'),
  SwitchListTile(value:sizeRoutes,title:const Text('Size all cables and DB feeders'),subtitle:const Text('Enter individual route conditions. Off = load and preliminary DB schedule only.'),onChanged:(v)=>setState((){sizeRoutes=v;clear();})),
  if(sizeRoutes)...[const Text('Cable results are preliminary. Enter verified correction factors and route limits. Neutral/harmonics, calculation of fault current, earth-fault disconnection, coordination and Ghana code checks are not included. Optional entered breaking capacity and let-through checks are available. Cumulative drop is a conservative impedance screen.'),routeFields(main)],
  const SizedBox(height:12),Text('1. Distribution boards',style:Theme.of(context).textTheme.titleLarge),
  for(final b in boards)Card(key:ObjectKey(b),child:Padding(padding:const EdgeInsets.all(16),child:Column(children:[
   field(b,'name','DB name / designation',numeric:false),if(sizeRoutes)routeFields(b),
   if(boards.length>1&&!circuits.any((c)=>c['board']==b['id']))TextButton(onPressed:()=>setState((){boards.remove(b);clear();}),child:const Text('Remove unused DB')),
  ]))),
  OutlinedButton(onPressed:boards.length>=30?null:addBoard,child:const Text('Add distribution board')),
  const SizedBox(height:12),Text('2. Final circuits',style:Theme.of(context).textTheme.titleLarge),
  for(final c in circuits)Card(key:ObjectKey(c),child:Padding(padding:const EdgeInsets.all(16),child:Column(children:[
   Text(c['id']!),field(c,'name','Circuit description',numeric:false),choice(c,'board','Distribution board',{for(final b in boards)b['id']!:b['name']!}),
   choice(c,'phase','Circuit supply / phase',{'Auto':'Automatic single phase','L1':'L1',if(voltage==400)...{'L2':'L2','L3':'L3','3P':'Balanced three phase'}}),
   if(sizeRoutes)routeFields(c),
   if(circuits.length>1&&!rooms.any((r)=>r.items.any((i)=>i.circuit==c['id'])))TextButton(onPressed:()=>setState((){circuits.remove(c);clear();}),child:const Text('Remove unused circuit')),
  ]))),
  OutlinedButton(onPressed:circuits.length>=120?null:addCircuit,child:const Text('Add final circuit')),
  const SizedBox(height:12),Text('3. Rooms and equipment',style:Theme.of(context).textTheme.titleLarge),
  OutlinedButton(onPressed:loading?null:importEquipment,child:const Text('Import lighting / AC equipment load')),
  LoadScheduleEditor(rooms:rooms,detailed:true,circuitNames:circuits.map((c)=>c['id']!).toList(),circuitLabels:{for(final c in circuits)c['id']!:'${c['id']} — ${c['name']} / ${boards.firstWhere((b)=>b['id']==c['board'])['name']}'},onChanged:(r)=>setState((){rooms=r;clear();})),
  FilledButton(onPressed:calculate,child:const Text('Calculate complete electrical schedule')),
  if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
  if(result!=null)...[
   ResultCard(title:'Building load',rows:[ResultRow('Connected load','${f(result!['connectedKw'])} kW / ${f(result!['connectedKva'])} kVA'),ResultRow('Simultaneous demand','${f(result!['totalLoadKw'])} kW / ${f(result!['totalLoadKva'])} kVA'),ResultRow('Phase demand currents (A)',phases(result!['phaseCurrentA'])),ResultRow('Highest phase demand','${f(result!['currentAmps'])} A'),ResultRow('Backup demand','${f(result!['backupKw'])} kW / ${f(result!['backupKva'])} kVA'),ResultRow('Backup phase-equivalent kVA',f(result!['backupPhaseEquivalentKva'])),ResultRow('Backup starting phase screen (kVA)',f(result!['backupStartingPhaseEquivalentKva']))],note:'Scalar apparent powers are summed conservatively. Automatic phase allocation is a planning heuristic. Generator starting additions are assumed simultaneous for selected backup equipment.'),
   for(final r in result!['rooms'] as List)ResultCard(title:[r['building'],r['floor'],r['room']].where((v)=>v.toString().isNotEmpty).join(' / '),rows:[ResultRow('Connected','${f(r['connectedKw'])} kW'),ResultRow('Demand','${f(r['demandKw'])} kW / ${f(r['demandKva'])} kVA'),ResultRow('Backup','${f(r['backupKw'])} kW'),for(final i in r['items'] as List)ResultRow('${i['equipment']} × ${i['quantity']} (${i['circuitId']})','${f(i['inputW'])} W each; PF ${f(i['powerFactor'])}; ${f(i['simultaneousPercent'])}% demand; ${f(i['demandKw'])} kW / ${f(i['demandKva'])} kVA${i['backup']==true?' · backup':''}')]),
   for(final c in result!['circuits'] as List)ResultCard(title:'${c['board']} / ${c['name']} — ${c['phase']}',isWarning:true,rows:[ResultRow('Rooms',(c['rooms'] as List).join(', ')),ResultRow('Connected circuit current','${f(c['designCurrentA'])} A'),ResultRow('Demand current','${f(c['demandCurrentA'])} A'),...cableRows(c['cable']),if(c['pathDropScreenPercent']!=null)ResultRow('End-to-end drop screen','${f(c['pathDropScreenPercent'])}% — ${c['pathDropPass']==true?'within entered limit':'exceeds entered limit'}')],note:'Final circuit sizing uses connected demand before room diversity. Confirm fault protection and circuit application.'),
   for(final b in result!['boards'] as List)ResultCard(title:b['name'] as String,rows:[ResultRow('Phase demand currents (A)',phases(b['phaseCurrentA'])),ResultRow('Occupied ways by phase',(b['usedWaysPerPhase'] as List).join(' / ')),ResultRow('Required ways per phase','${b['minimumWaysPerPhase']}'),ResultRow('Trial ways per phase','${b['trialWaysPerPhase']??'Outside example range'}'),ResultRow('Trial incomer','${f(b['trialIncomerA'])} A'),ResultRow('Minimum trial busbar','${f(b['trialBusbarMinimumA'])} A'),...cableRows(b['feeder'])],note:'Way counts represent outgoing pole positions, not enclosure DIN modules. Confirm device module widths, RCDs, surge protection, busbar and fault ratings.'),
   ResultCard(title:'Main distribution board',rows:[ResultRow('Phase current (A)',phases(result!['mainBoard']['phaseCurrentA'])),ResultRow('Outgoing DB feeders','${result!['mainBoard']['outgoingFeeders']}'),ResultRow('Minimum ways per phase','${result!['mainBoard']['minimumWaysPerPhase']}'),ResultRow('Trial ways per phase','${result!['mainBoard']['trialWaysPerPhase']??'Outside example range'}'),ResultRow('Trial incomer','${f(result!['mainBoard']['trialIncomerA'])} A'),...cableRows(result!['mainBoard']['cable'])],note:'Trial ratings only. Verify supply capacity, neutral loading, isolation, discrimination and assembly short-circuit withstand.'),
   if(sizeRoutes&&result!['pathDropPass']!=true)const Text('At least one complete route exceeds the entered drop limit. Revise route allowances and recalculate.'),
   OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:'Room electrical design',inputData:snapshot!,outputData:result!),child:const Text('Save entire detailed design to project')),
  ],
 ])));
}
