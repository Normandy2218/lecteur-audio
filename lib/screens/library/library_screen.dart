import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:melodia/models/playlist.dart';
import 'package:melodia/providers/audio_provider.dart';
import 'package:melodia/providers/library_provider.dart';
import 'package:melodia/screens/now_playing/now_playing_screen.dart';
import 'package:melodia/theme/glassmorphism.dart';
import 'package:melodia/widgets/playlist_tile.dart';
import 'package:melodia/widgets/song_tile.dart';
import 'package:melodia/widgets/album_card.dart';
import 'package:melodia/widgets/artist_tile.dart';
import 'package:melodia/screens/library/create_playlist_dialog.dart';

/// My Library screen – tabbed view showing Playlists, Songs, Albums, Artists.
///
/// Features a large title header, glassmorphic pill-shaped tab bar, and
/// tab-specific content areas with full glass styling.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen>
    with SingleTickerProviderStateMixin {
  static const _tabs = ['Playlists', 'Songs', 'Albums', 'Artists'];
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GradientBackground(
      child: SafeArea(
        child: Column(
          children: [
            // ── Header row ──────────────────────────────────────
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Text(
                    'My Library',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const Spacer(),
                  _headerIcon(context, Icons.search_rounded, () {
                    // Could open a search overlay
                  }),
                  const SizedBox(width: 8),
                  _headerIcon(context, Icons.add_rounded, () {
                    showCreatePlaylistDialog(context);
                  }),
                ],
              ),
            ),

            // ── Tab bar ─────────────────────────────────────────
            _buildTabBar(context),
            const SizedBox(height: 12),

            // ── Content ─────────────────────────────────────────
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _tabContent(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Header icon button ──────────────────────────────────────────

  Widget _headerIcon(
      BuildContext context, IconData icon, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(isDark ? 0.08 : 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(isDark ? 0.12 : 0.2),
              ),
            ),
            child: Icon(icon, size: 20, color: isDark ? Colors.white70 : Colors.black54),
          ),
        ),
      ),
    );
  }

  // ─── Pill-shaped tab bar ─────────────────────────────────────────

  Widget _buildTabBar(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final isActive = index == _selectedTab;
          return _tabPill(context, _tabs[index], isActive, () {
            setState(() => _selectedTab = index);
          });
        },
      ),
    );
  }

  Widget _tabPill(
      BuildContext context, String label, bool isActive, VoidCallback onTap) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: isActive
                  ? primary.withOpacity(0.25)
                  : Colors.white.withOpacity(isDark ? 0.06 : 0.10),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isActive
                    ? primary.withOpacity(0.5)
                    : Colors.white.withOpacity(isDark ? 0.12 : 0.20),
                width: 1.2,
              ),
            ),
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive
                    ? primary
                    : (isDark ? Colors.white70 : Colors.black54),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── Tab content router ──────────────────────────────────────────

  Widget _tabContent(BuildContext context) {
    switch (_selectedTab) {
      case 0:
        return _PlaylistsTab(key: const ValueKey('playlists'));
      case 1:
        return _SongsTab(key: const ValueKey('songs'));
      case 2:
        return _AlbumsTab(key: const ValueKey('albums'));
      case 3:
        return _ArtistsTab(key: const ValueKey('artists'));
      default:
        return const SizedBox.shrink();
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════
// PLAYLISTS TAB
// ═══════════════════════════════════════════════════════════════════════

class _PlaylistsTab extends StatelessWidget {
  const _PlaylistsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LibraryProvider>();
    final playlists = provider.playlists;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: playlists.length + 1, // +1 for "Create New" card
      itemBuilder: (context, index) {
        if (index == 0) {
          return _createNewPlaylistCard(context, isDark, theme);
        }
        final playlist = playlists[index - 1];
        return PlaylistTile(
          playlist: playlist,
          onTap: () {
            if (playlist.songs.isNotEmpty) {
              context.read<AudioProvider>().setPlaylist(
                    playlist.songs,
                    startIndex: 0,
                    playlistName: playlist.name,
                  );
              NowPlayingScreen.open(context);
            }
          },
          onPlay: () {
            if (playlist.songs.isNotEmpty) {
              context.read<AudioProvider>().setPlaylist(
                    playlist.songs,
                    startIndex: 0,
                    playlistName: playlist.name,
                  );
              NowPlayingScreen.open(context);
            }
          },
          onMore: () {
            _showPlaylistOptions(context, playlist);
          },
        );
      },
    );
  }

  Widget _createNewPlaylistCard(
      BuildContext context, bool isDark, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => showCreatePlaylistDialog(context),
          child: Row(
            children: [
              // Plus icon
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.primary.withOpacity(0.4),
                  ),
                ),
                child: Icon(
                  Icons.add_rounded,
                  color: theme.colorScheme.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Create New Playlist',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Build your own collection',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark ? Colors.white54 : Colors.black45,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPlaylistOptions(BuildContext context, Playlist playlist) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF1A1530).withOpacity(0.9)
                  : Colors.white.withOpacity(0.85),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border.all(
                color: Colors.white.withOpacity(isDark ? 0.1 : 0.3),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  playlist.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                ),
                const SizedBox(height: 16),
                _optionTile(context, Icons.play_circle_outline_rounded,
                    'Play All', () => Navigator.pop(ctx)),
                _optionTile(context, Icons.edit_outlined, 'Rename', () {
                  Navigator.pop(ctx);
                }),
                _optionTile(context, Icons.delete_outline_rounded, 'Delete',
                    () {
                  context.read<LibraryProvider>().deletePlaylist(playlist.id);
                  Navigator.pop(ctx);
                }, isDestructive: true),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _optionTile(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDestructive
        ? Colors.redAccent
        : (isDark ? Colors.white70 : Colors.black87);

    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label, style: TextStyle(color: color)),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// SONGS TAB
// ═══════════════════════════════════════════════════════════════════════

class _SongsTab extends StatelessWidget {
  const _SongsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LibraryProvider>();
    final songs = provider.songs;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        // Sort button row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Row(
            children: [
              Text(
                '${songs.length} songs',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark ? Colors.white54 : Colors.black45,
                ),
              ),
              const Spacer(),
              _SortButton(
                currentSort: provider.sortOrder,
                onChanged: (order) => provider.setSortOrder(order),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        // Song list
        Expanded(
          child: songs.isEmpty
              ? _emptyState(context, 'No songs found', Icons.music_off_rounded)
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: songs.length,
                  itemBuilder: (context, index) {
                    return SongTile(
                      song: songs[index],
                      onTap: () {
                        context.read<AudioProvider>().setPlaylist(
                              songs,
                              startIndex: index,
                              playlistName: 'All Songs',
                            );
                        provider.addToRecentlyPlayed(songs[index]);
                        NowPlayingScreen.open(context);
                      },
                      onPlay: () {
                        context.read<AudioProvider>().setPlaylist(
                              songs,
                              startIndex: index,
                              playlistName: 'All Songs',
                            );
                        provider.addToRecentlyPlayed(songs[index]);
                      },
                      onMore: () {
                        // Show options
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Glass-styled sort dropdown button.
class _SortButton extends StatelessWidget {
  final SongSortOrder currentSort;
  final ValueChanged<SongSortOrder> onChanged;

  const _SortButton({required this.currentSort, required this.onChanged});

  String get _label {
    switch (currentSort) {
      case SongSortOrder.title:
        return 'Title';
      case SongSortOrder.artist:
        return 'Artist';
      case SongSortOrder.album:
        return 'Album';
      case SongSortOrder.dateAdded:
        return 'Date Added';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PopupMenuButton<SongSortOrder>(
      onSelected: onChanged,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: isDark
          ? const Color(0xFF241E3D).withOpacity(0.95)
          : Colors.white.withOpacity(0.95),
      offset: const Offset(0, 36),
      itemBuilder: (_) => [
        _sortItem(SongSortOrder.title, 'Title', context),
        _sortItem(SongSortOrder.artist, 'Artist', context),
        _sortItem(SongSortOrder.album, 'Album', context),
        _sortItem(SongSortOrder.dateAdded, 'Date Added', context),
      ],
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(isDark ? 0.06 : 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(isDark ? 0.12 : 0.2),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sort_rounded,
                    size: 16, color: isDark ? Colors.white54 : Colors.black45),
                const SizedBox(width: 6),
                Text(
                  _label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark ? Colors.white54 : Colors.black45,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PopupMenuEntry<SongSortOrder> _sortItem(
      SongSortOrder order, String label, BuildContext context) {
    final isSelected = order == currentSort;
    final primary = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopupMenuItem(
      value: order,
      child: Row(
        children: [
          if (isSelected) ...[
            Icon(Icons.check_rounded, size: 16, color: primary),
            const SizedBox(width: 8),
          ],
          Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? primary
                  : (isDark ? Colors.white70 : Colors.black87),
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// ALBUMS TAB
// ═══════════════════════════════════════════════════════════════════════

class _AlbumsTab extends StatelessWidget {
  const _AlbumsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LibraryProvider>();
    final albums = provider.albums;

    if (albums.isEmpty) {
      return _emptyState(context, 'No albums found', Icons.album_rounded);
    }

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemCount: albums.length,
      itemBuilder: (context, index) {
        final album = albums[index];
        return AlbumCard(
          albumName: album.album,
          artistName: album.artist ?? 'Unknown Artist',
          albumId: album.id,
          songCount: album.numOfSongs,
          onTap: () {
            // Navigate to album detail
          },
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// ARTISTS TAB
// ═══════════════════════════════════════════════════════════════════════

class _ArtistsTab extends StatelessWidget {
  const _ArtistsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LibraryProvider>();
    final artists = provider.artists;

    if (artists.isEmpty) {
      return _emptyState(context, 'No artists found', Icons.person_rounded);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: artists.length,
      itemBuilder: (context, index) {
        final artist = artists[index];
        return ArtistTile(
          artistName: artist.artist,
          songCount: artist.numberOfTracks ?? 0,
          albumCount: artist.numberOfAlbums ?? 0,
          artistId: artist.id,
          onTap: () {
            // Navigate to artist detail
          },
        );
      },
    );
  }
}

// ─── Shared empty state ────────────────────────────────────────────

Widget _emptyState(BuildContext context, String message, IconData icon) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 64, color: Colors.white.withOpacity(0.2)),
        const SizedBox(height: 16),
        Text(
          message,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: isDark ? Colors.white38 : Colors.black38,
              ),
        ),
      ],
    ),
  );
}
