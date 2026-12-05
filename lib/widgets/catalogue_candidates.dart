import 'package:flutter/material.dart';
import '../models/equipment_record.dart';
import '../data/manufacturer_catalogue.dart';
import '../services/storage_service.dart';

/// Does not automatically change the engineering result or certify a model.
class CatalogueCandidates extends StatefulWidget{
 final String title,note;
 final List<EquipmentRecord> Function(Iterable<EquipmentRecord>) matches;
 final EquipmentRecord? selected;
 final ValueChanged<EquipmentRecord?> onSelected;
 const CatalogueCandidates({super.key,required this.title,required this.note,required this.matches,required this.selected,required this.onSelected});
 @override State<CatalogueCandidates> createState()=>_CatalogueCandidatesState();
}
class _CatalogueCandidatesState extends State<CatalogueCandidates>{
 List<EquipmentRecord> local=[];
 bool unavailable=false;
 @override void initState(){super.initState();load();}
 Future<void> load()async{try{final r=await StorageService.instance.getEquipment();if(mounted)setState(()=>local=r);}catch(_){if(mounted)setState(()=>unavailable=true);}}
 @override Widget build(BuildContext context){
  final records=widget.matches([...manufacturerCatalogue,...local]);
  return Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Text(widget.title,style:Theme.of(context).textTheme.titleMedium),Text(widget.note),
   if(unavailable)const Text('Local references unavailable; bundled records remain available.'),
   if(records.isEmpty)const Text('No matching model in the available reference data. Retain the calculated duty and add a sourced model.'),
   if(widget.selected!=null)TextButton(onPressed:()=>widget.onSelected(null),child:const Text('Clear selected model')),
   for(final r in records)RadioListTile<String>(value:r.id,groupValue:widget.selected?.id,title:Text(r.title),subtitle:Text('${r.data.entries.map((e)=>'${e.key}: ${e.value}').join(' · ')}\n${r.conditions}'),onChanged:(_)=>widget.onSelected(r)),
   if(widget.selected!=null)...[Text(widget.selected!.revision),SelectableText(widget.selected!.source)],
  ])));
 }
}
