import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:melodia/providers/audio_provider.dart';

/// A glassmorphic equalizer screen presented as a modal bottom sheet.
///
/// Features a master on/off toggle, a preset selector, five vertical frequency
/// band sliders (60 Hz – 14 kHz), and toggles for bass boost & virtualizer.
class EqualizerScreen extends StatefulWidget {
  const EqualizerScreen({super.key});

  @override
  State<EqualizerScreen> createState() => _EqualizerScreenState();
}

class _EqualizerScreenState extends State<EqualizerScreen> {
  /// Whether the equalizer is active.
  bool _enabled = false;

  /// Currently selected preset name.
  String _selectedPreset = 'Normal';

  /// Available EQ presets.
  static const List<String> _presets = [
    'Normal',
    'Pop',
    'Rock',
    'Jazz',
    'Classical',
    'Bass Boost',
    'Treble Boost',
    'Vocal',
    'Hip-Hop',
  ];

  /// Frequency band labels.
  static const List<String> _bandLabels = [
    '60Hz',
    '230Hz',
    '910Hz',
    '3.6kHz',
    '14kHz',
  ];

  /// Preset gain values for each band (range: -12 to +12 dB).
  static const Map<String, List<double>> _presetValues = {
    'Normal': [0, 0, 0, 0, 0],
    'Pop': [1, 4, 6, 4, 1],
    'Rock': [5, 3, -1, 3, 5],
    'Jazz': [3, 1, -2, 1, 4],
    'Classical': [-2, -1, 0, 3, 5],
    'Bass Boost': [8, 5, 0, 0, 0],
    'Treble Boost': [0, 0, 0, 5, 8],
    'Vocal': [-2, 0, 5, 4, 1],
    'Hip-Hop': [6, 4, 0, 2, 4],
  };

  /// Current gain levels per band (-12 … +12).
  late List<double> _bands;

  /// Bass boost toggle.
  bool _bassBoost = false;

  /// Virtualizer toggle.
  bool _virtualizer = false;

