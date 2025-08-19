import 'package:flutter_application_1/data/repositories/audio_repository_impl.dart';
import 'package:flutter_application_1/domain/entities/decoded_message.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final audioRepositoryProvider = Provider<AudioRepository>((ref) {
  final repository = AudioRepositoryImpl();
  return repository;
});

abstract class AudioRepository {
  Future<DecodedMessage> decodeAudioMessage(String audioPath);
}
