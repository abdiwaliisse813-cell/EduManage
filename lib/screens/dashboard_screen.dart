import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/records.dart';
import '../services/edu_repository.dart';
import '../widgets/common_widgets.dart';
import 'login_screen.dart';
import 'management_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({required this.repository, super.key});

  final EduRepository repository;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  static const _destinations = [
    _Destination('Overview', Icons.grid_view_rounded),
    _Destination('Students', Icons.school_outlined),
    _Destination('Teachers', Icons.people_outline),
    _Destination('Attendance', Icons.fact_check_outlined),
    _Destination('Results', Icons.assessment_outlined),
    _Destination('More', Icons.more_horiz),
    _Destination('About', Icons.info_outline),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    return AnimatedBuilder(
      animation: widget.repository,
      builder: (context, _) => Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              if (wide) _DesktopSidebar(
                selectedIndex: _selectedIndex,
                destinations: _destinations,
                onSelect: _select,
                onSignOut: _signOut,
              ),
              Expanded(
                child: Column(
                  children: [
                    _TopBar(
                      wide: wide,
                      title: _destinations[_selectedIndex].label,
                      onAbout: () => _select(6),
                      onSignOut: _signOut,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: wide ? 34 : 20,
                          vertical: 28,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1400),
                            child: _page(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: switch (_selectedIndex) {
                  0 => 0,
                  1 => 1,
                  2 => 2,
                  3 => 3,
                  _ => 4,
                },
                onDestinationSelected: (index) {
                  _select(switch (index) {
                    0 => 0,
                    1 => 1,
                    2 => 2,
                    3 => 3,
                    _ => 5,
                  });
                },
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.grid_view_rounded),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.school_outlined),
                    label: 'Students',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.people_outline),
                    label: 'Teachers',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.fact_check_outlined),
                    label: 'Attendance',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.more_horiz),
                    label: 'More',
                  ),
                ],
              ),
      ),
    );
  }

  Widget _page() => switch (_selectedIndex) {
        0 => _OverviewPage(
            repository: widget.repository,
            onNavigate: _select,
          ),
        1 => ManagementScreen(
            area: ManagementArea.students,
            repository: widget.repository,
          ),
        2 => ManagementScreen(
            area: ManagementArea.teachers,
            repository: widget.repository,
          ),
        3 => ManagementScreen(
            area: ManagementArea.attendance,
            repository: widget.repository,
          ),
        4 => ManagementScreen(
            area: ManagementArea.results,
            repository: widget.repository,
          ),
        5 => _MorePage(onNavigate: _select),
        _ => const _AboutPage(),
      };

  void _select(int index) => setState(() => _selectedIndex = index);

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }
}

class _Destination {
  const _Destination(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.selectedIndex,
    required this.destinations,
    required this.onSelect,
    required this.onSignOut,
  });

  final int selectedIndex;
  final List<_Destination> destinations;
  final ValueChanged<int> onSelect;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) => Container(
        width: 258,
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(right: BorderSide(color: Color(0xFFE9EDF4))),
        ),
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(10, 4, 10, 34),
              child: Row(
                children: [
                  _BrandMark(),
                  SizedBox(width: 11),
                  Text(
                    'EduManage',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF17233C),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 0, 10),
              child: Text(
                'WORKSPACE',
                style: TextStyle(
                  color: Color(0xFF9AA5B5),
                  fontSize: 10,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            for (var index = 0; index < destinations.length; index++)
              if (index != 5)
                _NavigationItem(
                  label: destinations[index].label,
                  icon: destinations[index].icon,
                  selected: selectedIndex == index,
                  onTap: () => onSelect(index),
                ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F6FB),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  PersonAvatar(name: 'Admin User', size: 38),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Admin User',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13)),
                        SizedBox(height: 3),
                        Text('Administrator',
                            style: TextStyle(
                                color: Color(0xFF718096), fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onSignOut,
              icon: const Icon(Icons.logout, size: 18),
              label: const Align(
                alignment: Alignment.centerLeft,
                child: Text('Sign out'),
              ),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF718096),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              ),
            ),
          ],
        ),
      );
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) => Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFFE9EFFF),
          borderRadius: BorderRadius.circular(11),
        ),
        child: const Icon(Icons.school_rounded,
            color: Color(0xFF2457D6), size: 22),
      );
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Material(
          color: selected ? const Color(0xFFEAF0FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(11),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
              child: Row(
                children: [
                  Icon(icon,
                      size: 20,
                      color: selected
                          ? const Color(0xFF2457D6)
                          : const Color(0xFF718096)),
                  const SizedBox(width: 13),
                  Text(
                    label,
                    style: TextStyle(
                      color: selected
                          ? const Color(0xFF2457D6)
                          : const Color(0xFF526176),
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.wide,
    required this.title,
    required this.onAbout,
    required this.onSignOut,
  });

  final bool wide;
  final String title;
  final VoidCallback onAbout;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) => Container(
        height: 76,
        padding: EdgeInsets.symmetric(horizontal: wide ? 34 : 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(bottom: BorderSide(color: Color(0xFFE9EDF4))),
        ),
        child: Row(
          children: [
            if (!wide)
              const _BrandMark()
            else
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF17233C),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            const Spacer(),
            if (wide)
              const Text(
                'Academic year 2025 â€“ 2026',
                style: TextStyle(color: Color(0xFF718096), fontSize: 13),
              ),
            const SizedBox(width: 10),
            IconButton(
              tooltip: 'About EduManage',
              onPressed: onAbout,
              icon: const Icon(Icons.info_outline),
            ),
            if (!wide)
              PopupMenuButton<String>(
                tooltip: 'Account menu',
                onSelected: (value) {
                  if (value == 'about') onAbout();
                  if (value == 'logout') onSignOut();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'about', child: Text('About project')),
                  PopupMenuItem(value: 'logout', child: Text('Sign out')),
                ],
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: PersonAvatar(name: 'Admin User', size: 36),
                ),
              )
            else
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: PersonAvatar(name: 'Admin User', size: 38),
              ),
          ],
        ),
      );
}

