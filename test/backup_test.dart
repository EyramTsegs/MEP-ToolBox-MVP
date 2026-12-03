import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/models/models.dart';
import 'package:mep_toolbox/models/backup.dart';
Map<String,dynamic> sample()=>{'format':'ikanos-mep-backup','version':1,'projects':[Project(id:'p',name:'Site',type:'residential',createdAt:DateTime.utc(2026),client:'Client').toMap()],
 'calculations':[CalculationRecord(id:'c',projectId:'p',type:'ac',inputJson:'{}',outputJson:'{}',createdAt:DateTime.utc(2026),room:'Bedroom').toMap()],
 'estimates':[],'prices':[]};
void main(){
 test('project details survive backup',(){final b=BackupData.parse(jsonEncode(sample()));expect(b.projects.single.client,'Client');expect(b.calculations.single.room,'Bedroom');});
 test('reject unsupported version',(){final m=sample()..['version']=2;expect(()=>BackupData.parse(jsonEncode(m)),throwsFormatException);});
 test('reject orphan calculation',(){final m=sample()..['projects']=[];expect(()=>BackupData.parse(jsonEncode(m)),throwsFormatException);});
 test('reject duplicate project IDs',(){final m=sample();(m['projects'] as List).add((m['projects'] as List).first);expect(()=>BackupData.parse(jsonEncode(m)),throwsFormatException);});
 test('legacy project without metadata defaults safely',(){final p=Project.fromMap({'id':'p','name':'Site','type':'residential','created_at':'2026-01-01'});expect(p.location,'');});
}
