import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/sensor_reading.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;
  Future<Database> get database async => _database ??= await _open();
  Future<Database> _open() async {
    final file = p.join(await getDatabasesPath(), 'aiot_sensor.db');
    return openDatabase(
      file,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE pembacaan_sensor(id INTEGER PRIMARY KEY AUTOINCREMENT, jenis_sensor TEXT NOT NULL, nilai REAL NOT NULL, lokasi_pos TEXT NOT NULL, waktu TEXT NOT NULL)',
        );
      },
    );
  }

  Future<int> create(SensorReading item) async =>
      (await database).insert('pembacaan_sensor', item.toMap()..remove('id'));
  Future<List<SensorReading>> readAll() async => (await (await database).query(
    'pembacaan_sensor',
    orderBy: 'waktu DESC, id DESC',
  )).map(SensorReading.fromMap).toList();
  Future<int> updateValue(int id, double value) async =>
      (await database).update(
        'pembacaan_sensor',
        {'nilai': value},
        where: 'id = ?',
        whereArgs: [id],
      );
  Future<int> delete(int id) async => (await database).delete(
    'pembacaan_sensor',
    where: 'id = ?',
    whereArgs: [id],
  );
}
