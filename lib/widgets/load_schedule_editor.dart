import 'package:flutter/material.dart';
import '../utils/load_schedule.dart';
import '../utils/space_catalog.dart';

class LoadScheduleEditor extends StatelessWidget{
 final List<LoadRoom> rooms;
 final ValueChanged<List<LoadRoom>> onChanged;
 final bool backupOnly,detailed;
 final List<String> circuitNames;
 final Map<String,String> circuitLabels;
 const LoadScheduleEditor({super.key,required this.rooms,required this.onChanged,this.backupOnly=false,this.detailed=false,this.circuitNames=const [],this.circuitLabels=const {}});
 int nextId()=>[0,...rooms.map((r)=>r.id),...rooms.expand((r)=>r.items.map((i)=>i.id))].reduce((a,b)=>a>b?a:b)+1;
 void updateRoom(LoadRoom r)=>onChanged(rooms.map((x)=>x.id==r.id?r:x).toList());
 void updateItem(LoadRoom r,LoadItem item)=>updateRoom(r.copy(items:r.items.map((i)=>i.id==item.id?item:i).toList()));
 String total(LoadRoom r){try{return '${r.demandKw(backupOnly:backupOnly).toStringAsFixed(3)} kW';}catch(_){return 'Complete room inputs';}}
 @override
 Widget build(BuildContext context){
  final roomNames=spaceCatalog.values.expand((v)=>v).toSet().toList()..sort();
  return Column(spacing:12,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Text(backupOnly?'Select equipment that requires backup power.':'Enter each circuit, room or load group.'),
   const Text('Reference wattages are editable planning examples. AC ratings must be electrical input, not cooling capacity. Demand percentages describe simultaneous operation, not daily hours.'),
   Row(children:[Expanded(child:Text('Room schedule',style:Theme.of(context).textTheme.titleMedium)),TextButton.icon(onPressed:()=>onChanged([...rooms,LoadRoom(nextId())]),icon:const Icon(Icons.add),label:const Text('Add room'))]),
   for(final r in rooms)Card(key:ValueKey(r.id),child:ExpansionTile(maintainState:true,initiallyExpanded:r==rooms.first,title:Text('${(rooms.indexOf(r)+1).toString().padLeft(2,'0')} · ${r.name.isEmpty?'Room':r.name}'),subtitle:Text(total(r)),children:[Padding(padding:const EdgeInsets.all(16),child:Column(spacing:12,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    DropdownButtonFormField<String>(key:ValueKey('room-menu-${r.id}-${roomNames.contains(r.name)?r.name:''}'),initialValue:roomNames.contains(r.name)?r.name:'',isExpanded:true,decoration:const InputDecoration(labelText:'Room / group type (optional shortcut)'),items:[const DropdownMenuItem(value:'',child:Text('Custom / enter name')),for(final n in roomNames)DropdownMenuItem(value:n,child:Text(n))],onChanged:(v){if(v!=null)updateRoom(r.copy(name:v));}),
    TextFormField(key:ValueKey('room-name-${r.id}-${roomNames.contains(r.name)?r.name:'custom'}'),initialValue:r.name,decoration:const InputDecoration(labelText:'Room / load group name'),onChanged:(v)=>updateRoom(r.copy(name:v))),
    if(detailed)...[TextFormField(key:ValueKey('building-${r.id}'),initialValue:r.building,decoration:const InputDecoration(labelText:'Building / block (optional)'),onChanged:(v)=>updateRoom(r.copy(building:v))),TextFormField(key:ValueKey('floor-${r.id}'),initialValue:r.floor,decoration:const InputDecoration(labelText:'Floor / level (optional)'),onChanged:(v)=>updateRoom(r.copy(floor:v)))],
    for(final item in r.items)Padding(key:ValueKey(item.id),padding:const EdgeInsets.only(top:12),child:Column(spacing:12,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
     DropdownButtonFormField<String>(key:ValueKey('kind-${item.id}-${item.kind}'),initialValue:item.kind,isExpanded:true,decoration:const InputDecoration(labelText:'Appliance / equipment'),items:[for(final n in applianceWatts.keys)DropdownMenuItem(value:n,child:Text(n,overflow:TextOverflow.ellipsis))],onChanged:(v){if(v!=null)updateItem(r,item.copy(kind:v,name:v=='Custom equipment'?'':v,watts:applianceWatts[v]==0?'':applianceWatts[v]!.toStringAsFixed(0)));}),
     if(item.kind=='Custom equipment')TextFormField(key:ValueKey('name-${item.id}'),initialValue:item.name,decoration:const InputDecoration(labelText:'Equipment name'),onChanged:(v)=>updateItem(r,item.copy(name:v))),
     TextFormField(key:ValueKey('quantity-${item.id}'),initialValue:item.quantity,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Quantity'),onChanged:(v)=>updateItem(r,item.copy(quantity:v))),
     TextFormField(key:ValueKey('watts-${item.id}-${item.kind}'),initialValue:item.watts,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Running electrical input per item (W)'),onChanged:(v)=>updateItem(r,item.copy(watts:v))),
     TextFormField(key:ValueKey('demand-${item.id}'),initialValue:item.simultaneous,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Simultaneous demand (%)'),onChanged:(v)=>updateItem(r,item.copy(simultaneous:v))),
     if(detailed)...[if(item.sourceRef.isNotEmpty)const Text('Imported from saved equipment design; values remain editable.'),DropdownButtonFormField<String>(key:ValueKey('connection-${item.id}-${item.connection}'),initialValue:item.connection,isExpanded:true,decoration:const InputDecoration(labelText:'Equipment supply'),items:const [DropdownMenuItem(value:'230V',child:Text('230 V single phase')),DropdownMenuItem(value:'400V3P',child:Text('400 V balanced three phase'))],onChanged:(v)=>updateItem(r,item.copy(connection:v??'230V'))),DropdownButtonFormField<String>(key:ValueKey('circuit-${item.id}-${item.circuit}'),initialValue:circuitNames.contains(item.circuit)?item.circuit:null,isExpanded:true,decoration:const InputDecoration(labelText:'Final circuit / DB assignment'),items:[for(final c in circuitNames)DropdownMenuItem(value:c,child:Text(circuitLabels[c]??c,overflow:TextOverflow.ellipsis))],onChanged:(v)=>updateItem(r,item.copy(circuit:v??''))),TextFormField(key:ValueKey('pf-${item.id}'),initialValue:item.powerFactor,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Actual input power factor (0–1)'),onChanged:(v)=>updateItem(r,item.copy(powerFactor:v))),TextFormField(key:ValueKey('starting-${item.id}'),initialValue:item.startingKva,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Additional simultaneous starting kVA per item (0 if none)'),onChanged:(v)=>updateItem(r,item.copy(startingKva:v)))],
     if(backupOnly||detailed)CheckboxListTile(contentPadding:EdgeInsets.zero,value:item.backup,title:const Text('Include in generator backup'),onChanged:(v)=>updateItem(r,item.copy(backup:v??false))),
     Align(alignment:Alignment.centerRight,child:TextButton(onPressed:()=>updateRoom(r.copy(items:r.items.where((i)=>i.id!=item.id).toList())),child:const Text('Remove equipment'))),
     const Divider(),
    ])),
    OutlinedButton(onPressed:()=>updateRoom(r.copy(items:[...r.items,LoadItem(id:nextId(),circuit:detailed&&circuitNames.length==1?circuitNames.first:'',powerFactor:detailed?'':'1')])),child:const Text('Add appliance / equipment')),
    Text('Room demand: ${total(r)}'),
    TextButton(onPressed:()=>onChanged(rooms.where((x)=>x.id!=r.id).toList()),child:const Text('Remove room')),
   ]))])),
   OutlinedButton(onPressed:()=>onChanged([...rooms,LoadRoom(nextId())]),child:const Text('Add room / load group')),
   const Text('Example equipment references: Champion and Honda generator wattage guides. Confirm the actual nameplate input and motor starting demand.'),
   const SelectableText(applianceSource),const SelectableText(applianceSource2),
  ]);
 }
}
