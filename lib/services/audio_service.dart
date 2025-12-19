import 'package:audioplayers/audioplayers.dart';

class AudioService {
  final AudioPlayer _audioPlayer = AudioPlayer();

  Future<void> playAlarmLoop() async {
    // Determine source. Using a default asset.
    // Ensure you have added 'assets/sounds/alarm.mp3' to pubspec and folder.
    // For now we try to play a default system sound or just continue if file missing.
    // Since we need to be offline and self-contained, we should assume an asset exists.
    // Logic: Set source to asset, set release mode to loop, resume.
    
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      // Ensure volume is acceptable (1.0 = max for player, but device volume is system controlled)
      await _audioPlayer.setVolume(1.0);
      await _audioPlayer.setSource(AssetSource('sounds/alarm.mp3')); 
      await _audioPlayer.resume();
    } catch (e) {
      debugPrint("Error playing alarm sound: $e");
    }
  }

  Future<void> stopAlarm() async {
    await _audioPlayer.stop();
  }
}
