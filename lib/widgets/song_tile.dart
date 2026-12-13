import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:melodia/models/song.dart';

/// A glassmorphism list tile that displays a single [Song].
///
/// Shows circular album art, song title, artist name and an optional
/// trailing play button. Each tile has a frosted-glass background.
class SongTile extends StatelessWidget {
  /// The song data to display.
  final Song song;

  /// Called when the tile itself is tapped (e.g. navigate to detail).
  final VoidCallback? onTap;

  /// Called when the play button is pressed.
  final VoidCallback? onPlay;

  /// Called when the more options button is pressed.
  final VoidCallback? onMore;

  /// Whether to show the trailing play button.
  final bool showPlayButton;

  /// Index in the list – used for staggered animation timing.
  final int? index;

  const SongTile({
    super.key,
    required this.song,
    this.onTap,
    this.onPlay,
    this.onMore,
    this.showPlayButton = true,
    this.index,
  });

  /// Formats a [Duration] into mm:ss.
  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark
        ? Colors.white.withOpacity(0.06)
        : Colors.white.withOpacity(0.12);
    final borderColor = Colors.white.withOpacity(isDark ? 0.10 : 0.18);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor, width: 1),
              ),
              child: Row(
                children: [
                  // ── Album art ──
                  _buildAlbumArt(theme),

                  const SizedBox(width: 12),

                  // ── Title + artist ──
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          song.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${song.artist}  •  ${_formatDuration(song.duration)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withOpacity(0.55),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Play button ──
                  if (showPlayButton) ...[
                    const SizedBox(width: 8),
                    _buildPlayButton(theme),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Circular album art thumbnail with placeholder.
  Widget _buildAlbumArt(ThemeData theme) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.colorScheme.primary.withOpacity(0.25),
        border: Border.all(
          color: Colors.white.withOpacity(0.15),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: song.albumArtUri != null && song.albumArtUri!.isNotEmpty
          ? Image.network(
              song.albumArtUri!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _artPlaceholder(theme),
            )
          : _artPlaceholder(theme),
    );
  }

  /// Placeholder icon shown when album art is unavailable.
  Widget _artPlaceholder(ThemeData theme) {
    return Center(
      child: Icon(
        Icons.music_note_rounded,
        color: Colors.white.withOpacity(0.5),
        size: 22,
      ),
    );
  }

  /// Small circular play / arrow button.
  Widget _buildPlayButton(ThemeData theme) {
    return GestureDetector(
      onTap: onPlay,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.12),
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: const Center(
          child: Icon(
            Icons.play_arrow_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }
}