  @override
  void initState() {
    super.initState();
    _bands = List<double>.from(_presetValues[_selectedPreset]!);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Applies a preset and updates the sliders.
  void _applyPreset(String preset) {
    setState(() {
      _selectedPreset = preset;
      _bands = List<double>.from(_presetValues[preset]!);
    });
  }

  /// Updates a single band value.
  void _onBandChanged(int index, double value) {
    setState(() {
      _bands[index] = value;
      // If the user manually adjusts bands, mark as Custom unless it still
      // matches a preset.
      _selectedPreset = _matchingPreset() ?? 'Custom';
    });
  }

  /// Returns the name of a preset that exactly matches the current band values,
  /// or null if none matches.
  String? _matchingPreset() {
    for (final entry in _presetValues.entries) {
      bool match = true;
      for (int i = 0; i < _bands.length; i++) {
        if ((_bands[i] - entry.value[i]).abs() > 0.5) {
          match = false;
          break;
        }
      }
      if (match) return entry.key;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A0533).withOpacity(0.88),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              // Drag handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              // Title
              const Text(
                'Equalizer',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 20),
              // Enable toggle
              _buildEnableToggle(),
              const SizedBox(height: 16),
              // Preset selector
              _buildPresetSelector(),
              const SizedBox(height: 24),
              // Frequency band sliders
              Expanded(child: _buildBandSliders()),
              const SizedBox(height: 12),
              // Bass boost & virtualizer
              _buildExtraToggles(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Enable Toggle
  // ---------------------------------------------------------------------------

  Widget _buildEnableToggle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Enable Equalizer',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Switch(
                  value: _enabled,
                  onChanged: (val) => setState(() => _enabled = val),
                  activeColor: const Color(0xFFA855F7),
                  activeTrackColor:
                      const Color(0xFFA855F7).withOpacity(0.4),
                  inactiveThumbColor: Colors.white38,
                  inactiveTrackColor: Colors.white.withOpacity(0.1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Preset Selector
  // ---------------------------------------------------------------------------

  Widget _buildPresetSelector() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        scrollDirection: Axis.horizontal,
        itemCount: _presets.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final preset = _presets[index];
          final isActive = preset == _selectedPreset;

          return GestureDetector(
            onTap: _enabled ? () => _applyPreset(preset) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isActive
                    ? const Color(0xFFA855F7).withOpacity(0.3)
                    : Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive
                      ? const Color(0xFFA855F7).withOpacity(0.6)
                      : Colors.white.withOpacity(0.1),
                ),
              ),
              child: Center(
                child: Text(
                  preset,
                  style: TextStyle(
                    color: isActive
                        ? const Color(0xFFD8B4FE)
                        : _enabled
                            ? Colors.white70
                            : Colors.white30,
                    fontSize: 13,
                    fontWeight:
                        isActive ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Band Sliders
  // ---------------------------------------------------------------------------

  Widget _buildBandSliders() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(_bandLabels.length, (i) {
          return _buildSingleBandSlider(i);
        }),
      ),
    );
  }

  Widget _buildSingleBandSlider(int index) {
    final value = _bands[index];

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // dB label
        Text(
          '${value.round()} dB',
          style: TextStyle(
            color: _enabled ? Colors.white70 : Colors.white30,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        // Vertical slider in a glass track
        Expanded(
          child: RotatedBox(
            quarterTurns: -1,
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 6,
                activeTrackColor: _enabled
                    ? const Color(0xFFA855F7)
                    : Colors.white24,
                inactiveTrackColor: Colors.white.withOpacity(0.08),
                thumbColor: _enabled
                    ? const Color(0xFFD8B4FE)
                    : Colors.white38,
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 8,
                ),
                overlayColor:
                    const Color(0xFFA855F7).withOpacity(0.15),
                trackShape: const RoundedRectSliderTrackShape(),
              ),
              child: Slider(
                value: value,
                min: -12,
                max: 12,
                divisions: 24,
                onChanged: _enabled
                    ? (v) => _onBandChanged(index, v)
                    : null,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Frequency label
        Text(
          _bandLabels[index],
          style: TextStyle(
            color: _enabled ? Colors.white54 : Colors.white24,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Bass Boost & Virtualizer
  // ---------------------------------------------------------------------------

  Widget _buildExtraToggles() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Column(
              children: [
                // Bass Boost
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.speaker_rounded,
                            color: _enabled ? Colors.white70 : Colors.white30,
                            size: 20),
                        const SizedBox(width: 10),
                        Text(
                          'Bass Boost',
                          style: TextStyle(
                            color:
                                _enabled ? Colors.white : Colors.white38,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Switch(
                      value: _bassBoost,
                      onChanged: _enabled
                          ? (val) => setState(() => _bassBoost = val)
                          : null,
                      activeColor: const Color(0xFFA855F7),
                      activeTrackColor:
                          const Color(0xFFA855F7).withOpacity(0.4),
                      inactiveThumbColor: Colors.white38,
                      inactiveTrackColor:
                          Colors.white.withOpacity(0.1),
                    ),
                  ],
                ),
                Divider(
                    color: Colors.white.withOpacity(0.06), height: 1),
                // Virtualizer
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.surround_sound_rounded,
                            color: _enabled ? Colors.white70 : Colors.white30,
                            size: 20),
                        const SizedBox(width: 10),
                        Text(
                          'Virtualizer',
                          style: TextStyle(
                            color:
                                _enabled ? Colors.white : Colors.white38,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Switch(
                      value: _virtualizer,
                      onChanged: _enabled
                          ? (val) => setState(() => _virtualizer = val)
                          : null,
                      activeColor: const Color(0xFFA855F7),
                      activeTrackColor:
                          const Color(0xFFA855F7).withOpacity(0.4),
                      inactiveThumbColor: Colors.white38,
                      inactiveTrackColor:
                          Colors.white.withOpacity(0.1),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
