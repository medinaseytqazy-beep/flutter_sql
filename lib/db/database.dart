import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../model/student.dart';

class DBProvider {
  DBProvider._();
  static final DBProvider db = DBProvider._();

  static Database? _database;

  Future<Database> get database async {
    return _database ??= await _initDB();
  }

  Future<Database> _initDB() async {
    final Directory dir = await getApplicationDocumentsDirectory();
    final String path = '${dir.path}/Student.db';
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute(
      'CREATE TABLE $studentsTable('
      '$columnId INTEGER PRIMARY KEY AUTOINCREMENT, '
      '$columnName TEXT)',
    );
  }

  // READ
  Future<List<Student>> getStudents() async {
    final Database db = await database;
    final List<Map<String, dynamic>> studentsMapList = await db.query(
      studentsTable,
    );
    final List<Student> studentsList = [];
    for (final studentMap in studentsMapList) {
      studentsList.add(Student.fromMap(studentMap));
    }
    return studentsList;
  }

  // INSERT
  Future<Student> insertStudent(Student student) async {
    final Database db = await database;
    student.id = await db.insert(studentsTable, student.toMap());
    return student;
  }

  // UPDATE
  Future<int> updateStudent(Student student) async {
    final Database db = await database;
    return await db.update(
      studentsTable,
      student.toMap(),
      where: '$columnId = ?',
      whereArgs: [student.id],
    );
  }

  // DELETE
  Future<int> deleteStudent(int id) async {
    final Database db = await database;
    return await db.delete(
      studentsTable,
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }
}
