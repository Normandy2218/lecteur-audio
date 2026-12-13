import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:melodia/models/category.dart';
import 'package:melodia/models/song.dart';
import 'package:melodia/providers/audio_provider.dart';
import 'package:melodia/providers/library_provider.dart';
import 'package:melodia/screens/now_playing/now_playing_screen.dart';
import 'package:melodia/widgets/category_chip.dart';
import 'package:melodia/widgets/featured_card.dart';
import 'package:melodia/widgets/search_bar_widget.dart';
import 'package:melodia/widgets/song_tile.dart';

/// The main home screen of the Melodia music player.
///
/// Displays a greeting, search bar, featured "Today's Pick" card,
/// category chips, and a recently-played song list – all styled with
/// the purple glassmorphism aesthetic.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Currently selected category index (for visual feedback).
  int _selectedCategoryIndex = -1;

  // ────────────────────────────────────────────────────────────────────────
  // Greeting helper
  // ────────────────────────────────────────────────────────────────────────

  /// Returns a time-of-day greeting string.
  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  // ────────────────────────────────────────────────────────────────────────
  // Mock data  — replace with real data from providers / repositories.
  // ────────────────────────────────────────────────────────────────────────

  static const String _userName = 'Hitesh';

  static final List<Song> _recentlyPlayed = [
    const Song(
      id: 1,
      title: 'Blinding Lights',
      artist: 'The Weeknd',
      album: 'After Hours',
      duration: Duration(minutes: 3, seconds: 20),
      uri: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    ),
    const Song(
      id: 2,
      title: 'Peaches',
      artist: 'Justin Bieber',
      album: 'Justice',
      duration: Duration(minutes: 3, seconds: 18),
      uri: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
    ),
    const Song(
      id: 3,
      title: 'Levitating',
      artist: 'Dua Lipa',
      album: 'Future Nostalgia',
      duration: Duration(minutes: 3, seconds: 23),
      uri: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
    ),
    const Song(
      id: 4,
      title: 'Stay',
      artist: 'The Kid LAROI, Justin Bieber',
      album: 'F*CK LOVE 3',
      duration: Duration(minutes: 2, seconds: 21),
      uri: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
    ),
    const Song(
      id: 5,
      title: 'Heat Waves',
      artist: 'Glass Animals',
      album: 'Dreamland',
      duration: Duration(minutes: 3, seconds: 59),
      uri: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3',
    ),
  ];

  // ────────────────────────────────────────────────────────────────────────
  // Build
  // ────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Transparent scaffold so the parent gradient background shows through.
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Top bar ──
            SliverToBoxAdapter(child: _buildTopBar(context)),

            // ── Greeting ──
            SliverToBoxAdapter(child: _buildGreeting(context)),

            // ── Search bar ──
            SliverToBoxAdapter(child: _buildSearchBar()),

            // ── Featured card ──
            SliverToBoxAdapter(child: _buildFeaturedSection(context)),

            // ── Categories ──
            SliverToBoxAdapter(child: _buildCategoriesSection(context)),

            // ── Recently Played header ──
            SliverToBoxAdapter(child: _buildSectionHeader(context, 'Recently Played')),

            // ── Recently Played list ──
            Consumer<LibraryProvider>(
              builder: (context, library, _) {
                final songs = library.recentlyPlayed.isNotEmpty
                    ? library.recentlyPlayed
                    : (library.songs.isNotEmpty ? library.songs : _recentlyPlayed);
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList.builder(
                    itemCount: songs.length,
                    itemBuilder: (context, index) {
                      final song = songs[index];
                      return SongTile(
                        song: song,
                        index: index,
                        onTap: () {
                          final audio = context.read<AudioProvider>();
                          audio.setPlaylist(
                            songs,
                            startIndex: index,
                            playlistName: 'Chill Vibes',
                          );
                          library.addToRecentlyPlayed(song);
                          NowPlayingScreen.open(context);
                        },
                        onPlay: () {
                          final audio = context.read<AudioProvider>();
                          audio.setPlaylist(
                            songs,
                            startIndex: index,
                            playlistName: 'Chill Vibes',
                          );
                          library.addToRecentlyPlayed(song);
                        },
                      );
                    },
                  ),
                );
              },
            ),

            // Bottom padding so content doesn't hide behind a mini-player
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Section builders
  // ────────────────────────────────────────────────────────────────────────

  /// Top bar with hamburger menu, notification bell and user avatar.
  Widget _buildTopBar(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Row(
        children: [
          // Hamburger menu
          _glassIconButton(
            icon: Icons.menu_rounded,
            onTap: () {
              Scaffold.of(context).openDrawer();
            },
          ),

          const Spacer(),

          // Notification bell
          _glassIconButton(
            icon: Icons.notifications_none_rounded,
            onTap: () {},
          ),

          const SizedBox(width: 12),

          // User avatar
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.tertiary,
                ],
              ),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: const Center(
              child: Text(
                'A',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Greeting with the user's name and wave emoji.
  Widget _buildGreeting(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_greeting()}, $_userName 👋',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'What do you want to listen to today?',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  /// The custom search bar.
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: SearchBarWidget(
        onChanged: (query) {
          // Filter songs / navigate to search results
        },
        onFilterTap: () {
          // Open advanced filter bottom sheet
        },
      ),
    );
  }

  /// The "Today's Pick" featured card.
  Widget _buildFeaturedSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: FeaturedCard(
        label: "Today's Pick",
        title: 'Dreamy\nEscape',
        subtitle: 'Chill Vibes • 50 Songs',
        onPlay: () {
          final audio = context.read<AudioProvider>();
          audio.setPlaylist(
            _recentlyPlayed,
            startIndex: 0,
            playlistName: 'Chill Vibes',
          );
          NowPlayingScreen.open(context);
        },
        onTap: () {
          final audio = context.read<AudioProvider>();
          audio.setPlaylist(
            _recentlyPlayed,
            startIndex: 0,
            playlistName: 'Chill Vibes',
          );
          NowPlayingScreen.open(context);
        },
      ),
    );
  }

  /// Horizontal scrollable row of category chips.
  Widget _buildCategoriesSection(BuildContext context) {
    final categories = PredefinedCategories.all;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'Categories'),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cat = categories[index];
              return CategoryChip(
                category: cat,
                isSelected: _selectedCategoryIndex == index,
                onTap: () {
                  setState(() {
                    _selectedCategoryIndex =
                        _selectedCategoryIndex == index ? -1 : index;
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }

  /// Section header row with a title and "See All" action.
  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          GestureDetector(
            onTap: () {
              // Navigate to the full list / category screen
            },
            child: Text(
              'See All',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary.withOpacity(0.9),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Helpers
  // ────────────────────────────────────────────────────────────────────────

  /// Small circular glass icon button used in the top bar.
  Widget _glassIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.1),
          border: Border.all(
            color: Colors.white.withOpacity(0.18),
            width: 1,
          ),
        ),
        child: Icon(icon, color: Colors.white.withOpacity(0.85), size: 22),
      ),
    );
  }
}
