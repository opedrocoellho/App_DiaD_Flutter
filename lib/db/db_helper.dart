import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DB {
  static final DB instance = DB._();
  DB._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final basePath = await getDatabasesPath();
    final path = join(basePath, 'cotemig_diad.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE students(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome TEXT NOT NULL,
            turma TEXT NOT NULL,
            matricula TEXT NOT NULL
          );
        ''');
        await db.execute('''
          CREATE TABLE talks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            titulo TEXT NOT NULL,
            palestrante TEXT NOT NULL,
            vagas INTEGER NOT NULL
          );
        ''');
        await db.execute('''
          CREATE TABLE enrollments(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            student_id INTEGER NOT NULL,
            talk_id INTEGER NOT NULL,
            UNIQUE(student_id, talk_id),
            FOREIGN KEY(student_id) REFERENCES students(id) ON DELETE CASCADE,
            FOREIGN KEY(talk_id) REFERENCES talks(id) ON DELETE CASCADE
          );
        ''');
      },
    );
  }
}
