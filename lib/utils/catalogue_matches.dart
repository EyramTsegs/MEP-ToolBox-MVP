import '../models/equipment_record.dart';

double? equipmentNumber(EquipmentRecord r,String key){
 final n=double.tryParse(r.data[key]??'');
 return n!=null&&n.isFinite&&n>0?n:null;
}

/// Numerical nameplate screen only. All candidates still need the stated
/// product and installation conditions checked before procurement.
List<EquipmentRecord> generatorMatches(Iterable<EquipmentRecord> records,{required double minimumKva,required double minimumKw,required String duty}){
 if(!['prime','standby'].contains(duty)||!minimumKva.isFinite||minimumKva<=0||!minimumKw.isFinite||minimumKw<=0)return [];
 final result=records.where((r)=>r.kind=='Generator'&&equipmentNumber(r,'frequencyHz')==50&&(equipmentNumber(r,'${duty}Kva')??0)>=minimumKva&&(equipmentNumber(r,'${duty}Kw')??0)>=minimumKw).toList();
 result.sort((a,b)=>equipmentNumber(a,'${duty}Kva')!.compareTo(equipmentNumber(b,'${duty}Kva')!));
 return result;
}
List<EquipmentRecord> upsMatches(Iterable<EquipmentRecord> records,{required double minimumKva,required double minimumKw}){
 if(!minimumKva.isFinite||minimumKva<=0||!minimumKw.isFinite||minimumKw<=0)return [];
 final result=records.where((r)=>r.kind=='UPS'&&equipmentNumber(r,'voltage')==230&&(equipmentNumber(r,'ratedKva')??0)>=minimumKva&&(equipmentNumber(r,'ratedKw')??0)>=minimumKw).toList();
 result.sort((a,b)=>equipmentNumber(a,'ratedKva')!.compareTo(equipmentNumber(b,'ratedKva')!));
 return result;
}
List<EquipmentRecord> breakerMatches(Iterable<EquipmentRecord> records,{required double nominalA,required int voltage,required double? prospectiveKa}){
 if(voltage!=230||!nominalA.isFinite||nominalA<=0||prospectiveKa==null||!prospectiveKa.isFinite||prospectiveKa<=0)return [];
 return records.where((r)=>r.kind=='Circuit breaker'&&equipmentNumber(r,'ratedA')==nominalA&&equipmentNumber(r,'poles')==2&&(equipmentNumber(r,'icnKa')??0)>=prospectiveKa).toList();
}
