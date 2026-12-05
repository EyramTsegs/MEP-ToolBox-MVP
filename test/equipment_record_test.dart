import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/models/equipment_record.dart';
import 'package:mep_toolbox/models/backup.dart';
void main(){
 final r=EquipmentRecord(id:'a',kind:'Water pump',manufacturer:'Synthetic',model:'Test',source:'Test fixture',revision:'1',conditions:'Water only',data:{'motor':'2'});
 test('equipment record round trip and copy preserves source',(){final copy=EquipmentRecord.fromJson(jsonDecode(jsonEncode(r.toJson())) as Map<String,dynamic>).withId('b');expect(copy.id,'b');expect(copy.source,r.source);expect(copy.data,r.data);});
 test('equipment backup preserves data; old backup remains valid',(){
  final b={'format':'ikanos-mep-backup','version':1,'projects':[],'calculations':[],'estimates':[],'prices':[]};
  expect(BackupData.parse(jsonEncode(b)).equipment,isEmpty);
  b['equipment']=[r.toJson()];
  expect(BackupData.parse(jsonEncode(b)).equipment.single.model,'Test');
 });
}