class _OverviewPage extends StatelessWidget {
  const _OverviewPage({
    required this.repository,
    required this.onNavigate,
  });

  final EduRepository repository;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final present = repository.attendance.where((item) => item.present).length;
    final attendanceRate = repository.attendance.isEmpty
        ? 0
        : (present / repository.attendance.length * 100).round();
    final averageScore = repository.results.isEmpty
        ? 0.0
        : repository.results
                .map((result) => result.score)
                .reduce((a, b) => a + b) /
            repository.results.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Good morning, Admin',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF17233C),
                        ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Hereâ€™s whatâ€™s happening across your campus today.',
                    style: TextStyle(color: Color(0xFF718096)),
                  ),
                ],
              ),
            ),
            if (MediaQuery.sizeOf(context).width > 650)
              OutlinedButton.icon(
                onPressed: () => onNavigate(1),
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Add student'),
              ),
          ],
        ),
        const SizedBox(height: 26),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 1000
                ? 4
                : constraints.maxWidth > 610
                    ? 2
                    : 1;
            const spacing = 15.0;
            final width =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;
            final stats = [
              _Metric(
                label: 'Total students',
                value: '${repository.students.length}',
                detail: 'Enrolled learners',
                icon: Icons.school_outlined,
                color: const Color(0xFF2457D6),
              ),
              _Metric(
                label: 'Faculty members',
                value: '${repository.teachers.length}',
                detail: 'Teaching staff',
                icon: Icons.people_outline,
                color: const Color(0xFF7C3AED),
              ),
              _Metric(
                label: 'Attendance today',
                value: '$attendanceRate%',
                detail: '$present present today',
                icon: Icons.fact_check_outlined,
                color: const Color(0xFF059669),
              ),
              _Metric(
                label: 'Average score',
                value: '${averageScore.toStringAsFixed(0)}%',
                detail: '${repository.results.length} results recorded',
                icon: Icons.trending_up,
                color: const Color(0xFFEA8A14),
              ),
            ];
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final metric in stats)
                  SizedBox(width: width, child: _MetricCard(metric: metric)),
              ],
            );
          },
        ),
        const SizedBox(height: 26),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 760) {
              return Column(
                children: [
                  _RecentStudents(
                    students: repository.students,
                    onViewAll: () => onNavigate(1),
                  ),
                  const SizedBox(height: 18),
                  _QuickActions(onNavigate: onNavigate),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 7,
                  child: _RecentStudents(
                    students: repository.students,
                    onViewAll: () => onNavigate(1),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  flex: 4,
                  child: _QuickActions(onNavigate: onNavigate),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Metric {
  const _Metric({
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String detail;
  final IconData icon;
  final Color color;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric});

  final _Metric metric;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(19),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      metric.label,
                      style: const TextStyle(
                          color: Color(0xFF718096), fontSize: 13),
                    ),
                  ),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: metric.color.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(metric.icon, color: metric.color, size: 19),
                  ),
                ],
              ),
              const SizedBox(height: 17),
              Text(
                metric.value,
                style: const TextStyle(
                  color: Color(0xFF17233C),
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                ),
              ),
              const SizedBox(height: 4),
              Text(metric.detail,
                  style: const TextStyle(
                      color: Color(0xFF99A3B2), fontSize: 12)),
            ],
          ),
        ),
      );
}

