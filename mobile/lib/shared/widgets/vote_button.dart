/// Vote button widget.
/// Displays vote icon with count and active state.
library;

import 'package:flutter/material.dart';

class VoteButton extends StatelessWidget {
  final IconData icon;
  final int count;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onPressed;
  final double iconSize;

  const VoteButton({
    super.key,
    required this.icon,
    required this.count,
    this.isActive = false,
    this.activeColor = Colors.orange,
    required this.onPressed,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? activeColor : Colors.grey[600];

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: iconSize, color: color),
            const SizedBox(width: 4),
            Text(
              count.toString(),
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
