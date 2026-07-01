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
      version: 1,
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
      },
    );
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
    await db.delete('calculations', where: 'project_id = ?', whereArgs: [id]);
    await db.delete('projects', where: 'id = ?', whereArgs: [id]);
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
