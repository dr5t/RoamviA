import 'dart:async';
import 'dart:typed_data';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';


class SirenService {
  static final SirenService _instance = SirenService._internal();
  factory SirenService() => _instance;
  SirenService._internal();

  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  Timer? _loopTimer;

  bool get isPlaying => _isPlaying;

  
  
  Uint8List _generateSirenWav({int durationSeconds = 4, int sampleRate = 22050}) {
    final numSamples = sampleRate * durationSeconds;
    final samples = Float64List(numSamples);

    
    const minFreq = 600.0;
    const maxFreq = 1400.0;
    const sweepPeriod = 1.0; 

    for (int i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      
      final sweepPhase = (t % sweepPeriod) / sweepPeriod;
      final sweepValue = sweepPhase < 0.5
          ? sweepPhase * 2.0
          : 2.0 - sweepPhase * 2.0;
      final freq = minFreq + (maxFreq - minFreq) * sweepValue;

      
      samples[i] = sin(2.0 * pi * freq * t) * 0.9; 
    }

    
    final pcmData = Int16List(numSamples);
    for (int i = 0; i < numSamples; i++) {
      pcmData[i] = (samples[i] * 32767).round().clamp(-32768, 32767);
    }

    
    final pcmBytes = pcmData.buffer.asUint8List();
    final wavSize = 44 + pcmBytes.length;
    final wav = ByteData(wavSize);

    
    wav.setUint8(0, 0x52); 
    wav.setUint8(1, 0x49); 
    wav.setUint8(2, 0x46); 
    wav.setUint8(3, 0x46); 
    wav.setUint32(4, wavSize - 8, Endian.little); 
    wav.setUint8(8, 0x57);  
    wav.setUint8(9, 0x41);  
    wav.setUint8(10, 0x56); 
    wav.setUint8(11, 0x45); 

    
    wav.setUint8(12, 0x66); 
    wav.setUint8(13, 0x6D); 
    wav.setUint8(14, 0x74); 
    wav.setUint8(15, 0x20); 
    wav.setUint32(16, 16, Endian.little); 
    wav.setUint16(20, 1, Endian.little); 
    wav.setUint16(22, 1, Endian.little); 
    wav.setUint32(24, sampleRate, Endian.little); 
    wav.setUint32(28, sampleRate * 2, Endian.little); 
    wav.setUint16(32, 2, Endian.little); 
    wav.setUint16(34, 16, Endian.little); 

    
    wav.setUint8(36, 0x64); 
    wav.setUint8(37, 0x61); 
    wav.setUint8(38, 0x74); 
    wav.setUint8(39, 0x61); 
    wav.setUint32(40, pcmBytes.length, Endian.little);

    
    final wavBytes = wav.buffer.asUint8List();
    for (int i = 0; i < pcmBytes.length; i++) {
      wavBytes[44 + i] = pcmBytes[i];
    }

    return wavBytes;
  }

  
  Future<void> startSiren() async {
    if (_isPlaying) return;
    _isPlaying = true;

    try {
      final wavBytes = _generateSirenWav();

      
      await _player.setVolume(1.0);
      await _player.setReleaseMode(ReleaseMode.loop);

      
      await _player.play(BytesSource(wavBytes));

      debugPrint('🔊 Siren started');
    } catch (e) {
      debugPrint('⚠️ Siren error: $e');
      _isPlaying = false;
    }
  }

  
  Future<void> stopSiren() async {
    if (!_isPlaying) return;
    _isPlaying = false;
    _loopTimer?.cancel();
    _loopTimer = null;

    try {
      await _player.stop();
      debugPrint('🔇 Siren stopped');
    } catch (e) {
      debugPrint('⚠️ Siren stop error: $e');
    }
  }

  
  void dispose() {
    stopSiren();
    _player.dispose();
  }
}
