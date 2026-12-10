import 'package:flutter/material.dart';

import '../models/records.dart';
import '../services/edu_repository.dart';
import '../widgets/common_widgets.dart';

enum ManagementArea { students, teachers, attendance, results }

class ManagementScreen extends StatelessWidget {
  const ManagementScreen({
    required this.area,
    required this.repository,
    super.key,
  });

  final ManagementArea area;
  final EduRepository repository;

  @override
  Widget build(BuildContext context) => switch (area) {
        ManagementArea.students => StudentsPage(repository: repository),
        ManagementArea.teachers => TeachersPage(repository: repository),
        ManagementArea.attendance => AttendancePage(repository: repository),
        ManagementArea.results => ResultsPage(repository: repository),
      };
}

class StudentsPage extends StatefulWidget {
  const StudentsPage({required this.repository, super.key});

  final EduRepository repository;

  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final students = widget.repository.students.where((student) {
      final query = _query.toLowerCase();
      return student.name.toLowerCase().contains(query) ||
          student.email.toLowerCase().contains(query) ||
          student.program.toLowerCase().contains(query);
    }).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeading(
          title: 'Students',
          description: 'Manage student profiles, programs and enrollment.',
          action: FilledButton.icon(
            onPressed: () => _editStudent(context),
            icon: const Icon(Icons.add),
            label: const Text('Add student'),
          ),
        ),
        TextField(
          onChanged: (value) => setState(() => _query = value.trim()),
          decoration: const InputDecoration(
            hintText: 'Search students by name, email or program',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 18),
        _ListPanel(
          child: students.isEmpty
              ? const _EmptyState(
                  icon: Icons.school_outlined,
                  message: 'No students match your search.',
                )
              : Column(
                  children: [
                    for (var i = 0; i < students.length; i++) ...[
                      _StudentRow(
                        student: students[i],
                        onEdit: () => _editStudent(context, students[i]),
                        onDelete: () =>
                            _deleteStudent(context, students[i]),
                      ),
                      if (i < students.length - 1) const Divider(height: 1),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Future<void> _editStudent(BuildContext context, [Student? student]) async {
    final value = await showDialog<Student>(
      context: context,
      builder: (_) => _StudentDialog(student: student),
    );
    if (value != null) await widget.repository.saveStudent(value);
  }

  Future<void> _deleteStudent(BuildContext context, Student student) async {
    final confirmed = await _confirmDelete(
      context,
      'Delete ${student.name}?',
      'This also removes their attendance and result records.',
    );
    if (confirmed) await widget.repository.deleteStudent(student.id);
  }
}

class TeachersPage extends StatefulWidget {
  const TeachersPage({required this.repository, super.key});

  final EduRepository repository;

  @override
  State<TeachersPage> createState() => _TeachersPageState();
}

class _TeachersPageState extends State<TeachersPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final teachers = widget.repository.teachers.where((teacher) {
      final query = _query.toLowerCase();
      return teacher.name.toLowerCase().contains(query) ||
          teacher.department.toLowerCase().contains(query) ||
          teacher.subject.toLowerCase().contains(query);
    }).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeading(
          title: 'Teachers',
          description: 'Keep faculty profiles and teaching assignments up to date.',
          action: FilledButton.icon(
            onPressed: () => _editTeacher(context),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Add teacher'),
          ),
        ),
        TextField(
          onChanged: (value) => setState(() => _query = value.trim()),
          decoration: const InputDecoration(
            hintText: 'Search teachers by name, department or subject',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 18),
        _ListPanel(
          child: teachers.isEmpty
              ? const _EmptyState(
                  icon: Icons.people_outline,
                  message: 'No teachers match your search.',
                )
              : Column(
                  children: [
                    for (var i = 0; i < teachers.length; i++) ...[
                      _TeacherRow(
                        teacher: teachers[i],
                        onEdit: () => _editTeacher(context, teachers[i]),
                        onDelete: () => _deleteTeacher(context, teachers[i]),
                      ),
                      if (i < teachers.length - 1) const Divider(height: 1),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Future<void> _editTeacher(BuildContext context, [Teacher? teacher]) async {
    final value = await showDialog<Teacher>(
      context: context,
      builder: (_) => _TeacherDialog(teacher: teacher),
    );
    if (value != null) await widget.repository.saveTeacher(value);
  }

  Future<void> _deleteTeacher(BuildContext context, Teacher teacher) async {
    final confirmed = await _confirmDelete(
      context,
      'Delete ${teacher.name}?',
      'This teacher profile will be permanently removed.',
    );
    if (confirmed) await widget.repository.deleteTeacher(teacher.id);
  }
}

class AttendancePage extends StatelessWidget {
  const AttendancePage({required this.repository, super.key});

  final EduRepository repository;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeading(
            title: 'Attendance',
            description: 'Record and review daily student attendance.',
            action: FilledButton.icon(
              onPressed: repository.students.isEmpty
                  ? null
                  : () => _addAttendance(context),
              icon: const Icon(Icons.fact_check_outlined),
              label: const Text('Mark attendance'),
            ),
          ),
          _ListPanel(
            child: repository.attendance.isEmpty
                ? const _EmptyState(
                    icon: Icons.fact_check_outlined,
                    message: 'Attendance records will appear here.',
                  )
                : Column(
                    children: [
                      for (var i = 0; i < repository.attendance.length; i++)
                        _AttendanceRow(
                          record: repository.attendance[i],
                          student:
                              repository.studentById(
                                repository.attendance[i].studentId,
                              ) ??
                              const Student(
                                id: '',
                                name: 'Unknown student',
                                email: '',
                                program: '',
                                semester: 0,
                                phone: '',
                              ),
                          onDelete: () => repository.deleteAttendance(
                            repository.attendance[i].id,
                          ),
                          showDivider:
                              i < repository.attendance.length - 1,
                        ),
                    ],
                  ),
          ),
        ],
      );

  Future<void> _addAttendance(BuildContext context) async {
    final record = await showDialog<AttendanceRecord>(
      context: context,
      builder: (_) => _AttendanceDialog(students: repository.students),
    );
    if (record != null) await repository.saveAttendance(record);
  }
}

class ResultsPage extends StatelessWidget {
  const ResultsPage({required this.repository, super.key});

  final EduRepository repository;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeading(
            title: 'Student results',
            description: 'Record scores and review academic performance.',
            action: FilledButton.icon(
              onPressed: repository.students.isEmpty
                  ? null
                  : () => _addResult(context),
              icon: const Icon(Icons.add_chart),
              label: const Text('Add result'),
            ),
          ),
          _ListPanel(
            child: repository.results.isEmpty
                ? const _EmptyState(
                    icon: Icons.assessment_outlined,
                    message: 'Student results will appear here.',
                  )
                : Column(
                    children: [
                      for (var i = 0; i < repository.results.length; i++)
                        _ResultRow(
                          result: repository.results[i],
                          student:
                              repository.studentById(
                                repository.results[i].studentId,
                              ) ??
                              const Student(
                                id: '',
                                name: 'Unknown student',
                                email: '',
                                program: '',
                                semester: 0,
                                phone: '',
                              ),
                          onDelete: () =>
                              repository.deleteResult(repository.results[i].id),
                          showDivider: i < repository.results.length - 1,
                        ),
                    ],
                  ),
          ),
        ],
      );

  Future<void> _addResult(BuildContext context) async {
    final result = await showDialog<ResultRecord>(
      context: context,
      builder: (_) => _ResultDialog(students: repository.students),
    );
    if (result != null) await repository.saveResult(result);
  }
}

class _StudentRow extends StatelessWidget {
  const _StudentRow({
    required this.student,
    required this.onEdit,
    required this.onDelete,
  });

  final Student student;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => _RecordRow(
        avatar: PersonAvatar(name: student.name),
        title: student.name,
        subtitle: '${student.email}\n${student.program}  •  Semester ${student.semester}',
        trailing: StatusBadge(label: 'Active', isPositive: true),
        onEdit: onEdit,
        onDelete: onDelete,
      );
}

class _TeacherRow extends StatelessWidget {
  const _TeacherRow({
    required this.teacher,
    required this.onEdit,
    required this.onDelete,
  });

  final Teacher teacher;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => _RecordRow(
        avatar: PersonAvatar(name: teacher.name),
        title: teacher.name,
        subtitle: '${teacher.email}\n${teacher.department}  •  ${teacher.subject}',
        trailing: const StatusBadge(label: 'Faculty', isPositive: true),
        onEdit: onEdit,
        onDelete: onDelete,
      );
}

class _AttendanceRow extends StatelessWidget {
  const _AttendanceRow({
    required this.record,
    required this.student,
    required this.onDelete,
    required this.showDivider,
  });

  final AttendanceRecord record;
  final Student student;
  final VoidCallback onDelete;
  final bool showDivider;

  @override
  Widget build(BuildContext context) => _RecordRow(
        avatar: PersonAvatar(name: student.name),
        title: student.name,
        subtitle: _dateLabel(record.date),
        trailing: StatusBadge(
          label: record.present ? 'Present' : 'Absent',
          isPositive: record.present,
        ),
        onDelete: onDelete,
        showDivider: showDivider,
      );
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.result,
    required this.student,
    required this.onDelete,
    required this.showDivider,
  });

  final ResultRecord result;
  final Student student;
  final VoidCallback onDelete;
  final bool showDivider;

  @override
  Widget build(BuildContext context) => _RecordRow(
        avatar: PersonAvatar(name: student.name),
        title: student.name,
        subtitle: '${result.course}  •  ${result.score.toStringAsFixed(1)}%',
        trailing: StatusBadge(
          label: 'Grade ${result.grade}',
          isPositive: result.score >= 60,
        ),
        onDelete: onDelete,
        showDivider: showDivider,
      );
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({
    required this.avatar,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onEdit,
    required this.onDelete,
    this.showDivider = true,
  });

  final Widget avatar;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onEdit;
  final VoidCallback onDelete;
  final bool showDivider;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            child: Row(
              children: [
                avatar,
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                            color: Color(0xFF718096), height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                trailing,
                PopupMenuButton<String>(
                  tooltip: 'Record actions',
                  onSelected: (action) {
                    if (action == 'edit') onEdit?.call();
                    if (action == 'delete') onDelete();
                  },
                  itemBuilder: (_) => [
                    if (onEdit != null)
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (showDivider)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),
              child: Divider(height: 1),
            ),
        ],
      );
}

class _ListPanel extends StatelessWidget {
  const _ListPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: child,
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(42),
        child: Column(
          children: [
            Icon(icon, size: 38, color: const Color(0xFF94A3B8)),
            const SizedBox(height: 12),
            Text(message, style: const TextStyle(color: Color(0xFF718096))),
          ],
        ),
      );
}

class _StudentDialog extends StatefulWidget {
  const _StudentDialog({this.student});

  final Student? student;

  @override
  State<_StudentDialog> createState() => _StudentDialogState();
}

class _StudentDialogState extends State<_StudentDialog> {
  final _key = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.student?.name ?? '');
  late final _email = TextEditingController(text: widget.student?.email ?? '');
  late final _program =
      TextEditingController(text: widget.student?.program ?? '');
  late final _semester =
      TextEditingController(text: '${widget.student?.semester ?? 1}');
  late final _phone = TextEditingController(text: widget.student?.phone ?? '');

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _program.dispose();
    _semester.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.student == null ? 'Add student' : 'Edit student'),
        content: SizedBox(
          width: 440,
          child: Form(
            key: _key,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _formField(_name, 'Full name'),
                  _formField(_email, 'Email address',
                      keyboardType: TextInputType.emailAddress,
                      validator: _validateEmail),
                  _formField(_program, 'Program / department'),
                  _formField(_semester, 'Semester',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        final semester = int.tryParse(value ?? '');
                        return semester == null || semester < 1 || semester > 12
                            ? 'Enter a semester between 1 and 12.'
                            : null;
                      }),
                  _formField(_phone, 'Phone number'),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(onPressed: _submit, child: const Text('Save student')),
        ],
      );

  void _submit() {
    if (!_key.currentState!.validate()) return;
    Navigator.pop(
      context,
      Student(
        id: widget.student?.id ?? _newId('stu'),
        name: _name.text.trim(),
        email: _email.text.trim(),
        program: _program.text.trim(),
        semester: int.parse(_semester.text),
        phone: _phone.text.trim(),
      ),
    );
  }
}

