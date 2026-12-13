import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:marquee/marquee.dart';
import 'package:provider/provider.dart';

import 'package:melodia/models/song.dart';
import 'package:melodia/providers/audio_provider.dart';
import 'package:melodia/screens/now_playing/now_playing_screen.dart';

/// A compact mini player widget pinned to the bottom of the main screen.
///
/// Shows album art thumbnail, song title (scrolling marquee when overflowing),
/// artist name, and a play/pause button. A thin progress line is drawn at the
/// very top of the widget. Tapping expands into the full [NowPlayingScreen].
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  /// Standard height of the mini player container.
  static const double height = 65.0;

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioProvider>();
    final song = audio.currentSong;

    // Don't render anything when no song has been loaded.
    if (song == null) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () => NowPlayingScreen.open(context),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: const Color(0xFF1A0533).withOpacity(0.82),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(
                top: BorderSide(color: Colors.white.withOpacity(0.1)),
                left: BorderSide(color: Colors.white.withOpacity(0.06)),
                right: BorderSide(color: Colors.white.withOpacity(0.06)),
              ),
            ),
            child: Column(
              children: [
                // Thin progress indicator at the very top.
                _buildProgressLine(audio),
                // Main row content.
                Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Row(
                      children: [
                        // Album art thumbnail
                        _buildThumbnail(song),
                        const SizedBox(width: 12),
                        // Song title & artist
                        Expanded(child: _buildTrackInfo(song)),
                        const SizedBox(width: 8),
                        // Play/Pause
                        _buildPlayPauseButton(audio),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Sub-widgets
  // ---------------------------------------------------------------------------

  /// A 2px-high linear progress indicator.
  Widget _buildProgressLine(AudioProvider audio) {
    final total = audio.duration.inMilliseconds;
    final current = audio.position.inMilliseconds;
    final fraction = total > 0 ? (current / total).clamp(0.0, 1.0) : 0.0;

    return SizedBox(
      height: 2,
      child: LinearProgressIndicator(
        value: fraction,
        backgroundColor: Colors.white.withOpacity(0.06),
        valueColor:
            const AlwaysStoppedAnimation<Color>(Color(0xFFA855F7)),
        minHeight: 2,
      ),
    );
  }

  /// 46×46 rounded album art thumbnail with Hero animation.
  Widget _buildThumbnail(Song song) {
    return Hero(
      tag: 'album_art_${song.id}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 46,
          height: 46,
          child: _thumbnailImage(song),
        ),
      ),
    );
  }

  Widget _thumbnailImage(Song song) {
    if (song.albumArtUri != null && song.albumArtUri!.isNotEmpty) {
      return Image.network(
        song.albumArtUri!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _thumbnailPlaceholder(),
      );
    }
    return _thumbnailPlaceholder();
  }

  Widget _thumbnailPlaceholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFF4C1D95)],
        ),
      ),
      child: const Center(
        child: Icon(Icons.music_note_rounded, color: Colors.white54, size: 22),
      ),
    );
  }

  /// Song title (with marquee scrolling) and artist name.
  Widget _buildTrackInfo(Song song) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 20,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Measure whether the title fits in the available width.
              final textPainter = TextPainter(
                text: TextSpan(
                  text: song.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                maxLines: 1,
                textDirection: TextDirection.ltr,
              )..layout(maxWidth: double.infinity);

              if (textPainter.width > constraints.maxWidth) {
                // Text overflows → use marquee scrolling.
                return Marquee(
                  text: song.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  scrollAxis: Axis.horizontal,
                  blankSpace: 60,
                  velocity: 30,
                  pauseAfterRound: const Duration(seconds: 2),
                  startPadding: 0,
                  fadingEdgeStartFraction: 0.05,
                  fadingEdgeEndFraction: 0.1,
                );
              }

              return Text(
                song.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              );
            },
          ),
        ),
        const SizedBox(height: 2),
        Text(
          song.artist,
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 12,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  /// Circular play/pause button.
  Widget _buildPlayPauseButton(AudioProvider audio) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: audio.playPause,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.08),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
          ),
          child: Icon(
            audio.isPlaying
                ? Icons.pause_rounded
                : Icons.play_arrow_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
  }
}