class _RecentStudents extends StatelessWidget {
  const _RecentStudents({
    required this.students,
    required this.onViewAll,
  });

  final List<Student> students;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 19, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Recent students',
                      style:
                          TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                  ),
                  TextButton(
                    onPressed: onViewAll,
                    child: const Text('View all'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (students.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Add your first student to get started.'),
                ),
              for (final student in students.take(4))
                _RecentStudentRow(student: student),
            ],
          ),
        ),
      );
}

class _RecentStudentRow extends StatelessWidget {
  const _RecentStudentRow({required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            PersonAvatar(name: student.name, size: 38),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(student.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 3),
                  Text(student.program,
                      style: const TextStyle(
                          color: Color(0xFF718096), fontSize: 12)),
                ],
              ),
            ),
            Text(
              'Sem ${student.semester}',
              style: const TextStyle(
                  color: Color(0xFF718096), fontSize: 12),
            ),
          ],
        ),
      );
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Quick actions',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const SizedBox(height: 15),
              _QuickAction(
                icon: Icons.person_add_alt_1,
                label: 'Add a student',
                onTap: () => onNavigate(1),
              ),
              _QuickAction(
                icon: Icons.fact_check_outlined,
                label: 'Mark attendance',
                onTap: () => onNavigate(3),
              ),
              _QuickAction(
                icon: Icons.add_chart,
                label: 'Record a result',
                onTap: () => onNavigate(4),
              ),
              _QuickAction(
                icon: Icons.person_add_alt,
                label: 'Add a teacher',
                onTap: () => onNavigate(2),
              ),
            ],
          ),
        ),
      );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
            side: const BorderSide(color: Color(0xFFE5EAF2)),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: const Color(0xFF2457D6)),
              const SizedBox(width: 11),
              Text(label, style: const TextStyle(color: Color(0xFF34445C))),
              const Spacer(),
              const Icon(Icons.arrow_forward_ios,
                  size: 13, color: Color(0xFF9AA5B5)),
            ],
          ),
        ),
      );
}

class _MorePage extends StatelessWidget {
  const _MorePage({required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeading(
            title: 'More',
            description: 'Additional academic tools and information.',
          ),
          _MoreTile(
            icon: Icons.assessment_outlined,
            title: 'Student results',
            subtitle: 'Record scores and review academic performance',
            onTap: () => onNavigate(4),
          ),
          const SizedBox(height: 12),
          _MoreTile(
            icon: Icons.info_outline,
            title: 'About EduManage',
            subtitle: 'Project overview and feature summary',
            onTap: () => onNavigate(6),
          ),
        ],
      );
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          onTap: onTap,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          leading: CircleAvatar(
            backgroundColor: const Color(0xFFEAF0FF),
            child: Icon(icon, color: const Color(0xFF2457D6)),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
        ),
      );
}

class _AboutPage extends StatelessWidget {
  const _AboutPage();

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeading(
            title: 'About EduManage',
            description: 'A modern campus operations workspace.',
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      _BrandMark(),
                      SizedBox(width: 13),
                      Text(
                        'EduManage',
                        style: TextStyle(
                          color: Color(0xFF17233C),
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'EduManage is a student management system built to make essential academic administration clear, connected and accessible. Administrators can manage student and faculty profiles, record attendance, and track academic results from one responsive workspace.',
                    style: TextStyle(
                      color: Color(0xFF526176),
                      height: 1.7,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Included features',
                    style: TextStyle(
                        color: Color(0xFF17233C),
                        fontWeight: FontWeight.w800,
                        fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  const _FeatureLine(text: 'Student and teacher profile management'),
                  const _FeatureLine(text: 'Attendance recording with date and status'),
                  const _FeatureLine(text: 'Student scores with calculated letter grades'),
                  const _FeatureLine(text: 'Persistent local storage for Android and Web'),
                  const _FeatureLine(text: 'Responsive layouts for desktop and mobile'),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 8),
                  const Text(
                    'Built with Flutter and Dart  â€¢  EduManage demo edition',
                    style: TextStyle(color: Color(0xFF718096), fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
}

class _FeatureLine extends StatelessWidget {
  const _FeatureLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.check_circle,
                size: 18, color: Color(0xFF15803D)),
            const SizedBox(width: 10),
            Expanded(child: Text(text)),
          ],
        ),
      );
}


