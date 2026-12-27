import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

/// Distinct audio + haptic + screen-reader announcements for scan results.
class ScanFeedbackService {
  ScanFeedbackService({AudioPlayer? player})
      : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  Future<void> playSuccess({
    required bool soundEnabled,
    required bool hapticsEnabled,
  }) async {
    if (hapticsEnabled) {
      await HapticFeedback.mediumImpact();
    }
    if (soundEnabled) {
      await _playAsset('audio/success.wav');
    }
  }

  Future<void> playDuplicate({
    required bool soundEnabled,
    required bool hapticsEnabled,
  }) async {
    if (hapticsEnabled) {
      await HapticFeedback.lightImpact();
      await Future<void>.delayed(const Duration(milliseconds: 90));
      await HapticFeedback.lightImpact();
    }
    if (soundEnabled) {
      await _playAsset('audio/duplicate.wav');
    }
  }

  Future<void> playError({
    required bool soundEnabled,
    required bool hapticsEnabled,
  }) async {
    if (hapticsEnabled) {
      await HapticFeedback.heavyImpact();
    }
    if (soundEnabled) {
      await _playAsset('audio/error.wav');
    }
  }

  Future<void> announce(BuildContext context, String message) async {
    if (!context.mounted) return;
    try {
      await SemanticsService.sendAnnouncement(
        View.of(context),
        message,
        Directionality.of(context),
      );
    } catch (_) {
      // Safe fallback when accessibility view is unavailable in tests.
    }
  }

  Future<void> _playAsset(String assetPath) async {
    try {
      await _player.stop();
      await _player.play(AssetSource(assetPath));
    } catch (_) {
      // Never break check-in flow if audio focus or codec is unavailable.
    }
  }

  void dispose() {
    _player.dispose();
  }
}
