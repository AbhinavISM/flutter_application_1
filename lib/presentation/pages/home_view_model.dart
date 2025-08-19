import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/usecases/decode_audio_message.dart';
import 'home_state.dart';

final homeViewModelProvider =
    StateNotifierProvider<HomeViewModel, HomePageState>((ref) {
      return HomeViewModel(ref.watch(decodeAudioMessageProvider));
    });

class HomeViewModel extends StateNotifier<HomePageState> {
  final DecodeAudioMessage _decodeAudioMessage;
  final AudioPlayer _audioPlayer = AudioPlayer();

  HomeViewModel(this._decodeAudioMessage) : super(const HomePageState());

  Future<void> decodeAudioMessage() async {
    state = state.copyWith(isDecoding: true);
    final result = await _decodeAudioMessage('assets/hidden_message.wav');
    state = state.copyWith(decodedMessage: result.message, isDecoding: false);
  }

  Future<void> playAudio() async {
    state = state.copyWith(isPlaying: true);
    await _audioPlayer.play(AssetSource('hidden_message.wav'));
    state = state.copyWith(isPlaying: false);
  }
}
