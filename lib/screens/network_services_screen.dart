import 'package:flutter/material.dart';
import '../utils/network_services.dart';
import 'shared_ahu_screen.dart';
import '../widgets/result_card.dart';
import '../widgets/save_dialog.dart';

class NetworkServicesScreen extends StatefulWidget{
 final bool drainage;
 const NetworkServicesScreen({super.key,required this.drainage});
 @override State<NetworkServicesScreen> createState()=>_NetworkServicesScreenState();
}
class _NetworkServicesScreenState extends State<NetworkServicesScreen>{
 final settings={'roughness':'0.011','fill':'50','minVelocity':'','maxVelocity':'','invert':'0','bores':'50,75,100,125,150,200,250,300,400,500,600'};
 final rows=<Map<String,String>>[];
 Map<String,dynamic>? result,inputs;
 String? error;
 bool get drain=>widget.drainage;
 String get title=>drain?'Gravity drainage network':'Multi-zone ventilation';
 void clear(){result=null;inputs=null;error=null;}
 double n(Map<String,String> m,String k){final v=double.tryParse(m[k]??'');if(v==null||!v.isFinite)throw ArgumentError('Enter a valid $k.');return v;}
 Widget field(Map<String,String> m,String k,String label,{bool numeric=true})=>Padding(padding:const EdgeInsets.only(bottom:8),child:TextFormField(key:ValueKey(k),initialValue:m[k],keyboardType:numeric?const TextInputType.numberWithOptions(decimal:true,signed:true):TextInputType.text,decoration:InputDecoration(labelText:label),onChanged:(v)=>setState((){m[k]=v;clear();})));
 Widget choice(Map<String,String> m,String k,String label,List<String> options)=>DropdownButtonFormField<String>(key:ValueKey(k),initialValue:m[k],isExpanded:true,decoration:InputDecoration(labelText:label),items:options.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v){if(v!=null)setState((){m[k]=v;if(k=='system'&&v=='Exhaust'&&m['method']=='People and area')m['method']='Known flow';clear();});});
 void add(){setState((){rows.add(drain?{'name':'Segment ${rows.length+1}','parent':rows.isEmpty?'0':'1','flow':'','length':'','slope':'','bore':''}:{'name':'Zone ${rows.length+1}','system':'Outdoor supply','method':'Known flow','people':'','area':'','height':'','perPerson':'','perArea':'','effectiveness':'1','ach':'','known':''});clear();});}
 void calculate(){setState(clear);try{
  Map<String,dynamic> r;
  if(drain){
   final seg=<DrainSegment>[];
   for(final m in rows){final parent=int.tryParse(m['parent']!);if(parent==null)throw ArgumentError('Enter a whole downstream segment number.');seg.add(DrainSegment(m['name']!,parent-1,n(m,'flow'),n(m,'length'),n(m,'slope'),n(m,'bore')));}
   final sizes=settings['bores']!.split(',').map((s)=>double.tryParse(s.trim())??double.nan).toList();
   r=drainageNetwork(seg,sizes,roughness:n(settings,'roughness'),maxFill:n(settings,'fill'),minVelocity:n(settings,'minVelocity'),maxVelocity:n(settings,'maxVelocity'),outletInvert:n(settings,'invert'));
  }else{
   r=zoneVentilation([for(final m in rows)VentZone(name:m['name']!,method:m['method']!,system:m['system']!,people:m['method']=='People and area'?n(m,'people'):0,area:m['method']!='Known flow'?n(m,'area'):0,height:m['method']=='Air changes'?n(m,'height'):0,perPerson:m['method']=='People and area'?n(m,'perPerson'):0,perArea:m['method']=='People and area'?n(m,'perArea'):0,effectiveness:m['method']=='People and area'?n(m,'effectiveness'):1,ach:m['method']=='Air changes'?n(m,'ach'):0,known:m['method']=='Known flow'?n(m,'known'):0)]);
  }
  setState((){result=r;inputs={if(drain)...settings,'rows':rows.map((m)=>Map<String,String>.from(m)).toList()};});
 }on ArgumentError catch(e){setState(()=>error=e.message.toString());}}
 String fmt(dynamic v)=>(v as num).toStringAsFixed(2);
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(title)),body:ListView(padding:const EdgeInsets.all(16),children:[
  if(drain)...[
   const Text('Enter segments from the outlet upstream. Downstream segment 0 denotes the outlet. Use local coincident discharge, not cumulative discharge. This sizes a gravity tree using actual internal diameters, entered slopes and uniform partial-flow Manning hydraulics; no surcharge, storm routing, venting or code fixture units. Junctions assume matching inverts.'),
   field(settings,'bores','Available actual internal bores (mm, comma-separated)',numeric:false),field(settings,'roughness','Manning roughness n'),field(settings,'fill','Maximum flow depth (% bore, up to 80)'),field(settings,'minVelocity','Minimum velocity at design flow (m/s)'),field(settings,'maxVelocity','Maximum velocity at design flow (m/s)'),field(settings,'invert','Outlet invert elevation (m)'),
  ]else const Text('Calculate separate outdoor supply and exhaust totals for independently supplied zones. Select each zone method and enter applicable project rates. This is not a shared recirculating AHU ventilation-efficiency calculation; makeup air and fan pressure must be evaluated separately.'),
  if(!drain)OutlinedButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SharedAhuScreen())),child:const Text('Shared recirculating air handler')),
  for(var i=0;i<rows.length;i++)Card(key:ObjectKey(rows[i]),child:Padding(padding:const EdgeInsets.all(12),child:Column(children:[
   Text(drain?'Segment ${i+1}':'Zone ${i+1}'),field(rows[i],'name','Name',numeric:false),
   if(drain)...[
    field(rows[i],'parent','Downstream segment number (0 = outlet)'),field(rows[i],'flow','Local design discharge (L/s)'),field(rows[i],'length','Length (m)'),field(rows[i],'slope','Slope (%)'),field(rows[i],'bore','Minimum permitted internal bore (mm)'),
   ]else...[
    choice(rows[i],'system','System',['Outdoor supply','Exhaust']),
    choice(rows[i],'method','Method',[if(rows[i]['system']=='Outdoor supply')'People and area','Air changes','Known flow']),
    if(rows[i]['method']=='People and area')...[field(rows[i],'people','Design occupants'),field(rows[i],'area','Floor area (m²)'),field(rows[i],'perPerson','Outdoor airflow per person (L/s)'),field(rows[i],'perArea','Outdoor airflow per area (L/s/m²)'),field(rows[i],'effectiveness','Distribution effectiveness')],
    if(rows[i]['method']=='Air changes')...[field(rows[i],'area','Floor area (m²)'),field(rows[i],'height','Height (m)'),field(rows[i],'ach','Air changes per hour')],
    if(rows[i]['method']=='Known flow')field(rows[i],'known','Design flow (L/s)'),
   ],
   if(!drain||i==rows.length-1)TextButton(onPressed:()=>setState((){rows.removeAt(i);clear();}),child:const Text('Remove')),
  ]))),
  OutlinedButton(onPressed:rows.length>=(drain?80:100)?null:add,child:Text(drain?'Add segment':'Add zone')),
  FilledButton(onPressed:calculate,child:const Text('Calculate')),
  if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
  if(result!=null)...[
   if(drain)...[
    ResultCard(title:'Drainage network',rows:[ResultRow('Outlet design flow','${fmt(result!['outletFlowLs'])} L/s')]),
    for(final s in result!['segments'] as List)ResultCard(title:s['name'] as String,rows:[for(final e in {'flowLs':'Discharge (L/s)','boreMm':'Selected internal bore (mm)','fillPercent':'Actual design filling (%)','velocityMps':'Actual velocity (m/s)','upstreamInvertM':'Upstream invert (m)','downstreamInvertM':'Downstream invert (m)'}.entries)ResultRow(e.value,fmt(s[e.key]))]),
   ]else...[
    ResultCard(title:'Ventilation totals',rows:[for(final e in {'outdoorSupplyM3h':'Outdoor supply (m³/h)','exhaustM3h':'Exhaust (m³/h)','netSupplyLs':'Supply minus exhaust (L/s)'}.entries)ResultRow(e.value,fmt(result![e.key]))]),
    for(final s in result!['zones'] as List)ResultCard(title:s['name'] as String,rows:[ResultRow('System',s['system'] as String),ResultRow('Flow (m³/h)',fmt(s['flowM3h']))]),
   ],
   OutlinedButton(onPressed:()=>showSaveCalculationDialog(context,calcType:title,inputData:inputs!,outputData:result!),child:const Text('Save to project')),
  ],
 ]));
}
