import 'package:flutter/material.dart';
import '../utils/load_schedule.dart';
import '../utils/space_catalog.dart';

class LoadScheduleEditor extends StatelessWidget{
 final List<LoadRoom> rooms;
 final ValueChanged<List<LoadRoom>> onChanged;
 final bool backupOnly;
 const LoadScheduleEditor({super.key,required this.rooms,required this.onChanged,this.backupOnly=false});
 int nextId()=>[0,...rooms.map((r)=>r.id),...rooms.expand((r)=>r.items.map((i)=>i.id))].reduce((a,b)=>a>b?a:b)+1;
 void updateRoom(LoadRoom r)=>onChanged(rooms.map((x)=>x.id==r.id?r:x).toList());
 void updateItem(LoadRoom r,LoadItem item)=>updateRoom(r.copy(items:r.items.map((i)=>i.id==item.id?item:i).toList()));
 String total(LoadRoom r){try{return '${r.demandKw(backupOnly:backupOnly).toStringAsFixed(3)} kW';}catch(_){return 'Complete room inputs';}}
 @override
 Widget build(BuildContext context){
  final roomNames=spaceCatalog.values.expand((v)=>v).toSet().toList()..sort();
  return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Text(backupOnly?'Select equipment that requires backup power.':'Enter each circuit, room or load group.'),
   const Text('Reference wattages are editable planning examples. AC ratings must be electrical input, not cooling capacity. Demand percentages describe simultaneous operation, not daily hours.'),
   for(final r in rooms)Card(key:ValueKey(r.id),child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    DropdownButtonFormField<String>(key:ValueKey('room-menu-${r.id}-${roomNames.contains(r.name)?r.name:''}'),initialValue:roomNames.contains(r.name)?r.name:'',isExpanded:true,decoration:const InputDecoration(labelText:'Room / group type (optional shortcut)'),items:[const DropdownMenuItem(value:'',child:Text('Custom / enter name')),for(final n in roomNames)DropdownMenuItem(value:n,child:Text(n))],onChanged:(v){if(v!=null)updateRoom(r.copy(name:v));}),
    TextFormField(key:ValueKey('room-name-${r.id}-${roomNames.contains(r.name)?r.name:'custom'}'),initialValue:r.name,decoration:const InputDecoration(labelText:'Room / load group name'),onChanged:(v)=>updateRoom(r.copy(name:v))),
    for(final item in r.items)Padding(key:ValueKey(item.id),padding:const EdgeInsets.only(top:12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
     DropdownButtonFormField<String>(key:ValueKey('kind-${item.id}-${item.kind}'),initialValue:item.kind,isExpanded:true,decoration:const InputDecoration(labelText:'Appliance / equipment'),items:[for(final n in applianceWatts.keys)DropdownMenuItem(value:n,child:Text(n,overflow:TextOverflow.ellipsis))],onChanged:(v){if(v!=null)updateItem(r,item.copy(kind:v,name:v=='Custom equipment'?'':v,watts:applianceWatts[v]==0?'':applianceWatts[v]!.toStringAsFixed(0)));}),
     if(item.kind=='Custom equipment')TextFormField(key:ValueKey('name-${item.id}'),initialValue:item.name,decoration:const InputDecoration(labelText:'Equipment name'),onChanged:(v)=>updateItem(r,item.copy(name:v))),
     TextFormField(key:ValueKey('quantity-${item.id}'),initialValue:item.quantity,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Quantity'),onChanged:(v)=>updateItem(r,item.copy(quantity:v))),
     TextFormField(key:ValueKey('watts-${item.id}-${item.kind}'),initialValue:item.watts,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Running electrical input per item (W)'),onChanged:(v)=>updateItem(r,item.copy(watts:v))),
     TextFormField(key:ValueKey('demand-${item.id}'),initialValue:item.simultaneous,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Simultaneous demand (%)'),onChanged:(v)=>updateItem(r,item.copy(simultaneous:v))),
     if(backupOnly)CheckboxListTile(contentPadding:EdgeInsets.zero,value:item.backup,title:const Text('Include in generator backup'),onChanged:(v)=>updateItem(r,item.copy(backup:v??false))),
     Align(alignment:Alignment.centerRight,child:TextButton(onPressed:()=>updateRoom(r.copy(items:r.items.where((i)=>i.id!=item.id).toList())),child:const Text('Remove equipment'))),
     const Divider(),
    ])),
    OutlinedButton(onPressed:()=>updateRoom(r.copy(items:[...r.items,LoadItem(id:nextId())])),child:const Text('Add appliance / equipment')),
    Text('Room demand: ${total(r)}'),
    TextButton(onPressed:()=>onChanged(rooms.where((x)=>x.id!=r.id).toList()),child:const Text('Remove room')),
   ]))),
   OutlinedButton(onPressed:()=>onChanged([...rooms,LoadRoom(nextId())]),child:const Text('Add room / load group')),
   const Text('Example equipment references: Champion and Honda generator wattage guides. Confirm the actual nameplate input and motor starting demand.'),
   const SelectableText(applianceSource),const SelectableText(applianceSource2),
  ]);
 }
}
