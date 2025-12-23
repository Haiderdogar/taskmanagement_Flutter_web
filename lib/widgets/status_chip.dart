import 'package:flutter/material.dart';

class StatusChip extends StatelessWidget {
  final String status;
  final Color? color;
  final bool isSmall;

  const StatusChip({
    super.key,
    required this.status,
    this.color,
    this.isSmall = false,
  });

  Color get _statusColor {
    if (color != null) return color!;
    
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFF97316);
      case 'in progress':
        return const Color(0xFF3B82F6);
      case 'completed':
        return const Color(0xFF4ADE80);
      case 'admin':
        return const Color(0xFF3B82F6);
      case 'member':
        return const Color(0xFF4ADE80);
      case 'active':
        return const Color(0xFF4ADE80);
      case 'inactive':
        return Colors.red;
      default:
        return const Color(0xFF6B7280);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? 6 : 8,
        vertical: isSmall ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: _statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _statusColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: _statusColor,
          fontSize: isSmall ? 10 : 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
