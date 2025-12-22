import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:io';

class AudioService {
  static final AudioPlayer _audioPlayer = AudioPlayer();
  static bool _isInitialized = false;

  /// Initialize the audio service
  static Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.stop);
      _isInitialized = true;
    } catch (e) {
      print('Error initializing audio service: $e');
    }
  }

  /// Play welcome greeting audio
  static Future<void> playWelcomeGreeting() async {
    try {
      await initialize();
      
      // Try the alternative method first
      print('AudioService: Attempting to play helloboss.wav (alternative method)');
      await _playCustomAudioAlternative();
      
    } catch (e) {
      print('Error playing welcome greeting: $e');
      // Fallback to system sound
      await _playSystemSound();
    }
  }

  /// Check if custom audio file exists
  static Future<bool> _hasCustomAudioFile() async {
    try {
      // Check for audio file in assets
      final audioFile = File('assets/audio/helloboss.wav');
      return await audioFile.exists();
    } catch (e) {
      return false;
    }
  }

  /// Play custom audio file (alternative method)
  static Future<void> _playCustomAudioAlternative() async {
    try {
      print('AudioService: Playing helloboss.wav (alternative method)');
      
      // Create a new audio player instance for this playback
      final player = AudioPlayer();
      
      // Set volume to maximum
      await player.setVolume(1.0);
      
      // Play from assets
      await player.play(AssetSource('audio/helloboss.wav'));
      print('AudioService: Alternative audio playback started');
      
      // Don't wait for completion - let it play in background
      // The welcome screen will handle timing
      
    } catch (e) {
      print('Error playing custom audio (alternative): $e');
      // Fallback to system sound
      await _playSystemSound();
    }
  }

  /// Play custom audio file
  static Future<void> _playCustomAudio() async {
    try {
      print('AudioService: Playing helloboss.wav from assets');
      
      // Set volume to ensure it's audible
      await _audioPlayer.setVolume(1.0);
      
      // Set release mode to keep playing until manually stopped
      await _audioPlayer.setReleaseMode(ReleaseMode.stop);
      
      // Play from assets
      await _audioPlayer.play(AssetSource('audio/helloboss.wav'));
      print('AudioService: Audio playback started successfully');
      
      // Wait for the audio to complete playing
      await _audioPlayer.onPlayerComplete.first;
      print('AudioService: Audio playback completed');
      
    } catch (e) {
      print('Error playing custom audio: $e');
      // Fallback to system sound
      await _playSystemSound();
    }
  }

  /// Play system sound as fallback
  static Future<void> _playSystemSound() async {
    try {
      print('AudioService: Playing system sound as fallback');
      await SystemSound.play(SystemSoundType.alert);
      print('AudioService: System sound played successfully');
    } catch (e) {
      print('Error playing system sound: $e');
    }
  }

  /// Play audio from file path
  static Future<void> playFromFile(String filePath) async {
    try {
      await initialize();
      await _audioPlayer.play(DeviceFileSource(filePath));
    } catch (e) {
      print('Error playing audio from file: $e');
    }
  }

  /// Play audio from URL
  static Future<void> playFromUrl(String url) async {
    try {
      await initialize();
      await _audioPlayer.play(UrlSource(url));
    } catch (e) {
      print('Error playing audio from URL: $e');
    }
  }

  /// Stop current audio
  static Future<void> stop() async {
    try {
      await _audioPlayer.stop();
    } catch (e) {
      print('Error stopping audio: $e');
    }
  }

  /// Set volume (0.0 to 1.0)
  static Future<void> setVolume(double volume) async {
    try {
      await _audioPlayer.setVolume(volume.clamp(0.0, 1.0));
    } catch (e) {
      print('Error setting volume: $e');
    }
  }

  /// Check audio file info
  static Future<void> checkAudioFileInfo() async {
    try {
      print('AudioService: Checking audio file info');
      await initialize();
      
      // Try to get duration
      final duration = await _audioPlayer.getDuration();
      print('AudioService: Audio file duration: $duration');
      
      // Try to play and get position
      await _audioPlayer.play(AssetSource('audio/helloboss.wav'));
      
      // Wait a bit and check position
      await Future.delayed(const Duration(milliseconds: 100));
      final position = await _audioPlayer.getCurrentPosition();
      print('AudioService: Current position: $position');
      
      // Stop the test
      await _audioPlayer.stop();
      
    } catch (e) {
      print('AudioService: Error checking audio file info: $e');
    }
  }

  /// Test audio file availability
  static Future<void> testAudioFile() async {
    try {
      print('AudioService: Testing audio file availability');
      await initialize();
      
      // Set volume to maximum
      await _audioPlayer.setVolume(1.0);
      
      // Set release mode to keep playing
      await _audioPlayer.setReleaseMode(ReleaseMode.stop);
      
      // Try to play the audio file
      await _audioPlayer.play(AssetSource('audio/helloboss.wav'));
      print('AudioService: Test audio playback started');
      
      // Wait for completion instead of stopping early
      await _audioPlayer.onPlayerComplete.first;
      print('AudioService: Test audio playback completed');
      
    } catch (e) {
      print('AudioService: Test audio playback failed: $e');
    }
  }

  /// Play specific sound effects for Shardul
  static Future<void> playSound(String soundType) async {
    try {
      await initialize();
      
      switch (soundType) {
        case 'mic_on':
          await SystemSound.play(SystemSoundType.click);
          break;
        case 'mic_off':
          await SystemSound.play(SystemSoundType.click);
          break;
        case 'voice_response_ready':
          await SystemSound.play(SystemSoundType.alert);
          break;
        case 'confirm_positive':
          await SystemSound.play(SystemSoundType.click);
          break;
        case 'task_created':
          await SystemSound.play(SystemSoundType.alert);
          break;
        default:
          await SystemSound.play(SystemSoundType.click);
      }
    } catch (e) {
      print('Error playing sound $soundType: $e');
    }
  }

  /// Play audio from assets with specific sound type
  static Future<void> playAssetSound(String assetPath) async {
    try {
      await initialize();
      await _audioPlayer.play(AssetSource(assetPath));
    } catch (e) {
      print('Error playing asset sound: $e');
      // Fallback to system sound
      await SystemSound.play(SystemSoundType.click);
    }
  }

  /// Dispose audio service
  static Future<void> dispose() async {
    try {
      await _audioPlayer.dispose();
      _isInitialized = false;
    } catch (e) {
      print('Error disposing audio service: $e');
    }
  }
}


