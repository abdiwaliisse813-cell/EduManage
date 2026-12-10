import 'package:flutter/material.dart';

class PageHeading extends StatelessWidget {
  const PageHeading({
    required this.title,
    required this.description,
    this.action,
    super.key,
  });

  final String title;
  final String description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF17233C),
                      ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(color: Color(0xFF718096)),
                ),
              ],
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: 12),
            action!,
          ],
        ],
      ),
    );
  }
}

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({required this.name, this.size = 42, super.key});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final initials = parts.isEmpty
        ? '?'
        : parts.take(2).map((part) => part.characters.first).join();
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: const Color(0xFFE9EFFF),
      child: Text(
        initials.toUpperCase(),
        style: TextStyle(
          color: const Color(0xFF2457D6),
          fontSize: size * .29,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.label, required this.isPositive, super.key});

  final String label;
  final bool isPositive;

  @override
  Widget build(BuildContext context) {
    final foreground =
        isPositive ? const Color(0xFF15803D) : const Color(0xFFB45309);
    final background =
        isPositive ? const Color(0xFFE9F8EF) : const Color(0xFFFFF3DF);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
