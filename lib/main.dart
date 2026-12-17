import 'package:flutter/material.dart';

import 'db/database.dart';
import 'model/student.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SQLite CRUD Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const StudentPage(),
    );
  }
}

class StudentPage extends StatefulWidget {
  const StudentPage({super.key});

  @override
  State<StudentPage> createState() => _StudentPageState();
}

class _StudentPageState extends State<StudentPage> {
  late Future<List<Student>> _studentsList;
  String _studentName = '';
  bool isUpdate = false;
  int? studentIdForUpdate;

  final GlobalKey<FormState> _formStateKey = GlobalKey<FormState>();
  final _studentNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    updateStudentList();
  }

  @override
  void dispose() {
    _studentNameController.dispose();
    super.dispose();
  }

  void updateStudentList() {
    setState(() {
      _studentsList = DBProvider.db.getStudents();
    });
  }

  Future<void> _submit() async {
    if (!_formStateKey.currentState!.validate()) return;
    _formStateKey.currentState!.save();

    if (isUpdate) {
      await DBProvider.db.updateStudent(
        Student(studentIdForUpdate, _studentName),
      );
    } else {
      await DBProvider.db.insertStudent(Student(null, _studentName));
    }
    _studentNameController.text = '';
    setState(() {
      isUpdate = false;
      studentIdForUpdate = null;
    });
    updateStudentList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SQLite CRUD Demo'),
        backgroundColor: Colors.black,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          Form(
            key: _formStateKey,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextFormField(
                controller: _studentNameController,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please Enter Student Name';
                  }
                  return null;
                },
                onSaved: (value) {
                  _studentName = value!.trim();
                },
                decoration: const InputDecoration(
                  labelText: 'Student Name',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: _submit,
                child: Text(
                  isUpdate ? 'UPDATE' : 'ADD',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const Padding(padding: EdgeInsets.all(10)),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () {
                  _studentNameController.text = '';
                  setState(() {
                    isUpdate = false;
                    studentIdForUpdate = null;
                  });
                },
                child: Text(
                  isUpdate ? 'CANCEL UPDATE' : 'CLEAR',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          const Divider(height: 5.0),
          Expanded(
            child: FutureBuilder<List<Student>>(
              future: _studentsList,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                }
                if (snapshot.hasData) {
                  final students = snapshot.data!;
                  if (students.isEmpty) {
                    return const Text('No Data Found');
                  }
                  return generateList(students);
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget generateList(List<Student> students) {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('NAME')),
            DataColumn(label: Text('DELETE')),
          ],
          rows: students
              .map(
                (student) => DataRow(
                  cells: [
                    DataCell(
                      Text(student.name),
                      onTap: () {
                        setState(() {
                          isUpdate = true;
                          studentIdForUpdate = student.id;
                        });
                        _studentNameController.text = student.name;
                      },
                    ),
                    DataCell(
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          if (isUpdate && studentIdForUpdate == student.id) {
                            _studentNameController.text = '';
                            isUpdate = false;
                            studentIdForUpdate = null;
                          }
                          await DBProvider.db.deleteStudent(student.id!);
                          updateStudentList();
                        },
                      ),
                    ),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
