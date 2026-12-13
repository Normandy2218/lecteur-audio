import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';

import 'package:melodia/models/playlist.dart';
import 'package:melodia/theme/glassmorphism.dart';

/// A glassmorphic list tile representing a single playlist.
///
/// Shows a square album art thumbnail, playlist name, song count, and
/// action buttons (play & more). All wrapped in a frosted-glass container.
class PlaylistTile extends StatelessWidget {
  final Playlist playlist;
  final VoidCallback? onTap;
  final VoidCallback? onPlay;
  final VoidCallback? onMore;

  const PlaylistTile({
    super.key,
    required this.playlist,
    this.onTap,
    this.onPlay,
    this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassContainer(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // ── Album art / Playlist cover ─────────────────
                _buildCover(context, isDark),
                const SizedBox(width: 14),

                // ── Title & subtitle ───────────────────────────
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        playlist.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${playlist.songCount} Songs',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark ? Colors.white54 : Colors.black45,
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Action buttons ─────────────────────────────
                _circularButton(
                  context,
                  Icons.play_arrow_rounded,
                  theme.colorScheme.primary,
                  onPlay,
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: isDark ? Colors.white54 : Colors.black45,
                    size: 20,
                  ),
                  onPressed: onMore,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Square album art with rounded corners. Falls back to a gradient icon
  /// when no songs are available to query artwork from.
  Widget _buildCover(BuildContext context, bool isDark) {
    final primary = Theme.of(context).colorScheme.primary;

    // If the playlist has songs we can try to show the first song's artwork.
    if (playlist.songs.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 55,
          height: 55,
          child: QueryArtworkWidget(
            id: playlist.songs.first.albumId ?? playlist.songs.first.id,
            type: ArtworkType.AUDIO,
            artworkBorder: BorderRadius.circular(12),
            artworkWidth: 55,
            artworkHeight: 55,
            nullArtworkWidget: _fallbackCover(primary, isDark),
          ),
        ),
      );
    }

    return _fallbackCover(primary, isDark);
  }

  Widget _fallbackCover(Color primary, bool isDark) {
    return Container(
      width: 55,
      height: 55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primary.withOpacity(0.3),
            primary.withOpacity(0.1),
          ],
        ),
        border: Border.all(
          color: primary.withOpacity(0.3),
        ),
      ),
      child: Icon(
        Icons.queue_music_rounded,
        color: primary.withOpacity(0.7),
        size: 26,
      ),
    );
  }

  Widget _circularButton(
    BuildContext context,
    IconData icon,
    Color color,
    VoidCallback? onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withOpacity(0.2),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }
}
