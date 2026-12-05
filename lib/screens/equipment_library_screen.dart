import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/equipment_record.dart';
import '../data/manufacturer_catalogue.dart';
import '../services/storage_service.dart';
import '../widgets/form_dialog.dart';

Future<EquipmentRecord?> chooseEquipment(BuildContext context,String kind) async {
 final records=[...manufacturerCatalogue,...await StorageService.instance.getEquipment()].where((r)=>r.kind==kind && (kind!='Water pump'||['motor','min','max','curve'].every((k)=>r.data[k]?.trim().isNotEmpty==true)) && (kind!='Fire pump'||['ratedFlow','ratedHead','driver','peakPower','listing','curve'].every((k)=>r.data[k]?.trim().isNotEmpty==true))).toList();
 if(!context.mounted)return null;
 return showDialog<EquipmentRecord>(context:context,builder:(ctx)=>SimpleDialog(title:Text('Select $kind'),children:[
  if(records.isEmpty)const Padding(padding:EdgeInsets.all(16),child:Text('No records. Add manufacturer data in Settings → Equipment reference library.')),
  for(final r in records)SimpleDialogOption(onPressed:()=>Navigator.pop(ctx,r),child:Text('${r.title} — ${r.revision}')),
  SimpleDialogOption(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),
 ]));
}

class EquipmentLibraryScreen extends StatefulWidget{
 const EquipmentLibraryScreen({super.key});
 @override State<EquipmentLibraryScreen> createState()=>_EquipmentLibraryScreenState();
}
class _EquipmentLibraryScreenState extends State<EquipmentLibraryScreen>{
 final store=StorageService.instance;
 List<EquipmentRecord> records=[];
 String category='All',query='';
 bool busy=true;
 String? error;
 @override void initState(){super.initState();load();}
 Future<void> load()async{try{final list=await store.getEquipment();if(mounted)setState((){records=[...manufacturerCatalogue,...list];busy=false;error=null;});}catch(e){if(mounted)setState((){busy=false;error='Unable to load equipment library.';});}}
 Future<void> edit([EquipmentRecord? old])async{
  var kind=old?.kind??'Water pump';
  final fields=[for(final v in [old?.manufacturer??'',old?.model??'',old?.source??'',old?.revision??'',old?.conditions??'',const JsonEncoder.withIndent('  ').convert(old?.data??<String,String>{})])TextEditingController(text:v)];
  String? issue;
  try{
   final record=await showFormDialog<EquipmentRecord>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,refresh)=>AlertDialog(title:Text(old==null?'Add equipment reference':'Edit equipment reference'),content:SingleChildScrollView(child:Column(spacing:12,mainAxisSize:MainAxisSize.min,children:[
    DropdownButtonFormField<String>(initialValue:kind,isExpanded:true,decoration:const InputDecoration(labelText:'Category'),items:EquipmentRecord.kinds.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>refresh(()=>kind=v!)),
    for(var i=0;i<fields.length;i++)TextField(controller:fields[i],maxLines:i==5?6:1,decoration:InputDecoration(labelText:['Manufacturer','Model','Datasheet source / URL','Revision or publication date','Conditions, speed, duty and units','Specifications (JSON object of text values)'][i])),
    const Text('Enter only actual published data. For water pumps use keys motor, min, max, curve (m³/h, head m, efficiency %, NPSHr m per row). For fire pumps use ratedFlow, ratedHead, driver, peakPower, listing, curve (m³/h, head m per row).'),
    if(issue!=null)Text(issue!),
   ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),FilledButton(onPressed:(){try{
    Navigator.pop(ctx,EquipmentRecord(id:old?.id??const Uuid().v4(),kind:kind,manufacturer:fields[0].text.trim(),model:fields[1].text.trim(),source:fields[2].text.trim(),revision:fields[3].text.trim(),conditions:fields[4].text.trim(),data:Map<String,String>.from(jsonDecode(fields[5].text) as Map)));
   }catch(e){refresh(()=>issue='Enter all source fields and a valid JSON object containing text values.');}},child:const Text('Save'))])));
   if(record!=null&&mounted){await store.saveEquipment(record);await load();}
  }catch(e){if(mounted)setState(()=>error='Unable to save equipment.');}
  finally{for(final c in fields){c.dispose();}}
 }
 Future<void> details(EquipmentRecord r)async{
  final copy=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text(r.title),content:SingleChildScrollView(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
   Text(r.conditions),const SizedBox(height:12),for(final e in r.data.entries)Text('${e.key}: ${e.value}'),
   const SizedBox(height:12),Text(r.revision),SelectableText(r.source),
  ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Close')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Copy to editable library'))]));
  if(copy==true&&mounted)await edit(r.withId(const Uuid().v4()));
 }
 Future<void> remove(EquipmentRecord r)async{
  final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Delete equipment reference?'),content:Text(r.title),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Delete'))]));
  if(yes==true&&mounted){try{await store.deleteEquipment(r.id);await load();}catch(e){if(mounted)setState(()=>error='Unable to delete equipment.');}}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Equipment reference library'),actions:[IconButton(onPressed:busy?null:()=>edit(),icon:const Icon(Icons.add),tooltip:'Add equipment')]),body:ListView(padding:const EdgeInsets.all(16),children:[
  const Text('Bundled manufacturer references and editable local records. Published ratings do not establish Ghanaian availability or installation approval.'),
  TextField(decoration:const InputDecoration(labelText:'Search manufacturer or model'),onChanged:(v)=>setState(()=>query=v.toLowerCase())),
  DropdownButtonFormField<String>(initialValue:category,isExpanded:true,items:['All',...EquipmentRecord.kinds].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>category=v!)),
  if(busy)const LinearProgressIndicator(),
  if(error!=null)Text(error!),
  for(final r in records.where((r)=>(category=='All'||r.kind==category)&&r.title.toLowerCase().contains(query)))Card(child:ListTile(title:Text(r.title),subtitle:Text('${r.kind} · ${r.id.startsWith('builtin:')?'Bundled reference':'Local record'}\n${r.revision}'),onTap:()=>r.id.startsWith('builtin:')?details(r):edit(r),trailing:r.id.startsWith('builtin:')?const Icon(Icons.chevron_right):IconButton(onPressed:()=>remove(r),icon:const Icon(Icons.delete_outline),tooltip:'Delete reference'))),
 ]));
}
