import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/utils/context_extensions.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    required this.name,
    this.imageUrl,
    this.size = AppDimensions.avatarMd,
    super.key,
  });

  final String name;
  final String? imageUrl;
  final double size;

  String get _initials {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final String first = parts.first.characters.first;
    final String last = parts.length > 1 ? parts.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: name,
      image: true,
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: context.colors.secondaryContainer,
        foregroundImage: imageUrl == null ? null : NetworkImage(imageUrl!),
        child: Text(
          _initials,
          style: context.textStyles.labelMedium?.copyWith(
            color: context.colors.onSecondaryContainer,
          ),
        ),
      ),
    );
  }
}
