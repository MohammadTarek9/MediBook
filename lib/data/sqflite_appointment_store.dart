import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../contract/services.dart';
import '../models/appointment.dart';
import '../variant.dart';

class SqfliteAppointmentStore implements AppointmentStore {
  SqfliteAppointmentStore({DatabaseFactory? factory, String? path})
  : _factory = factory ?? databaseFactory, 
  _path = path;

  final DatabaseFactory _factory;
  final String? _path;
  Future<Database>? _database;

  Future<Database> get _db => _database ??= _open();

  Future<Database> _open() async {
    try {
      final path = _path ?? p.join(await _factory.getDatabasesPath(), 'medibook.db');
      return await _factory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) => db.execute('''
           CREATE TABLE appointments (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              doctorId INTEGER NOT NULL,
              doctorName TEXT NOT NULL,
              patientName TEXT NOT NULL,
              phone TEXT NOT NULL,
              date TEXT NOT NULL,
              time TEXT NOT NULL,
              userEmail TEXT NOT NULL
              )
 ''')
        )
      );
    } catch(e) {
      _database = null;
      rethrow;
    }
  }

  @override
  Future<int> insert(Appointment appointment) async {
    final db = await _db;
    final values = appointment.toMap()..remove('id');
    return db.insert('appointments', values);
  }

  @override
  Future<List<Appointment>> getAll() async {
    final db = await _db;
    final direction = sortNewestFirst ? 'DESC' : 'ASC';

    final rows = await db.query(
      'appointments',
      orderBy: 'date $direction, time $direction'
    );
    return rows.map((row) => Appointment.fromMap(row)).toList();
  }

  @override
  Future<void> delete(int id) async {
    final db = await _db;
    await db.delete('appointments', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> close() async {
    final pendingDatabase = _database;
    if (pendingDatabase == null) return;

    try {
      final db = await pendingDatabase;
      await db.close();
    }
    finally{
      _database = null;
    }
  }
}