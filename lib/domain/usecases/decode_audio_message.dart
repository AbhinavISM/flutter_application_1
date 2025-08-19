import 'package:flutter_application_1/domain/entities/decoded_message.dart';
import 'package:flutter_application_1/domain/repositories/audio_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final decodeAudioMessageProvider = Provider<DecodeAudioMessage>((ref) {
  final repository = ref.watch(audioRepositoryProvider);
  return DecodeAudioMessage(repository);
});

class DecodeAudioMessage {
  final AudioRepository repository;

  DecodeAudioMessage(this.repository);

  Future<DecodedMessage> call(String audioPath) {
    return repository.decodeAudioMessage(audioPath);
  }
}
