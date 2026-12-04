import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/storage_service.dart';
import '../widgets/result_card.dart';

/// Aggregates explicitly saved room calculations, without assuming diversity.
class BuildingSummaryScreen extends StatefulWidget {
 const BuildingSummaryScreen({super.key});
 @override
 State<BuildingSummaryScreen> createState()=>_BuildingSummaryScreenState();
}
class _BuildingSummaryScreenState extends State<BuildingSummaryScreen>{
 List<Project> projects=[];
 Project? project;
 List<CalculationRecord> records=[];
 final selected=<String>{};
 bool busy=true;
 String? error;
 @override
 void initState(){super.initState();load();}
 Future<void> load() async {
  try{final p=await StorageService.instance.getProjects();
   if(!mounted)return;setState(()=>projects=p);
   if(p.isEmpty){setState(()=>busy=false);return;}await open(p.first);
  }catch(e){if(mounted)setState((){busy=false;error='Unable to load projects.';});}
 }
 Future<void> open(Project p) async {
  setState((){project=p;busy=true;selected.clear();records=[];error=null;});
  try{final list=await StorageService.instance.getCalculationsForProject(p.id);
   if(mounted&&project?.id==p.id)setState(()=>records=list);
  }catch(e){if(mounted)setState(()=>error='Unable to load calculations.');}
  finally{if(mounted)setState(()=>busy=false);}
 }
 double value(Map<String,dynamic> map,String key){final n=map[key];return n is num&&n.isFinite&&n>=0?n.toDouble():0;}
 @override
 Widget build(BuildContext context){
  double fittings=0,lightingW=0,acBtu=0,acUnits=0,electricalKw=0,waterL=0,fixtures=0,dailyWater=0;
  int unreadable=0;
  for(final record in records.where((r)=>selected.contains(r.id))){
   try{final o=jsonDecode(record.outputJson) as Map<String,dynamic>;
    switch(record.type){
     case 'lighting': fittings+=value(o,'fittingsRequired');lightingW+=value(o,'estimatedWattage');break;
     case 'ac': acBtu+=value(o,'coolingLoadBtu');acUnits+=value(o,'unitCount');break;
     case 'electrical': electricalKw+=value(o,'totalLoadKw');break;
     case 'Water storage':waterL+=value(o,'Usable storage (L)');dailyWater+=value(o,'Daily demand (L)');break;
     case 'plumbing':final i=jsonDecode(record.inputJson) as Map<String,dynamic>;final q=double.tryParse(i['quantity'].toString());if(q!=null&&q.isFinite&&q>=0)fixtures+=q;break;
    }
   }catch(e){unreadable++;}
  }
  return Scaffold(appBar:AppBar(title:const Text('Building MEP summary')),
   body:busy?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(16),children:[
    if(error!=null)Text(error!),
    if(projects.isEmpty)const Text('Create a project and save room calculations first.'),
    if(projects.isNotEmpty)DropdownButton<Project>(isExpanded:true,value:project,
      items:[for(final p in projects)DropdownMenuItem(value:p,child:Text(p.name))],
      onChanged:(p){if(p!=null)open(p);}),
    const Text('Select one current calculation per room and discipline. Do not select duplicate revisions, overlapping loads or repeated whole-building water totals.'),
    for(final r in records.where((r)=>['lighting','ac','electrical','Water storage','plumbing'].contains(r.type)))
     CheckboxListTile(value:selected.contains(r.id),title:Text(r.label.isEmpty?r.type:r.label),
      subtitle:Text([r.type,r.building,r.floor,r.room,r.createdAt.toLocal().toString()].where((s)=>s.isNotEmpty).join(' · ')),
      onChanged:(v)=>setState((){if(v==true){selected.add(r.id);}else{selected.remove(r.id);}})),
    ResultCard(title:'Selected calculation totals',rows:[
      ResultRow('Lighting fittings',fittings.toStringAsFixed(0)),
      ResultRow('Lighting connected power','${lightingW.toStringAsFixed(1)} W'),
      ResultRow('Cooling load','${acBtu.toStringAsFixed(0)} BTU/h'),
      ResultRow('Trial AC units',acUnits.toStringAsFixed(0)),
      ResultRow('Electrical loads (sum)','${electricalKw.toStringAsFixed(2)} kW'),
      ResultRow('Plumbing fixture count',fixtures.toStringAsFixed(0)),
      ResultRow('Daily water demand (sum)','${dailyWater.toStringAsFixed(0)} L/day'),
      ResultRow('Usable water storage (sum)','${waterL.toStringAsFixed(0)} L'),
      ResultRow('Selected records','${selected.length}'),
      ResultRow('Unreadable records','$unreadable'),
    ],note:'Preliminary arithmetic summary only. Electrical totals may overlap lighting and AC electrical loads; do not add them again. No diversity, coincident peak or pipe sizing inferred. Existing BOQ import remains separate.'),
   ]));
 }
}
