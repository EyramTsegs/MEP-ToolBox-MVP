import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:mep_toolbox/services/storage_service.dart';
import 'package:mep_toolbox/models/models.dart';
import 'package:mep_toolbox/models/estimate.dart';
import 'package:mep_toolbox/models/equipment_record.dart';
import 'package:mep_toolbox/models/backup.dart';

void main(){
 sqfliteFfiInit();
 test('migrates version 3, preserves project data, and remaps BOQ history during copy and backup restore',()async{
  final dir=await Directory.systemTemp.createTemp('mep_sqlite_');
  final path='${dir.path}/test.db';
  final legacy=await databaseFactoryFfi.openDatabase(path,options:OpenDatabaseOptions(version:3,onCreate:(db,_)async{
   await db.execute("CREATE TABLE projects (id TEXT PRIMARY KEY,name TEXT NOT NULL,type TEXT NOT NULL,created_at TEXT NOT NULL,client TEXT NOT NULL DEFAULT '',location TEXT NOT NULL DEFAULT '',reference TEXT NOT NULL DEFAULT '',notes TEXT NOT NULL DEFAULT '')");
   await db.execute("CREATE TABLE calculations (id TEXT PRIMARY KEY,project_id TEXT NOT NULL,type TEXT NOT NULL,input_data TEXT NOT NULL,output_data TEXT NOT NULL,created_at TEXT NOT NULL,building TEXT NOT NULL DEFAULT '',floor TEXT NOT NULL DEFAULT '',room TEXT NOT NULL DEFAULT '',label TEXT NOT NULL DEFAULT '')");
   await db.execute('CREATE TABLE estimates (project_id TEXT PRIMARY KEY,payload TEXT NOT NULL)');
   await db.execute('CREATE TABLE price_library (id TEXT PRIMARY KEY,payload TEXT NOT NULL)');
   await db.execute('CREATE TABLE app_settings (key TEXT PRIMARY KEY,value TEXT NOT NULL)');
  }));
  final project=Project(id:'p',name:'Original',type:'residential',createdAt:DateTime.utc(2026));
  final calc=CalculationRecord(id:'c',projectId:'p',type:'electrical',inputJson:'{}',outputJson:'{"totalLoadKw":2}',createdAt:DateTime.utc(2026));
  await legacy.insert('projects',project.toMap());await legacy.insert('calculations',calc.toMap());await legacy.close();
  final store=StorageService.withDatabaseFactory(databaseFactoryFfi,path);
  try{
   expect((await store.getProjects()).single.name,'Original');
   expect((await store.getCalculationsForProject('p')).single.id,'c');
   expect(await store.getEquipment(),isEmpty);
   await store.saveEstimate('p',Estimate(lines:[EstimateLine('Cable','m',10,5,2)],importedCalculationIds:['c']));
   await store.saveEquipment(EquipmentRecord(id:'pump',kind:'Water pump',manufacturer:'Synthetic test',model:'A',source:'Test data',revision:'1',conditions:'Water',data:{'motor':'2'}));
   await store.duplicateProject(project);
   final copy=(await store.getProjects()).singleWhere((p)=>p.id!='p');
   final copied=(await store.getCalculationsForProject(copy.id)).single;
   expect((await store.getEstimate(copy.id))!.importedCalculationIds,{copied.id});
   expect((await store.getEstimate(copy.id))!.grandTotal,70);
   final backup=BackupData.parse(await store.exportBackup());
   expect(backup.equipment.single.model,'A');
   await store.restoreBackup(backup);
   final restored=(await store.getProjects()).singleWhere((p)=>p.name=='Original (restored)');
   final restoredCalc=(await store.getCalculationsForProject(restored.id)).single;
   expect((await store.getEstimate(restored.id))!.importedCalculationIds,{restoredCalc.id});
   expect(await store.getEquipment(),hasLength(2));
   await store.close();
   expect((await store.getProjects()).length,4);
   expect((await store.getCalculationsForProject('p')).single.id,'c');
  }finally{await store.close();await dir.delete(recursive:true);}
 });
}
