import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:melodia/models/category.dart';

/// A circular glassmorphism category chip displayed in a horizontal list.
///
/// Shows a category [icon] inside a frosted circle tinted with the category's
/// [color], and the [name] label below.
class CategoryChip extends StatelessWidget {
  /// The category data to display.
  final Category category;

  /// Called when this chip is tapped.
  final VoidCallback? onTap;

  /// Whether this chip is currently selected.
  final bool isSelected;

  const CategoryChip({
    super.key,
    required this.category,
    this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Circular glass icon container ──
            ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? category.color.withOpacity(0.35)
                        : (isDark
                            ? Colors.white.withOpacity(0.08)
                            : Colors.white.withOpacity(0.15)),
                    border: Border.all(
                      color: isSelected
                          ? category.color.withOpacity(0.6)
                          : Colors.white.withOpacity(isDark ? 0.12 : 0.2),
                      width: 1.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: category.color.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Icon(
                      category.icon,
                      color: isSelected
                          ? category.color
                          : (isDark
                              ? Colors.white.withOpacity(0.7)
                              : Colors.white.withOpacity(0.9)),
                      size: 26,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // ── Label text ──
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isSelected
                    ? category.color
                    : Colors.white.withOpacity(0.75),
                fontWeight:
                    isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
