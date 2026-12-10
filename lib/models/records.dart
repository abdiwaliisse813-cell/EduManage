class Student {
  const Student({
    required this.id,
    required this.name,
    required this.email,
    required this.program,
    required this.semester,
    required this.phone,
  });

  final String id;
  final String name;
  final String email;
  final String program;
  final int semester;
  final String phone;

  Map<String, Object> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'program': program,
        'semester': semester,
        'phone': phone,
      };

  factory Student.fromJson(Map<String, dynamic> json) => Student(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        program: json['program'] as String,
        semester: json['semester'] as int,
        phone: json['phone'] as String,
      );
}

class Teacher {
  const Teacher({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
    required this.subject,
  });

  final String id;
  final String name;
  final String email;
  final String department;
  final String subject;

  Map<String, Object> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'department': department,
        'subject': subject,
      };

  factory Teacher.fromJson(Map<String, dynamic> json) => Teacher(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        department: json['department'] as String,
        subject: json['subject'] as String,
      );
}

class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.date,
    required this.present,
  });

  final String id;
  final String studentId;
  final DateTime date;
  final bool present;

  Map<String, Object> toJson() => {
        'id': id,
        'studentId': studentId,
        'date': date.toIso8601String(),
        'present': present,
      };

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) =>
      AttendanceRecord(
        id: json['id'] as String,
        studentId: json['studentId'] as String,
        date: DateTime.parse(json['date'] as String),
        present: json['present'] as bool,
      );
}

class ResultRecord {
  const ResultRecord({
    required this.id,
    required this.studentId,
    required this.course,
    required this.score,
  });

  final String id;
  final String studentId;
  final String course;
  final double score;

  String get grade {
    if (score >= 90) return 'A';
    if (score >= 80) return 'B';
    if (score >= 70) return 'C';
    if (score >= 60) return 'D';
    return 'F';
  }

  Map<String, Object> toJson() => {
        'id': id,
        'studentId': studentId,
        'course': course,
        'score': score,
      };

  factory ResultRecord.fromJson(Map<String, dynamic> json) => ResultRecord(
        id: json['id'] as String,
        studentId: json['studentId'] as String,
        course: json['course'] as String,
        score: (json['score'] as num).toDouble(),
      );
}
