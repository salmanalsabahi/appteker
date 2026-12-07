import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'database_constants.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(DatabaseConstants.databaseName);
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: DatabaseConstants.schemaVersion,
      onCreate: _createDB,
      onConfigure: _onConfigure,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onConfigure(Database db) async {
    // Enable Foreign Keys for ON DELETE CASCADE to work
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Create Patients Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tablePatients} (
        ${DatabaseConstants.colId} TEXT PRIMARY KEY,
        ${DatabaseConstants.colFullName} TEXT NOT NULL,
        ${DatabaseConstants.colPhone} TEXT,
        ${DatabaseConstants.colGender} TEXT NOT NULL CHECK (${DatabaseConstants.colGender} IN ('male', 'female', 'other')),
        ${DatabaseConstants.colDateOfBirth} TEXT,
        ${DatabaseConstants.colAddress} TEXT,
        ${DatabaseConstants.colNotes} TEXT,
        ${DatabaseConstants.colCreatedAt} TEXT NOT NULL,
        ${DatabaseConstants.colUpdatedAt} TEXT NOT NULL
      )
    ''');

    // 2. Create TreatmentPlans Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableTreatmentPlans} (
        ${DatabaseConstants.colId} TEXT PRIMARY KEY,
        ${DatabaseConstants.colPatientId} TEXT NOT NULL,
        ${DatabaseConstants.colTitle} TEXT NOT NULL,
        ${DatabaseConstants.colDescription} TEXT,
        ${DatabaseConstants.colPlanStartDate} TEXT NOT NULL,
        ${DatabaseConstants.colPlanEndDate} TEXT,
        ${DatabaseConstants.colNotes} TEXT,
        ${DatabaseConstants.colCreatedAt} TEXT NOT NULL,
        ${DatabaseConstants.colUpdatedAt} TEXT NOT NULL,
        FOREIGN KEY (${DatabaseConstants.colPatientId}) REFERENCES ${DatabaseConstants.tablePatients} (${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    // 3. Create Treatments Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableTreatments} (
        ${DatabaseConstants.colId} TEXT PRIMARY KEY,
        ${DatabaseConstants.colPlanId} TEXT NOT NULL,
        ${DatabaseConstants.colName} TEXT NOT NULL,
        ${DatabaseConstants.colDosage} TEXT NOT NULL,
        ${DatabaseConstants.colFrequency} TEXT NOT NULL,
        ${DatabaseConstants.colTreatmentStartDate} TEXT NOT NULL,
        ${DatabaseConstants.colDuration} INTEGER NOT NULL CHECK (${DatabaseConstants.colDuration} > 0),
        ${DatabaseConstants.colDurationUnit} TEXT NOT NULL CHECK (${DatabaseConstants.colDurationUnit} IN ('days', 'weeks', 'months', 'years')),
        ${DatabaseConstants.colStatus} TEXT NOT NULL CHECK (${DatabaseConstants.colStatus} IN ('active', 'paused', 'completed')),
        ${DatabaseConstants.colLastDispensedAt} TEXT,
        ${DatabaseConstants.colNotes} TEXT,
        ${DatabaseConstants.colCreatedAt} TEXT NOT NULL,
        ${DatabaseConstants.colUpdatedAt} TEXT NOT NULL,
        FOREIGN KEY (${DatabaseConstants.colPlanId}) REFERENCES ${DatabaseConstants.tableTreatmentPlans} (${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    // 4. Create Indexes
    await db.execute('CREATE INDEX idx_plan_patient_id ON ${DatabaseConstants.tableTreatmentPlans}(${DatabaseConstants.colPatientId})');
    await db.execute('CREATE INDEX idx_treatment_plan_id ON ${DatabaseConstants.tableTreatments}(${DatabaseConstants.colPlanId})');
    await db.execute('CREATE INDEX idx_treatment_status ON ${DatabaseConstants.tableTreatments}(${DatabaseConstants.colStatus})');
    await db.execute('CREATE INDEX idx_treatment_start_date ON ${DatabaseConstants.tableTreatments}(${DatabaseConstants.colTreatmentStartDate})');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE ${DatabaseConstants.tableTreatments} ADD COLUMN ${DatabaseConstants.colLastDispensedAt} TEXT');
    }
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