class _TeacherDialog extends StatefulWidget {
  const _TeacherDialog({this.teacher});

  final Teacher? teacher;

  @override
  State<_TeacherDialog> createState() => _TeacherDialogState();
}

class _TeacherDialogState extends State<_TeacherDialog> {
  final _key = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.teacher?.name ?? '');
  late final _email = TextEditingController(text: widget.teacher?.email ?? '');
  late final _department =
      TextEditingController(text: widget.teacher?.department ?? '');
  late final _subject =
      TextEditingController(text: widget.teacher?.subject ?? '');

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _department.dispose();
    _subject.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.teacher == null ? 'Add teacher' : 'Edit teacher'),
        content: SizedBox(
          width: 440,
          child: Form(
            key: _key,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _formField(_name, 'Full name'),
                  _formField(_email, 'Email address',
                      keyboardType: TextInputType.emailAddress,
                      validator: _validateEmail),
                  _formField(_department, 'Department'),
                  _formField(_subject, 'Teaching subject'),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(onPressed: _submit, child: const Text('Save teacher')),
        ],
      );

  void _submit() {
    if (!_key.currentState!.validate()) return;
    Navigator.pop(
      context,
      Teacher(
        id: widget.teacher?.id ?? _newId('tch'),
        name: _name.text.trim(),
        email: _email.text.trim(),
        department: _department.text.trim(),
        subject: _subject.text.trim(),
      ),
    );
  }
}

