import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:marquee/marquee.dart';
import 'package:melodia/providers/audio_provider.dart';
import 'package:melodia/providers/library_provider.dart';
import 'package:melodia/models/song.dart';
import 'package:melodia/models/category.dart';
import 'package:melodia/theme/glassmorphism.dart';
import 'package:melodia/theme/app_theme.dart';
import 'package:melodia/screens/home/home_screen.dart';
import 'package:melodia/screens/library/library_screen.dart';
import 'package:melodia/screens/now_playing/now_playing_screen.dart';
import 'package:melodia/widgets/mini_player.dart';

// ═══════════════════════════════════════════════════════════════════════
//  MAIN SCREEN – scaffold with IndexedStack + glass bottom nav + mini player
// ═══════════════════════════════════════════════════════════════════════

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    _ExploreTab(),
    LibraryScreen(),
    _PremiumTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _currentIndex,
            children: _screens,
          ),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ─── Mini Player ──────────────────────────────────────
            const MiniPlayer(),
            // ─── Glass Bottom Nav ─────────────────────────────────
            _GlassBottomNav(
              currentIndex: _currentIndex,
              onTap: (i) => setState(() => _currentIndex = i),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
//  GLASS BOTTOM NAVIGATION BAR
// ═══════════════════════════════════════════════════════════════════════

class _GlassBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _GlassBottomNav({required this.currentIndex, required this.onTap});

  static const _items = [
    _NavItem(icon: Icons.home_rounded, label: 'Home'),
    _NavItem(icon: Icons.explore_rounded, label: 'Explore'),
    _NavItem(icon: Icons.library_music_rounded, label: 'Library'),
    _NavItem(icon: Icons.workspace_premium_rounded, label: 'Premium'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(
            left: 8,
            right: 8,
            top: 8,
            bottom: MediaQuery.of(context).padding.bottom + 8,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.black.withValues(alpha: 0.35)
                : Colors.white.withValues(alpha: 0.55),
            border: Border(
              top: BorderSide(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.white.withValues(alpha: 0.6),
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_items.length, (i) {
              final item = _items[i];
              final isActive = i == currentIndex;
              return _NavButton(
                icon: item.icon,
                label: item.label,
                isActive: isActive,
                onTap: () => onTap(i),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = AppTheme.primaryColor;
    final inactiveColor = isDark
        ? Colors.white.withValues(alpha: 0.5)
        : Colors.black.withValues(alpha: 0.4);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isActive ? 16 : 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isActive
              ? activeColor.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: isActive ? activeColor : inactiveColor,
            ),
            if (isActive) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: activeColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
//  MINI PLAYER
// ═══════════════════════════════════════════════════════════════════════

class _MiniPlayer extends StatelessWidget {
  const _MiniPlayer();

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioProvider>(
      builder: (context, audio, _) {
        final song = audio.currentSong;
        if (song == null) return const SizedBox.shrink();

        return GlassContainer(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          borderRadius: 16,
          blur: 18,
          opacity: 0.2,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                // Album art thumbnail
                _AlbumArtThumbnail(albumId: song.albumId),
                const SizedBox(width: 12),
                // Song info with marquee for long titles
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 18,
                        child: song.title.length > 25
                            ? Marquee(
                                text: song.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                                scrollAxis: Axis.horizontal,
                                blankSpace: 60,
                                velocity: 30,
                                pauseAfterRound: const Duration(seconds: 2),
                              )
                            : Text(
                                song.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        song.artist,
                        style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.color
                              ?.withValues(alpha: 0.7),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Favourite button
                IconButton(
                  icon: Icon(
                    audio.isFavourite(song.id)
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 20,
                    color: audio.isFavourite(song.id)
                        ? Colors.redAccent
                        : null,
                  ),
                  onPressed: () => audio.toggleFavourite(song.id),
                  visualDensity: VisualDensity.compact,
                ),
                // Play / Pause
                IconButton(
                  icon: Icon(
                    audio.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 28,
                    color: AppTheme.primaryColor,
                  ),
                  onPressed: audio.togglePlayPause,
                  visualDensity: VisualDensity.compact,
                ),
                // Next
                IconButton(
                  icon: const Icon(Icons.skip_next_rounded, size: 22),
                  onPressed: audio.next,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Small album art widget using on_audio_query.
class _AlbumArtThumbnail extends StatelessWidget {
  final int? albumId;
  const _AlbumArtThumbnail({this.albumId});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 44,
        height: 44,
        child: albumId != null
            ? QueryArtworkWidget(
                id: albumId!,
                type: ArtworkType.ALBUM,
                nullArtworkWidget: _placeholder(isDark),
                artworkBorder: BorderRadius.circular(10),
                artworkFit: BoxFit.cover,
              )
            : _placeholder(isDark),
      ),
    );
  }

  Widget _placeholder(bool isDark) => Container(
        color: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : AppTheme.primaryColor.withValues(alpha: 0.12),
        child: Icon(
          Icons.music_note_rounded,
          color: AppTheme.primaryColor.withValues(alpha: 0.6),
          size: 22,
        ),
      );
}

// ═══════════════════════════════════════════════════════════════════════
//  HOME TAB
// ═══════════════════════════════════════════════════════════════════════

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Consumer<LibraryProvider>(
      builder: (context, library, _) {
        return CustomScrollView(
          slivers: [
            // ─── Header ───────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Good ${_greeting()}',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark
                                ? Colors.white70
                                : Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Melodia',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    GlassContainer(
                      borderRadius: 14,
                      blur: 10,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Icon(
                          Icons.settings_rounded,
                          size: 22,
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // ─── Recently played section ──────────────────────────
            if (library.recentlyPlayed.isNotEmpty) ...[
              const SliverToBoxAdapter(
                child: _SectionTitle(title: 'Recently Played'),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 180,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: library.recentlyPlayed.length.clamp(0, 10),
                    itemBuilder: (context, i) {
                      final song = library.recentlyPlayed[i];
                      return _HorizontalSongCard(song: song);
                    },
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
            ],

            // ─── All songs section ────────────────────────────────
            const SliverToBoxAdapter(
              child: _SectionTitle(title: 'All Songs'),
            ),

            if (library.isLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (library.songs.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.music_off_rounded,
                        size: 64,
                        color: isDark ? Colors.white24 : Colors.black26,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No songs found',
                        style: TextStyle(
                          fontSize: 16,
                          color: isDark ? Colors.white54 : Colors.black45,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: library.scanLocalMusic,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Scan again'),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: library.songs.length,
                  itemBuilder: (context, i) {
                    final song = library.songs[i];
                    return _SongListTile(
                      song: song,
                      onTap: () {
                        final audio = context.read<AudioProvider>();
                        audio.setPlaylist(library.songs, startIndex: i);
                        library.addToRecentlyPlayed(song);
                      },
                    );
                  },
                ),
              ),

            // Bottom spacer for mini player + nav bar
            const SliverToBoxAdapter(child: SizedBox(height: 160)),
          ],
        );
      },
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }
}

// ═══════════════════════════════════════════════════════════════════════
//  EXPLORE TAB
// ═══════════════════════════════════════════════════════════════════════

class _ExploreTab extends StatelessWidget {
  const _ExploreTab();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // ─── Search bar ──────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Explore',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                GlassContainer(
                  borderRadius: 14,
                  blur: 8,
                  opacity: 0.1,
                  child: TextField(
                    onChanged: (q) =>
                        context.read<LibraryProvider>().search(q),
                    decoration: InputDecoration(
                      hintText: 'Search songs, artists, albums…',
                      prefixIcon: const Icon(Icons.search_rounded),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      hintStyle: TextStyle(
                        color: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.color
                            ?.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 24)),

        // ─── Categories grid ──────────────────────────────────────
        const SliverToBoxAdapter(
          child: _SectionTitle(title: 'Browse Categories'),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.2,
            ),
            itemCount: PredefinedCategories.all.length,
            itemBuilder: (context, i) {
              final cat = PredefinedCategories.all[i];
              return _CategoryCard(category: cat);
            },
          ),
        ),

        // ─── Search results ───────────────────────────────────────
        Consumer<LibraryProvider>(
          builder: (context, library, _) {
            if (library.searchQuery.isEmpty) {
              return const SliverToBoxAdapter(child: SizedBox.shrink());
            }
            final results = library.songs;
            if (results.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'No results for "${library.searchQuery}"',
                      style: TextStyle(
                        color: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.color
                            ?.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ),
              );
            }
            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
              sliver: SliverList.builder(
                itemCount: results.length,
                itemBuilder: (context, i) {
                  final song = results[i];
                  return _SongListTile(
                    song: song,
                    onTap: () {
                      context
                          .read<AudioProvider>()
                          .setPlaylist(results, startIndex: i);
                      context
                          .read<LibraryProvider>()
                          .addToRecentlyPlayed(song);
                    },
                  );
                },
              ),
            );
          },
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 160)),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Category category;
  const _CategoryCard({required this.category});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 14,
      blur: 8,
      opacity: 0.1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            // Category tap – could filter by genre in a real app.
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: category.color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(category.icon, color: category.color, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    category.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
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
}

// ═══════════════════════════════════════════════════════════════════════
//  LIBRARY TAB
// ═══════════════════════════════════════════════════════════════════════

class _LibraryTab extends StatelessWidget {
  const _LibraryTab();

  @override
  Widget build(BuildContext context) {
    return Consumer2<LibraryProvider, AudioProvider>(
      builder: (context, library, audio, _) {
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Library',
                      style:
                          TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        // Sort dropdown
                        PopupMenuButton<SongSortOrder>(
                          icon: const Icon(Icons.sort_rounded),
                          onSelected: library.setSortOrder,
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: SongSortOrder.title,
                              child: Text('Sort by Title'),
                            ),
                            PopupMenuItem(
                              value: SongSortOrder.artist,
                              child: Text('Sort by Artist'),
                            ),
                            PopupMenuItem(
                              value: SongSortOrder.album,
                              child: Text('Sort by Album'),
                            ),
                            PopupMenuItem(
                              value: SongSortOrder.dateAdded,
                              child: Text('Sort by Date'),
                            ),
                          ],
                        ),
                        // Add playlist
                        IconButton(
                          icon: const Icon(Icons.add_rounded),
                          onPressed: () =>
                              _showCreatePlaylistDialog(context, library),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // ─── Stats row ────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _StatChip(
                      label: '${library.allSongs.length} Songs',
                      icon: Icons.music_note_rounded,
                    ),
                    const SizedBox(width: 8),
                    _StatChip(
                      label: '${library.albums.length} Albums',
                      icon: Icons.album_rounded,
                    ),
                    const SizedBox(width: 8),
                    _StatChip(
                      label: '${library.artists.length} Artists',
                      icon: Icons.person_rounded,
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),

            // ─── Playlists ────────────────────────────────────────
            if (library.playlists.isNotEmpty) ...[
              const SliverToBoxAdapter(
                child: _SectionTitle(title: 'Playlists'),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 130,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: library.playlists.length,
                    itemBuilder: (context, i) {
                      final pl = library.playlists[i];
                      return _PlaylistCard(playlist: pl);
                    },
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
            ],

            // ─── Favourites section ───────────────────────────────
            if (audio.favouriteSongIds.isNotEmpty) ...[
              const SliverToBoxAdapter(
                child: _SectionTitle(title: 'Favourites'),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: _favouriteSongs(library, audio).length,
                  itemBuilder: (context, i) {
                    final favSongs = _favouriteSongs(library, audio);
                    final song = favSongs[i];
                    return _SongListTile(
                      song: song,
                      onTap: () {
                        audio.setPlaylist(favSongs, startIndex: i);
                        library.addToRecentlyPlayed(song);
                      },
                    );
                  },
                ),
              ),
            ],

            const SliverToBoxAdapter(child: SizedBox(height: 160)),
          ],
        );
      },
    );
  }

  List<Song> _favouriteSongs(LibraryProvider lib, AudioProvider audio) {
    return lib.allSongs
        .where((s) => audio.favouriteSongIds.contains(s.id))
        .toList();
  }

  void _showCreatePlaylistDialog(
      BuildContext context, LibraryProvider library) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Playlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Playlist name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                library.createPlaylist(controller.text.trim());
                Navigator.pop(ctx);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final IconData icon;
  const _StatChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassCard(
        borderRadius: 12,
        blur: 8,
        opacity: 0.1,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppTheme.primaryColor),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaylistCard extends StatelessWidget {
  final dynamic playlist; // Playlist model
  const _PlaylistCard({required this.playlist});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 14,
      blur: 8,
      opacity: 0.12,
      margin: const EdgeInsets.only(right: 12),
      width: 140,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.queue_music_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(height: 12),
          Text(
            playlist.name as String,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            '${playlist.songCount} songs',
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.color
                  ?.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
//  PREMIUM TAB
// ═══════════════════════════════════════════════════════════════════════

class _PremiumTab extends StatelessWidget {
  const _PremiumTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 160),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Premium',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),

          // Feature card
          GlassCard(
            borderRadius: 20,
            blur: 14,
            opacity: 0.15,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppTheme.primaryColor,
                        AppTheme.tertiaryColor,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.workspace_premium_rounded,
                      color: Colors.white, size: 28),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Melodia Premium',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Unlock lossless audio, offline downloads, '
                  'unlimited skips and an ad-free experience.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {},
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Start Free Trial',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Features list
          ...[
            _PremiumFeature(
              icon: Icons.high_quality_rounded,
              title: 'Lossless Audio',
              description: 'Listen in studio-quality FLAC and Hi-Res.',
            ),
            _PremiumFeature(
              icon: Icons.download_rounded,
              title: 'Offline Mode',
              description: 'Download songs and listen anywhere.',
            ),
            _PremiumFeature(
              icon: Icons.block_rounded,
              title: 'No Ads',
              description: 'Enjoy uninterrupted music, always.',
            ),
            _PremiumFeature(
              icon: Icons.skip_next_rounded,
              title: 'Unlimited Skips',
              description: 'Skip as many songs as you want.',
            ),
          ],
        ],
      ),
    );
  }
}

class _PremiumFeature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _PremiumFeature({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 14,
      blur: 6,
      opacity: 0.08,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.primaryColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.color
                        ?.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
//  SHARED WIDGETS
// ═══════════════════════════════════════════════════════════════════════

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _SongListTile extends StatelessWidget {
  final Song song;
  final VoidCallback onTap;
  const _SongListTile({required this.song, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioProvider>();
    final isNowPlaying = audio.currentSong?.id == song.id;

    return GlassContainer(
      borderRadius: 14,
      blur: isNowPlaying ? 10 : 6,
      opacity: isNowPlaying ? 0.2 : 0.06,
      margin: const EdgeInsets.only(bottom: 8),
      borderColor: isNowPlaying
          ? AppTheme.primaryColor.withValues(alpha: 0.4)
          : null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                _AlbumArtThumbnail(albumId: song.albumId),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        song.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: isNowPlaying ? AppTheme.primaryColor : null,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${song.artist} • ${_formatDuration(song.duration)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.color
                              ?.withValues(alpha: 0.6),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (isNowPlaying)
                  Icon(
                    Icons.equalizer_rounded,
                    color: AppTheme.primaryColor,
                    size: 20,
                  ),
                IconButton(
                  icon: Icon(
                    audio.isFavourite(song.id)
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 18,
                    color: audio.isFavourite(song.id)
                        ? Colors.redAccent
                        : null,
                  ),
                  onPressed: () => audio.toggleFavourite(song.id),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final min = d.inMinutes;
    final sec = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$min:$sec';
  }
}

class _HorizontalSongCard extends StatelessWidget {
  final Song song;
  const _HorizontalSongCard({required this.song});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 14,
      blur: 8,
      opacity: 0.12,
      margin: const EdgeInsets.only(right: 12),
      width: 140,
      padding: const EdgeInsets.all(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          context.read<AudioProvider>().play(song: song);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 116,
                height: 90,
                child: song.albumId != null
                    ? QueryArtworkWidget(
                        id: song.albumId!,
                        type: ArtworkType.ALBUM,
                        nullArtworkWidget: _placeholder(context),
                        artworkBorder: BorderRadius.circular(10),
                        artworkFit: BoxFit.cover,
                      )
                    : _placeholder(context),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              song.title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              song.artist,
              style: TextStyle(
                fontSize: 10,
                color: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.color
                    ?.withValues(alpha: 0.6),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF2A2050), const Color(0xFF1A1535)]
              : [const Color(0xFFD4C5FF), const Color(0xFFE8DEFF)],
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Center(
        child: Icon(Icons.music_note_rounded, color: Colors.white54, size: 28),
      ),
    );
  }
}
