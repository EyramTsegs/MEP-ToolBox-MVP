import 'package:uuid/uuid.dart';
import '../models/backup.dart';
import 'dart:convert';
import '../models/estimate.dart';
import '../models/equipment_record.dart';
import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/models.dart';

/// Local-only offline database. No backend / auth required for MVP.
/// Schema mirrors the intended cloud design (Users, Projects, Calculations)
/// but runs entirely on-device via SQLite for offline-first field use.
class StorageService {
  StorageService._internal():_factory=null,_path=null;
  /// Isolated database factory and path for integration tests.
  StorageService.withDatabaseFactory(DatabaseFactory factory,String path):_factory=factory,_path=path;
  final DatabaseFactory? _factory;
  final String? _path;
  static final StorageService instance = StorageService._internal();

  Database? _db;
  Future<Database>? _opening;

  Future<Database> get database async {
    if (_db != null) return _db!;
    try{return _db=await (_opening??=_initDb());}
    finally{_opening=null;}
  }

  Future<Database> _initDb() async {
    final factory=_factory??databaseFactory;
    final path=_path??join(await factory.getDatabasesPath(),'mep_toolbox.db');
    return factory.openDatabase(
      path,
      options:OpenDatabaseOptions(version: 4,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createEstimateTables(db);
        if (oldVersion < 3) await _upgradeProjects(db);
        if (oldVersion < 4) await _createEquipmentTable(db);
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE projects (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            type TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE calculations (
            id TEXT PRIMARY KEY,
            project_id TEXT NOT NULL,
            type TEXT NOT NULL,
            input_data TEXT NOT NULL,
            output_data TEXT NOT NULL,
            created_at TEXT NOT NULL,
            FOREIGN KEY (project_id) REFERENCES projects (id) ON DELETE CASCADE
          )
        ''');
        await _createEstimateTables(db);
        await _upgradeProjects(db);
        await _createEquipmentTable(db);
      },
    ));
  }

  Future<void> close() async {
    final db=_db??(await _opening);
    _db=null;_opening=null;
    await db?.close();
  }
  Future<void> _createEquipmentTable(Database db) async {
    await db.execute('CREATE TABLE IF NOT EXISTS equipment_library (id TEXT PRIMARY KEY, payload TEXT NOT NULL)');
  }
  Future<List<EquipmentRecord>> getEquipment() async {
    final db=await database;
    return (await db.query('equipment_library',orderBy:'id')).map((r)=>EquipmentRecord.fromJson(jsonDecode(r['payload'] as String) as Map<String,dynamic>)).toList();
  }
  Future<void> saveEquipment(EquipmentRecord record) async {
    final db=await database;
    await db.insert('equipment_library',{'id':record.id,'payload':jsonEncode(record.toJson())},conflictAlgorithm:ConflictAlgorithm.replace);
  }
  Future<void> deleteEquipment(String id) async {
    final db=await database;
    await db.delete('equipment_library',where:'id = ?',whereArgs:[id]);
  }
  Future<void> _upgradeProjects(Database db) async {
    for(final col in ['client','location','reference','notes']){
      await db.execute("ALTER TABLE projects ADD COLUMN $col TEXT NOT NULL DEFAULT ''");
    }
    for(final col in ['building','floor','room','label']){
      await db.execute("ALTER TABLE calculations ADD COLUMN $col TEXT NOT NULL DEFAULT ''");
    }
    await db.execute('CREATE TABLE app_settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
  }
  Future<Map<String,String>> getCompany() async {
    final db=await database;
    final rows=await db.query('app_settings');
    return {for(final row in rows) row['key'] as String:row['value'] as String};
  }
  Future<void> saveCompany(Map<String,String> values) async {
    final db=await database;
    await db.transaction((txn) async {
      for(final e in values.entries){
        await txn.insert('app_settings',{'key':e.key,'value':e.value},conflictAlgorithm:ConflictAlgorithm.replace);
      }
    });
  }
  Future<void> duplicateProject(Project source) async {
    final db=await database;
    await db.transaction((txn) async {
      final id=const Uuid().v4();
      await txn.insert('projects',{...source.toMap(),'id':id,'name':'${source.name} (copy)','created_at':DateTime.now().toIso8601String()});
      final calcIds=<String,String>{};
      for(final row in await txn.query('calculations',where:'project_id = ?',whereArgs:[source.id])){
        final newId=const Uuid().v4();calcIds[row['id'] as String]=newId;
        await txn.insert('calculations',{...row,'id':newId,'project_id':id});
      }
      for(final row in await txn.query('estimates',where:'project_id = ?',whereArgs:[source.id])){
        final e=Estimate.fromJson(jsonDecode(row['payload'] as String) as Map<String,dynamic>);
        await txn.insert('estimates',{...row,'project_id':id,'payload':jsonEncode(e.remapImportedCalculations(calcIds).toJson())});
      }
    });
  }
  Future<String> exportBackup() async {
    final db=await database;
    return db.transaction((txn) async => jsonEncode({
      'format':'ikanos-mep-backup','version':1,'exported_at':DateTime.now().toIso8601String(),
      'projects':await txn.query('projects'),'calculations':await txn.query('calculations'),
      'estimates':[for(final row in await txn.query('estimates')) {'project_id':row['project_id'],'estimate':jsonDecode(row['payload'] as String)}],
      'prices':[for(final row in await txn.query('price_library')) jsonDecode(row['payload'] as String)],
      'equipment':[for(final row in await txn.query('equipment_library')) jsonDecode(row['payload'] as String)]
    }));
  }
  /// Merge as independent copies; existing project data is never overwritten.
  Future<void> restoreBackup(BackupData data) async {
    final db=await database;
    await db.transaction((txn) async {
      final ids=<String,String>{};
      for(final p in data.projects){
        final id=const Uuid().v4();ids[p.id]=id;
        await txn.insert('projects',{...p.toMap(),'id':id,'name':'${p.name} (restored)'});
      }
      final calcIds=<String,String>{};
      for(final c in data.calculations){
        final newId=const Uuid().v4();calcIds[c.id]=newId;
        await txn.insert('calculations',{...c.toMap(),'id':newId,'project_id':ids[c.projectId]!});
      }
      for(final e in data.estimates.entries){
        await txn.insert('estimates',{'project_id':ids[e.key]!,'payload':jsonEncode(e.value.remapImportedCalculations(calcIds).toJson())});
      }
      for(final entry in data.equipment){
        final record=entry.withId(const Uuid().v4());
        await txn.insert('equipment_library',{'id':record.id,'payload':jsonEncode(record.toJson())});
      }
      for(final p in data.prices){
        await txn.insert('price_library',{'id':const Uuid().v4(),'payload':jsonEncode(p.toJson())});
      }
    });
  }
  Future<void> _createEstimateTables(Database db) async {
    await db.execute('CREATE TABLE estimates (project_id TEXT PRIMARY KEY, payload TEXT NOT NULL)');
    await db.execute('CREATE TABLE price_library (id TEXT PRIMARY KEY, payload TEXT NOT NULL)');
  }

  Future<Estimate?> getEstimate(String projectId) async {
    final db = await database;
    final rows = await db.query('estimates', where: 'project_id = ?', whereArgs: [projectId]);
    return rows.isEmpty ? null : Estimate.fromJson(jsonDecode(rows.first['payload'] as String) as Map<String,dynamic>);
  }
  Future<void> saveEstimate(String projectId, Estimate value) async {
    final db = await database;
    await db.insert('estimates', {'project_id':projectId,'payload':jsonEncode(value.toJson())}, conflictAlgorithm:ConflictAlgorithm.replace);
  }
  Future<List<MapEntry<String,EstimateLine>>> getPrices() async {
    final db = await database;
    final rows = await db.query('price_library',orderBy:'id');
    return rows.map((r)=>MapEntry(r['id'] as String,EstimateLine.fromJson(jsonDecode(r['payload'] as String) as Map<String,dynamic>))).toList();
  }
  Future<void> savePrice(String id, EstimateLine line) async {
    final db = await database;
    await db.insert('price_library',{'id':id,'payload':jsonEncode(line.toJson())},conflictAlgorithm:ConflictAlgorithm.replace);
  }
  Future<void> deletePrice(String id) async {
    final db=await database;
    await db.delete('price_library',where:'id = ?',whereArgs:[id]);
  }

  // ---------- Projects ----------

  Future<void> saveProject(Project project) async {
    final db = await database;
    await db.insert('projects', project.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Project>> getProjects() async {
    final db = await database;
    final rows = await db.query('projects', orderBy: 'created_at DESC');
    return rows.map((r) => Project.fromMap(r)).toList();
  }

  Future<void> deleteProject(String id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('estimates', where: 'project_id = ?', whereArgs: [id]);
      await txn.delete('calculations', where: 'project_id = ?', whereArgs: [id]);
      await txn.delete('projects', where: 'id = ?', whereArgs: [id]);
    });
  }

  // ---------- Calculations ----------

  Future<void> saveCalculation(CalculationRecord calc) async {
    final db = await database;
    await db.insert('calculations', calc.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<CalculationRecord>> getCalculationsForProject(String projectId) async {
    final db = await database;
    final rows = await db.query('calculations',
        where: 'project_id = ?', whereArgs: [projectId], orderBy: 'created_at DESC');
    return rows.map((r) => CalculationRecord.fromMap(r)).toList();
  }

  Future<List<CalculationRecord>> getAllCalculations() async {
    final db = await database;
    final rows = await db.query('calculations', orderBy: 'created_at DESC');
    return rows.map((r) => CalculationRecord.fromMap(r)).toList();
  }

  Future<void> deleteCalculation(String id) async {
    final db = await database;
    await db.delete('calculations', where: 'id = ?', whereArgs: [id]);
  }
}