class _AttendanceDialog extends StatefulWidget {
  const _AttendanceDialog({required this.students});

  final List<Student> students;

  @override
  State<_AttendanceDialog> createState() => _AttendanceDialogState();
}

class _AttendanceDialogState extends State<_AttendanceDialog> {
  late String _studentId = widget.students.first.id;
  DateTime _date = DateTime.now();
  bool _present = true;

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Mark attendance'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _studentId,
                decoration: const InputDecoration(labelText: 'Student'),
                items: [
                  for (final student in widget.students)
                    DropdownMenuItem(
                      value: student.id,
                      child: Text(student.name),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _studentId = value);
                },
              ),
              const SizedBox(height: 14),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('Attendance date'),
                subtitle: Text(_dateLabel(_date)),
                onTap: _selectDate,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<bool>(
                initialValue: _present,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(value: true, child: Text('Present')),
                  DropdownMenuItem(value: false, child: Text('Absent')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _present = value);
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              AttendanceRecord(
                id: _newId('att'),
                studentId: _studentId,
                date: _date,
                present: _present,
              ),
            ),
            child: const Text('Save record'),
          ),
        ],
      );

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => _date = date);
  }
}

class _ResultDialog extends StatefulWidget {
  const _ResultDialog({required this.students});

  final List<Student> students;

