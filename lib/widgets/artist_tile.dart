import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';

import 'package:melodia/theme/glassmorphism.dart';

/// A glassmorphic list tile for displaying an artist.
///
/// Shows a circular avatar (album art of first song or initials fallback),
/// the artist name, and the number of songs / albums.
class ArtistTile extends StatelessWidget {
  final String artistName;
  final int songCount;
  final int albumCount;
  final int artistId;
  final VoidCallback? onTap;

  const ArtistTile({
    super.key,
    required this.artistName,
    this.songCount = 0,
    this.albumCount = 0,
    this.artistId = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassContainer(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                // ── Circular avatar ────────────────────────────
                _buildAvatar(context, primary, isDark),
                const SizedBox(width: 14),

                // ── Name & stats ───────────────────────────────
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        artistName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark ? Colors.white54 : Colors.black45,
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Trailing chevron ───────────────────────────
                Icon(
                  Icons.chevron_right_rounded,
                  color: isDark ? Colors.white30 : Colors.black26,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Formats the subtitle text from available stats.
  String get _subtitle {
    final parts = <String>[];
    if (songCount > 0) parts.add('$songCount songs');
    if (albumCount > 0) parts.add('$albumCount albums');
    return parts.isNotEmpty ? parts.join(' · ') : 'Artist';
  }

  /// Circular avatar: tries QueryArtworkWidget, falls back to initials.
  Widget _buildAvatar(BuildContext context, Color primary, bool isDark) {
    return ClipOval(
      child: SizedBox(
        width: 50,
        height: 50,
        child: artistId > 0
            ? QueryArtworkWidget(
                id: artistId,
                type: ArtworkType.ARTIST,
                artworkBorder: BorderRadius.circular(25),
                artworkWidth: 50,
                artworkHeight: 50,
                nullArtworkWidget: _initialsAvatar(primary, isDark),
              )
            : _initialsAvatar(primary, isDark),
      ),
    );
  }

  /// Gradient circle with the artist's first letter.
  Widget _initialsAvatar(Color primary, bool isDark) {
    final initial =
        artistName.isNotEmpty ? artistName[0].toUpperCase() : '?';

    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primary.withOpacity(0.35),
            primary.withOpacity(0.12),
          ],
        ),
        border: Border.all(
          color: primary.withOpacity(0.3),
        ),
      ),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: primary.withOpacity(0.8),
          ),
        ),
      ),
    );
  }
}
