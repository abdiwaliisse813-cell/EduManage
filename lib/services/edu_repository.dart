import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/records.dart';

class EduRepository extends ChangeNotifier {
  EduRepository._({
    required this._students,
    required this._teachers,
    required this._attendance,
    required this._results,
  });

  static const _storageKey = 'edumanage.records.v1';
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
    final index = _students.indexWhere((item) => item.id == student.id);
    if (index == -1) {
      _students.insert(0, student);
    } else {
      _students[index] = student;
    }
    await _save();
  }

  Future<void> deleteStudent(String id) async {
    _students.removeWhere((item) => item.id == id);
    _attendance.removeWhere((item) => item.studentId == id);
    _results.removeWhere((item) => item.studentId == id);
    await _save();
  }

  Future<void> saveTeacher(Teacher teacher) async {
    final index = _teachers.indexWhere((item) => item.id == teacher.id);
    if (index == -1) {
      _teachers.insert(0, teacher);
    } else {
      _teachers[index] = teacher;
    }
    await _save();
  }

  Future<void> deleteTeacher(String id) async {
    _teachers.removeWhere((item) => item.id == id);
    await _save();
  }

  Future<void> saveAttendance(AttendanceRecord record) async {
    _attendance.insert(0, record);
    await _save();
  }

  Future<void> deleteAttendance(String id) async {
    _attendance.removeWhere((item) => item.id == id);
    await _save();
  }

  Future<void> saveResult(ResultRecord record) async {
    _results.insert(0, record);
    await _save();
  }

  Future<void> deleteResult(String id) async {
    _results.removeWhere((item) => item.id == id);
    await _save();
  }

  Future<void> _save() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _storageKey,
      jsonEncode({
        'students': _students.map((item) => item.toJson()).toList(),
        'teachers': _teachers.map((item) => item.toJson()).toList(),
        'attendance': _attendance.map((item) => item.toJson()).toList(),
        'results': _results.map((item) => item.toJson()).toList(),
      }),
    );
    if (!saved) throw StateError('EduManage data could not be saved.');
    notifyListeners();
  }

  static Future<EduRepository> load() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_storageKey);
    if (stored == null) {
      final repository = EduRepository._(
        students: _sampleStudents.toList(),
        teachers: _sampleTeachers.toList(),
        attendance: _sampleAttendance.toList(),
        results: _sampleResults.toList(),
      );
      await repository._save();
      return repository;
    }
    final data = jsonDecode(stored) as Map<String, dynamic>;
    return EduRepository._(
      students: (data['students'] as List<dynamic>)
          .map((item) => Student.fromJson(item as Map<String, dynamic>))
          .toList(),
      teachers: (data['teachers'] as List<dynamic>)
          .map((item) => Teacher.fromJson(item as Map<String, dynamic>))
          .toList(),
      attendance: (data['attendance'] as List<dynamic>)
          .map(
            (item) => AttendanceRecord.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      results: (data['results'] as List<dynamic>)
          .map((item) => ResultRecord.fromJson(item as Map<String, dynamic>))
          .toList(),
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