  @override
  State<_ResultDialog> createState() => _ResultDialogState();
}

class _ResultDialogState extends State<_ResultDialog> {
  final _key = GlobalKey<FormState>();
  final _course = TextEditingController();
  final _score = TextEditingController();
  late String _studentId = widget.students.first.id;

  @override
  void dispose() {
    _course.dispose();
    _score.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Add student result'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: _key,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _studentId,
                  decoration: const InputDecoration(labelText: 'Student'),
                  items: [
                    for (final student in widget.students)
                      DropdownMenuItem(
                        value: student.id,
                        child: Text(student.name),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _studentId = value);
                  },
                ),
                const SizedBox(height: 14),
                _formField(_course, 'Course name'),
                _formField(
                  _score,
                  'Score (0-100)',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    final score = double.tryParse(value ?? '');
                    return score == null || score < 0 || score > 100
                        ? 'Enter a score from 0 to 100.'
                        : null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(onPressed: _submit, child: const Text('Save result')),
        ],
      );

  void _submit() {
    if (!_key.currentState!.validate()) return;
    Navigator.pop(
      context,
      ResultRecord(
        id: _newId('res'),
        studentId: _studentId,
        course: _course.text.trim(),
        score: double.parse(_score.text),
      ),
    );
  }
}

Widget _formField(
  TextEditingController controller,
  String label, {
  TextInputType? keyboardType,
  String? Function(String?)? validator,
}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(labelText: label),
        validator: validator ??
            (value) => (value ?? '').trim().isEmpty ? 'Required.' : null,
      ),
    );

String? _validateEmail(String? value) {
  final email = value?.trim() ?? '';
  return RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email)
      ? null
      : 'Enter a valid email address.';
}

String _newId(String prefix) => '$prefix-${DateTime.now().microsecondsSinceEpoch}';

String _dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')} ${_month(date.month)} ${date.year}';

String _month(int month) => const [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ][month - 1];

Future<bool> _confirmDelete(
  BuildContext context,
  String title,
  String message,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ??
    false;
