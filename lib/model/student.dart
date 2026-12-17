// lib/model/student.dart
const String studentsTable = 'students_table';
const String columnId = 'id';
const String columnName = 'name';

class Student {
  int? id;
  String name;

  Student(this.id, this.name);

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{};
    if (id != null) {
      map[columnId] = id;
    }
    map[columnName] = name;
    return map;
  }

  Student.fromMap(Map<String, dynamic> map)
    : id = map[columnId] as int?,
      name = map[columnName] as String;
}
