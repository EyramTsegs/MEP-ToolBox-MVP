import 'dart:convert';
import 'models.dart';
import 'estimate.dart';
import 'equipment_record.dart';

/// Validates the complete backup before any database changes are made.
class BackupData {
 final List<Project> projects;
 final List<CalculationRecord> calculations;
 final Map<String,Estimate> estimates;
 final List<EstimateLine> prices;
 final List<EquipmentRecord> equipment;
 BackupData(this.projects,this.calculations,this.estimates,this.prices,[this.equipment=const []]);
 factory BackupData.parse(String raw) {
   if(raw.length>10000000) throw const FormatException('Backup too large.');
   final m=jsonDecode(raw) as Map<String,dynamic>;
   if(m['format']!='ikanos-mep-backup'||m['version']!=1)throw const FormatException('Unsupported backup format.');
   List<Map<String,dynamic>> rows(String key){
     final list=m[key] as List;
     if(list.length>10000)throw const FormatException('Too many records.');
     return list.map((v)=>Map<String,dynamic>.from(v as Map)).toList();
   }
   final projects=rows('projects').map(Project.fromMap).toList();
   final ids=<String>{};
   for(final p in projects){
     if(p.id.isEmpty||p.name.trim().isEmpty||!ids.add(p.id))throw const FormatException('Invalid or duplicate project.');
   }
   final calculations=rows('calculations').map(CalculationRecord.fromMap).toList();
   final calcIds=<String>{};
   for(final c in calculations){
     if(c.id.isEmpty||c.type.trim().isEmpty||!calcIds.add(c.id)||!ids.contains(c.projectId))throw const FormatException('Invalid calculation.');
     if(jsonDecode(c.inputJson) is! Map || jsonDecode(c.outputJson) is! Map)throw const FormatException('Invalid calculation data.');
   }
   final estimates=<String,Estimate>{};
   for(final row in rows('estimates')){
     final id=row['project_id'] as String;
     if(!ids.contains(id)||estimates.containsKey(id))throw const FormatException('Invalid estimate.');
     estimates[id]=Estimate.fromJson(Map<String,dynamic>.from(row['estimate'] as Map));
   }
   final prices=rows('prices').map(EstimateLine.fromJson).toList();
   final equipment=m.containsKey('equipment')?rows('equipment').map(EquipmentRecord.fromJson).toList():<EquipmentRecord>[];
   final equipmentIds=<String>{};
   for(final e in equipment){if(!equipmentIds.add(e.id))throw const FormatException('Duplicate equipment record.');}
   return BackupData(projects,calculations,estimates,prices,equipment);
 }
}
