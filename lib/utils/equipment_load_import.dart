import 'dart:convert';
import '../models/models.dart';
import 'load_schedule.dart';

class EquipmentLoadImport{
 final String ref,name,room;
 final int quantity;
 final double wattsEach;
 const EquipmentLoadImport(this.ref,this.name,this.room,this.quantity,this.wattsEach);
 LoadItem toItem(int id,String circuit)=>LoadItem(id:id,name:name,quantity:quantity.toString(),watts:wattsEach.toStringAsPrecision(12),powerFactor:'',circuit:circuit,sourceRef:ref);
}

/// Only use actual luminaire input or explicitly established AC electrical
/// input. Do not mistake cooling capacity for electricity consumption.
List<EquipmentLoadImport> equipmentLoads(CalculationRecord record){
 if(!['lighting','ac'].contains(record.type))return [];
 try{
  final out=jsonDecode(record.outputJson) as Map<String,dynamic>;
  final zones=out['zones'] is List?out['zones'] as List:[out];
  final result=<EquipmentLoadImport>[];
  for(var i=0;i<zones.length;i++){
   final z=zones[i];if(z is! Map)continue;
   final q=z[record.type=='lighting'?'fittingsRequired':'unitCount'];
   if(q is! num||!q.isFinite||q<=0||q!=q.roundToDouble())continue;
   final power=record.type=='lighting'?z['wattsPerFitting']:z['electricalInputKw'];
   if(power is! num||!power.isFinite||power<=0)continue;
   final w=record.type=='lighting'?power.toDouble():power*1000/q;
   if(!w.isFinite||w<=0)continue;
   final room=(z['room']?.toString().trim().isNotEmpty==true?z['room']:record.room).toString();
   result.add(EquipmentLoadImport('${record.id}:$i',record.type=='lighting'?'Lighting fittings — $room':'AC electrical input — $room',room,q.toInt(),w));
  }
  return result;
 }catch(_){return [];}
}
