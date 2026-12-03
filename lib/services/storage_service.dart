import 'dart:convert';
import '../models/estimate.dart';
import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/models.dart';

/// Local-only offline database. No backend / auth required for MVP.
/// Schema mirrors the intended cloud design (Users, Projects, Calculations)
/// but runs entirely on-device via SQLite for offline-first field use.
class StorageService {
  StorageService._internal();
  static final StorageService instance = StorageService._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'mep_toolbox.db');
    return openDatabase(
      path,
      version: 2,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createEstimateTables(db);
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
      },
    );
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
