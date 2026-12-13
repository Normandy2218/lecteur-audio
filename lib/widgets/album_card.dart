import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';

import 'package:melodia/theme/glassmorphism.dart';

/// A square glassmorphic card for displaying an album in a grid layout.
///
/// Shows album artwork (via [QueryArtworkWidget]), the album name, and
/// the artist name, all styled with a frosted-glass overlay.
class AlbumCard extends StatelessWidget {
  final String albumName;
  final String artistName;
  final int albumId;
  final int songCount;
  final VoidCallback? onTap;

  const AlbumCard({
    super.key,
    required this.albumName,
    required this.artistName,
    required this.albumId,
    this.songCount = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;

    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        borderRadius: 18,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Album artwork ────────────────────────────────
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: double.infinity,
                    child: QueryArtworkWidget(
                      id: albumId,
                      type: ArtworkType.ALBUM,
                      artworkBorder: BorderRadius.circular(12),
                      artworkWidth: double.infinity,
                      artworkHeight: double.infinity,
                      artworkFit: BoxFit.cover,
                      nullArtworkWidget: _fallbackArt(primary, isDark),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // ── Album name ───────────────────────────────────
              Text(
                albumName,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),

              // ── Artist & song count ──────────────────────────
              Row(
                children: [
                  Expanded(
                    child: Text(
                      artistName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark ? Colors.white54 : Colors.black45,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (songCount > 0)
                    Text(
                      '$songCount songs',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isDark ? Colors.white38 : Colors.black38,
                        fontSize: 10,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Gradient placeholder shown when no artwork is available.
  Widget _fallbackArt(Color primary, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primary.withOpacity(0.35),
            primary.withOpacity(0.10),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.album_rounded,
          size: 40,
          color: primary.withOpacity(0.5),
        ),
      ),
    );
  }
}
