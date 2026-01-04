/// Reusable avatar widget.
/// Displays user initial in a circular avatar.
library;

import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  final String? username;
  final double size;
  final Color? backgroundColor;

  const UserAvatar({
    super.key,
    this.username,
    this.size = 40,
    this.backgroundColor,
  });

  String get initial => (username != null && username!.isNotEmpty) ? username![0].toUpperCase() : 'U';

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: backgroundColor ?? Theme.of(context).colorScheme.primary,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.4,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
