import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/health_record.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('health_mate.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';

    await db.execute('''
CREATE TABLE health_records ( 
  id $idType, 
  date $textType,
  steps $integerType,
  calories $integerType,
  water $integerType
  )
''');


    await db.insert('health_records', {
      'date': DateTime.now()
          .subtract(const Duration(days: 1))
          .toIso8601String()
          .split('T')[0],
      'steps': 5000,
      'calories': 2000,
      'water': 1500,
    });
    await db.insert('health_records', {
      'date': DateTime.now()
          .subtract(const Duration(days: 2))
          .toIso8601String()
          .split('T')[0],
      'steps': 7000,
      'calories': 2200,
      'water': 2000,
    });
  }

  Future<HealthRecord> create(HealthRecord record) async {
    final db = await instance.database;
    final id = await db.insert('health_records', record.toMap());
    return HealthRecord(
      id: id,
      date: record.date,
      steps: record.steps,
      calories: record.calories,
      water: record.water,
    );
  }

  Future<HealthRecord> readHealthRecord(int id) async {
    final db = await instance.database;

    final maps = await db.query(
      'health_records',
      columns: ['id', 'date', 'steps', 'calories', 'water'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return HealthRecord.fromMap(maps.first);
    } else {
      throw Exception('ID $id not found');
    }
  }

  Future<List<HealthRecord>> readAllHealthRecords() async {
    final db = await instance.database;
    final result = await db.query('health_records', orderBy: 'date DESC');
    return result.map((json) => HealthRecord.fromMap(json)).toList();
  }

  Future<int> update(HealthRecord record) async {
    final db = await instance.database;
    return db.update(
      'health_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete('health_records', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
