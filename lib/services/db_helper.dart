import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {
  static Database? _db;

  static Future<Database?> get db async{
    if(_db != null){
      return _db;
    }
    _db = await initDB();
    return _db;
  }

  static Future<Database> initDB() async{
    String path = join(await getDatabasesPath(), 'consultorio.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async{
        await db.execute('''
          CREATE TABLE pacientes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL,
            correo TEXT NOT NULL
          );
        ''');
        await db.execute('''
          CREATE TABLE doctores (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL,
            especialidad TEXT NOT NULL
          );
          
        ''');

        await db.execute('''
          CREATE TABLE turnos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            fecha TEXT NOT NULL,
            id_paciente INTEGER NOT NULL,
            id_doctor INTEGER NOT NULL
          )
        ''');
      }
    );
  }

  static Future<void> close() async{
    final db = _db;
    if(db != null){
      await db.close();
      _db = null;
    }
  }

}