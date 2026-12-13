import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';

import 'package:melodia/models/song.dart';
import 'package:melodia/providers/audio_provider.dart';
import 'package:melodia/services/audio_player_service.dart';
import 'package:melodia/theme/glassmorphism.dart';
import 'package:melodia/screens/now_playing/equalizer_screen.dart';


/// Full-screen Now Playing view with a rich glassmorphism aesthetic.
///
/// Displays album art, song metadata, a progress bar, playback controls, and a
/// bottom toolbar. The background is a deep purple gradient overlaid with blur
/// to give the entire screen a frosted-glass feel.
class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key});

  /// Pushes the screen as a full-screen modal bottom sheet / page route that
  /// slides up from the bottom of the viewport.
  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        transitionDuration: const Duration(milliseconds: 450),
        reverseTransitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, __, ___) => const NowPlayingScreen(),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          );
        },
      ),
    );
  }

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen>
    with SingleTickerProviderStateMixin {
  /// Controls the play/pause icon morphing animation.
  late final AnimationController _playPauseController;

  @override
  void initState() {
    super.initState();
    _playPauseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    // Sync animation with the current playback state on first build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final audio = context.read<AudioProvider>();
      if (audio.isPlaying) {
        _playPauseController.forward(from: 1.0);
      }
    });
  }

  @override
  void dispose() {
    _playPauseController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Returns a human-readable repeat mode label for the icon tooltip.
  String _repeatLabel(MelodiaRepeatMode mode) {
    switch (mode) {
      case MelodiaRepeatMode.off:
        return 'Repeat Off';
      case MelodiaRepeatMode.all:
        return 'Repeat All';
      case MelodiaRepeatMode.one:
        return 'Repeat One';
    }
  }

  /// Returns the matching icon for the current repeat mode.
  IconData _repeatIcon(MelodiaRepeatMode mode) {
    switch (mode) {
      case MelodiaRepeatMode.off:
        return Icons.repeat_rounded;
      case MelodiaRepeatMode.all:
        return Icons.repeat_rounded;
      case MelodiaRepeatMode.one:
        return Icons.repeat_one_rounded;
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioProvider>();
    final song = audio.currentSong;
    final size = MediaQuery.of(context).size;

    // Keep the animated icon in sync with the provider.
    if (audio.isPlaying) {
      _playPauseController.forward();
    } else {
      _playPauseController.reverse();
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1A0533),
              Color(0xFF2D1B69),
              Color(0xFF11001C),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // -- Top bar --
              _buildTopBar(context, audio),
              const SizedBox(height: 12),

              // -- Album Art --
              Expanded(
                flex: 5,
                child: Center(
                  child: _buildAlbumArt(context, song, size),
                ),
              ),

              // -- Song info --
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: _buildSongInfo(context, audio, song),
              ),
              const SizedBox(height: 16),

              // -- Progress bar --
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: _buildProgressBar(context, audio),
              ),
              const SizedBox(height: 12),

              // -- Playback controls --
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildPlaybackControls(context, audio),
              ),
              const SizedBox(height: 16),

              // -- Bottom toolbar --
              _buildBottomToolbar(context),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Top Bar
  // ---------------------------------------------------------------------------

  Widget _buildTopBar(BuildContext context, AudioProvider audio) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          // Down chevron – dismiss
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
            color: Colors.white70,
            onPressed: () => Navigator.of(context).pop(),
            tooltip: 'Dismiss',
          ),
          // Center title
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Now Playing',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Playlist • ${audio.currentPlaylistName ?? "All Songs"}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // More options
          IconButton(
            icon: const Icon(Icons.more_vert_rounded, size: 24),
            color: Colors.white70,
            onPressed: () => _showMoreOptions(context, audio),
            tooltip: 'More options',
          ),
        ],
      ),
    );
  }

  /// Shows a bottom sheet with additional track options.
  void _showMoreOptions(BuildContext context, AudioProvider audio) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                _optionTile(Icons.share_rounded, 'Share', () {
                  Navigator.pop(context);
                }),
                _optionTile(Icons.album_rounded, 'Go to Album', () {
                  Navigator.pop(context);
                }),
                _optionTile(Icons.person_rounded, 'Go to Artist', () {
                  Navigator.pop(context);
                }),
                _optionTile(Icons.info_outline_rounded, 'Song Info', () {
                  Navigator.pop(context);
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _optionTile(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(label, style: const TextStyle(color: Colors.white)),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  // ---------------------------------------------------------------------------
  // Album Art
  // ---------------------------------------------------------------------------

  Widget _buildAlbumArt(BuildContext context, Song? song, Size screenSize) {
    final artSize = screenSize.width * 0.75;

    return Hero(
      tag: 'album_art_${song?.id ?? 'none'}',
      child: Container(
        width: artSize,
        height: artSize,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            // Outer purple glow
            BoxShadow(
              color: const Color(0xFF7C3AED).withOpacity(0.35),
              blurRadius: 40,
              spreadRadius: 4,
            ),
            // Subtle dark shadow for depth
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Album art image or placeholder
              _albumImage(song),
              // Glass border overlay
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.15),
                    width: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Resolves the album artwork or renders a gradient placeholder.
  Widget _albumImage(Song? song) {
    if (song?.albumArtUri != null && song!.albumArtUri!.isNotEmpty) {
      return Image.network(
        song.albumArtUri!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _artPlaceholder(),
      );
    }
    return _artPlaceholder();
  }

  Widget _artPlaceholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF7C3AED),
            Color(0xFF4C1D95),
            Color(0xFF1E1B4B),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.music_note_rounded,
          size: 80,
          color: Colors.white.withOpacity(0.3),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Song Info
  // ---------------------------------------------------------------------------

  Widget _buildSongInfo(
      BuildContext context, AudioProvider audio, Song? song) {
    return Row(
      children: [
        // Title & artist
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                song?.title ?? 'No Song Playing',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                song?.artist ?? 'Unknown Artist',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.55),
                  fontSize: 15,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        // Favorite button
        IconButton(
          icon: Icon(
            audio.isFavorite(song) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            color: audio.isFavorite(song)
                ? const Color(0xFFEC4899)
                : Colors.white54,
          ),
          iconSize: 28,
          onPressed: song != null ? () => audio.toggleFavorite(song) : null,
          tooltip: 'Favorite',
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Progress Bar
  // ---------------------------------------------------------------------------

  Widget _buildProgressBar(BuildContext context, AudioProvider audio) {
    return ProgressBar(
      progress: audio.position,
      buffered: audio.bufferedPosition,
      total: audio.duration,
      onSeek: audio.seek,
      barHeight: 4,
      baseBarColor: Colors.white.withOpacity(0.12),
      progressBarColor: const Color(0xFFA855F7),
      bufferedBarColor: Colors.white.withOpacity(0.08),
      thumbColor: const Color(0xFFC084FC),
      thumbRadius: 7,
      thumbGlowRadius: 18,
      thumbGlowColor: const Color(0xFFA855F7).withOpacity(0.25),
      timeLabelTextStyle: TextStyle(
        color: Colors.white.withOpacity(0.55),
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      timeLabelPadding: 6,
    );
  }

  // ---------------------------------------------------------------------------
  // Playback Controls
  // ---------------------------------------------------------------------------

  Widget _buildPlaybackControls(BuildContext context, AudioProvider audio) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Shuffle
        IconButton(
          icon: Icon(
            Icons.shuffle_rounded,
            color: audio.isShuffleEnabled
                ? const Color(0xFFA855F7)
                : Colors.white54,
            size: 24,
          ),
          onPressed: audio.toggleShuffle,
          tooltip: audio.isShuffleEnabled ? 'Shuffle On' : 'Shuffle Off',
        ),

        // Previous
        IconButton(
          icon: const Icon(Icons.skip_previous_rounded,
              color: Colors.white, size: 36),
          onPressed: audio.playPrevious,
          tooltip: 'Previous',
        ),

        // Play / Pause – large glass button
        _buildPlayPauseButton(audio),

        // Next
        IconButton(
          icon: const Icon(Icons.skip_next_rounded,
              color: Colors.white, size: 36),
          onPressed: audio.playNext,
          tooltip: 'Next',
        ),

        // Repeat
        IconButton(
          icon: Icon(
            _repeatIcon(audio.repeatMode),
            color: audio.repeatMode != MelodiaRepeatMode.off
                ? const Color(0xFFA855F7)
                : Colors.white54,
            size: 24,
          ),
          onPressed: audio.cycleRepeatMode,
          tooltip: _repeatLabel(audio.repeatMode),
        ),
      ],
    );
  }

  /// Large circular play/pause button with a glassmorphic background.
  Widget _buildPlayPauseButton(AudioProvider audio) {
    return GestureDetector(
      onTap: audio.playPause,
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xCC7C3AED),
              Color(0xCC4C1D95),
            ],
          ),
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7C3AED).withOpacity(0.4),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: ClipOval(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Center(
              child: AnimatedIcon(
                icon: AnimatedIcons.play_pause,
                progress: _playPauseController,
                color: Colors.white,
                size: 36,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Bottom Toolbar
  // ---------------------------------------------------------------------------

  Widget _buildBottomToolbar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Queue / playlist
                IconButton(
                  icon: const Icon(Icons.queue_music_rounded, size: 22),
                  color: Colors.white60,
                  onPressed: () {
                    // Open queue sheet
                  },
                  tooltip: 'Queue',
                ),
                // Equalizer
                IconButton(
                  icon: const Icon(Icons.equalizer_rounded, size: 22),
                  color: Colors.white60,
                  onPressed: () => _openEqualizer(context),
                  tooltip: 'Equalizer',
                ),
                // Add to playlist
                IconButton(
                  icon: const Icon(Icons.playlist_add_rounded, size: 22),
                  color: Colors.white60,
                  onPressed: () {
                    // Add to playlist action
                  },
                  tooltip: 'Add to Playlist',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Opens the equalizer screen as a modal bottom sheet.
  void _openEqualizer(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FractionallySizedBox(
        heightFactor: 0.85,
        child: EqualizerScreen(),
      ),
    );
  }
}
