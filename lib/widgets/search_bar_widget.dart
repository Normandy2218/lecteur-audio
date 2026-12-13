import 'dart:ui';

import 'package:flutter/material.dart';

/// A custom glassmorphism search bar with a leading search icon,
/// a text input field, and a trailing filter button.
///
/// The bar applies a frosted-glass effect via [BackdropFilter] and adapts
/// its colours to the current theme brightness.
class SearchBarWidget extends StatelessWidget {
  /// Called whenever the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user taps the search bar (useful to navigate to a
  /// dedicated search screen).
  final VoidCallback? onTap;

  /// Called when the filter / tune icon is pressed.
  final VoidCallback? onFilterTap;

  /// Hint text shown inside the text field.
  final String hintText;

  /// Optional external [TextEditingController].
  final TextEditingController? controller;

  /// Whether the search field is read-only (tap-to-navigate mode).
  final bool readOnly;

  const SearchBarWidget({
    super.key,
    this.onChanged,
    this.onTap,
    this.onFilterTap,
    this.hintText = 'Search songs, artists...',
    this.controller,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark
        ? Colors.white.withOpacity(0.08)
        : Colors.white.withOpacity(0.15);
    final borderColor = Colors.white.withOpacity(isDark ? 0.12 : 0.2);
    final iconColor = isDark
        ? Colors.white.withOpacity(0.6)
        : Colors.white.withOpacity(0.8);
    final hintStyle = theme.textTheme.bodyMedium?.copyWith(
      color: Colors.white.withOpacity(0.5),
    );

    return GestureDetector(
      onTap: readOnly ? onTap : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor, width: 1),
            ),
            child: Row(
              children: [
                // — Leading search icon
                Icon(Icons.search_rounded, color: iconColor, size: 22),
                const SizedBox(width: 12),

                // — Text field
                Expanded(
                  child: TextField(
                    controller: controller,
                    readOnly: readOnly,
                    onTap: onTap,
                    onChanged: onChanged,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                    ),
                    cursorColor: theme.colorScheme.primary,
                    decoration: InputDecoration(
                      hintText: hintText,
                      hintStyle: hintStyle,
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // — Trailing filter / tune icon
                GestureDetector(
                  onTap: onFilterTap,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.tune_rounded, color: iconColor, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
