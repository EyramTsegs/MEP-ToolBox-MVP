import 'dart:convert';

/// Offline reference data supplied by the engineer, never an approval claim.
class EquipmentRecord {
 static const kinds=['Water pump','Fire pump','Generator','Air conditioner','Transformer','UPS','Fan','Luminaire','Circuit breaker','Cable','Pipe','Other'];
 final String id,kind,manufacturer,model,source,revision,conditions;
 final Map<String,String> data;
 EquipmentRecord({required this.id,required this.kind,required this.manufacturer,required this.model,required this.source,required this.revision,required this.conditions,required Map<String,String> data}):data=Map.unmodifiable(data){
  if(!kinds.contains(kind)||[id,manufacturer,model,source,revision,conditions].any((s)=>s.trim().isEmpty||s.length>2000)||data.isEmpty||data.length>100||data.entries.any((e)=>e.key.trim().isEmpty||e.key.length>100||e.value.length>50000)||jsonEncode(data).length>100000)throw ArgumentError('Enter a complete, sourced equipment record and valid specifications.');
 }
 String get title=>'$manufacturer $model';
 Map<String,dynamic> toJson()=>{'id':id,'kind':kind,'manufacturer':manufacturer,'model':model,'source':source,'revision':revision,'conditions':conditions,'data':data};
 factory EquipmentRecord.fromJson(Map<String,dynamic> m)=>EquipmentRecord(id:m['id'] as String,kind:m['kind'] as String,manufacturer:m['manufacturer'] as String,model:m['model'] as String,source:m['source'] as String,revision:m['revision'] as String,conditions:m['conditions'] as String,data:Map<String,String>.from(m['data'] as Map));
 EquipmentRecord withId(String newId)=>EquipmentRecord(id:newId,kind:kind,manufacturer:manufacturer,model:model,source:source,revision:revision,conditions:conditions,data:data);
}
