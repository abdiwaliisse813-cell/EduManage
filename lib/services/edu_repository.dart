
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/records.dart';

class EduRepository extends ChangeNotifier {
  EduRepository._({
    required this._students,
    required this._teachers,
    required this._attendance,
    required this._results,
  });

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final List<Student> _students;
  final List<Teacher> _teachers;
  final List<AttendanceRecord> _attendance;
  final List<ResultRecord> _results;

  List<Student> get students => List.unmodifiable(_students);
  List<Teacher> get teachers => List.unmodifiable(_teachers);
  List<AttendanceRecord> get attendance => List.unmodifiable(_attendance);
  List<ResultRecord> get results => List.unmodifiable(_results);

  Student? studentById(String id) {
    for (final student in _students) {
      if (student.id == id) return student;
    }
    return null;
  }

  Future<void> saveStudent(Student student) async {
    await _db.collection('students').doc(student.id).set(
      Map<String, dynamic>.from(student.toJson()),
    );

    final index = _students.indexWhere((item) => item.id == student.id);
    if (index == -1) {
      _students.insert(0, student);
    } else {
      _students[index] = student;
    }
    notifyListeners();
  }

  Future<void> deleteStudent(String id) async {
    final attendanceDocs = await _db
        .collection('attendance')
        .where('studentId', isEqualTo: id)
        .get();

    final resultDocs = await _db
        .collection('results')
        .where('studentId', isEqualTo: id)
        .get();

    final batch = _db.batch();

    batch.delete(_db.collection('students').doc(id));

    for (final doc in attendanceDocs.docs) {
      batch.delete(doc.reference);
    }

    for (final doc in resultDocs.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();

    _students.removeWhere((item) => item.id == id);
    _attendance.removeWhere((item) => item.studentId == id);
    _results.removeWhere((item) => item.studentId == id);

    notifyListeners();
  }

  Future<void> saveTeacher(Teacher teacher) async {
    await _db.collection('teachers').doc(teacher.id).set(
      Map<String, dynamic>.from(teacher.toJson()),
    );

    final index = _teachers.indexWhere((item) => item.id == teacher.id);
    if (index == -1) {
      _teachers.insert(0, teacher);
    } else {
      _teachers[index] = teacher;
    }
    notifyListeners();
  }

  Future<void> deleteTeacher(String id) async {
    await _db.collection('teachers').doc(id).delete();
    _teachers.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  Future<void> saveAttendance(AttendanceRecord record) async {
    await _db.collection('attendance').doc(record.id).set(
      Map<String, dynamic>.from(record.toJson()),
    );

    _attendance.removeWhere((item) => item.id == record.id);
    _attendance.insert(0, record);
    notifyListeners();
  }

  Future<void> deleteAttendance(String id) async {
    await _db.collection('attendance').doc(id).delete();
    _attendance.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  Future<void> saveResult(ResultRecord record) async {
    await _db.collection('results').doc(record.id).set(
      Map<String, dynamic>.from(record.toJson()),
    );

    _results.removeWhere((item) => item.id == record.id);
    _results.insert(0, record);
    notifyListeners();
  }

  Future<void> deleteResult(String id) async {
    await _db.collection('results').doc(id).delete();
    _results.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  static Future<EduRepository> load() async {
    final db = FirebaseFirestore.instance;

    var studentsSnapshot = await db.collection('students').get();
    var teachersSnapshot = await db.collection('teachers').get();
    var attendanceSnapshot = await db.collection('attendance').get();
    var resultsSnapshot = await db.collection('results').get();

    final databaseIsEmpty =
        studentsSnapshot.docs.isEmpty &&
        teachersSnapshot.docs.isEmpty &&
        attendanceSnapshot.docs.isEmpty &&
        resultsSnapshot.docs.isEmpty;

    if (databaseIsEmpty) {
      final batch = db.batch();

      for (final item in _sampleStudents) {
        batch.set(
          db.collection('students').doc(item.id),
          Map<String, dynamic>.from(item.toJson()),
        );
      }

      for (final item in _sampleTeachers) {
        batch.set(
          db.collection('teachers').doc(item.id),
          Map<String, dynamic>.from(item.toJson()),
        );
      }

      for (final item in _sampleAttendance) {
        batch.set(
          db.collection('attendance').doc(item.id),
          Map<String, dynamic>.from(item.toJson()),
        );
      }

      for (final item in _sampleResults) {
        batch.set(
          db.collection('results').doc(item.id),
          Map<String, dynamic>.from(item.toJson()),
        );
      }

      await batch.commit();

      studentsSnapshot = await db.collection('students').get();
      teachersSnapshot = await db.collection('teachers').get();
      attendanceSnapshot = await db.collection('attendance').get();
      resultsSnapshot = await db.collection('results').get();
    }

    return EduRepository._(
      students: studentsSnapshot.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['id'] = doc.id;
        return Student.fromJson(data);
      }).toList(),
      teachers: teachersSnapshot.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['id'] = doc.id;
        return Teacher.fromJson(data);
      }).toList(),
      attendance: attendanceSnapshot.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['id'] = doc.id;
        return AttendanceRecord.fromJson(data);
      }).toList(),
      results: resultsSnapshot.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['id'] = doc.id;
        return ResultRecord.fromJson(data);
      }).toList(),
    );
  }

  static const _sampleStudents = [
    Student(
      id: 's-1001',
      name: 'Ava Johnson',
      email: 'ava.johnson@university.edu',
      program: 'Computer Science',
      semester: 5,
      phone: '+1 555 0101',
    ),
    Student(
      id: 's-1002',
      name: 'Noah Williams',
      email: 'noah.williams@university.edu',
      program: 'Business Administration',
      semester: 3,
      phone: '+1 555 0102',
    ),
    Student(
      id: 's-1003',
      name: 'Mia Chen',
      email: 'mia.chen@university.edu',
      program: 'Data Science',
      semester: 7,
      phone: '+1 555 0103',
    ),
    Student(
      id: 's-1004',
      name: 'Ethan Patel',
      email: 'ethan.patel@university.edu',
      program: 'Computer Science',
      semester: 2,
      phone: '+1 555 0104',
    ),
    Student(
      id: 's-1005',
      name: 'Olivia Garcia',
      email: 'olivia.garcia@university.edu',
      program: 'Psychology',
      semester: 4,
      phone: '+1 555 0105',
    ),
  ];

  static const _sampleTeachers = [
    Teacher(
      id: 't-201',
      name: 'Dr. Sarah Wilson',
      email: 's.wilson@university.edu',
      department: 'Computer Science',
      subject: 'Software Engineering',
    ),
    Teacher(
      id: 't-202',
      name: 'Prof. Daniel Kim',
      email: 'd.kim@university.edu',
      department: 'Business',
      subject: 'Economics',
    ),
    Teacher(
      id: 't-203',
      name: 'Dr. Elena Rossi',
      email: 'e.rossi@university.edu',
      department: 'Data Science',
      subject: 'Applied Statistics',
    ),
  ];

  static final _sampleAttendance = [
    for (var index = 0; index < _sampleStudents.length; index++)
      AttendanceRecord(
        id: 'att-$index',
        studentId: _sampleStudents[index].id,
        date: DateTime.now(),
        present: index != 3,
      ),
  ];

  static const _sampleResults = [
    ResultRecord(
      id: 'res-1',
      studentId: 's-1001',
      course: 'Software Engineering',
      score: 94,
    ),
    ResultRecord(
      id: 'res-2',
      studentId: 's-1002',
      course: 'Principles of Management',
      score: 82,
    ),
    ResultRecord(
      id: 'res-3',
      studentId: 's-1003',
      course: 'Applied Statistics',
      score: 89,
    ),
    ResultRecord(
      id: 'res-4',
      studentId: 's-1004',
      course: 'Programming Fundamentals',
      score: 76,
    ),
  ];
}
