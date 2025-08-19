import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/pages/home_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MyHomePage extends ConsumerWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeViewModelProvider);
    final vm = ref.read(homeViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Hidden Message Decoder')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Decoded Message:'),
            Text(
              state.decodedMessage ?? 'Press the button to decode',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),

            // Decode button
            ElevatedButton.icon(
              onPressed:
                  state.isDecoding ? null : () => vm.decodeAudioMessage(),
              icon:
                  state.isDecoding
                      ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : const Icon(Icons.audiotrack),
              label: Text(state.isDecoding ? "Decoding..." : "Decode Message"),
            ),

            const SizedBox(height: 10),

            // Play sound button
            ElevatedButton.icon(
              onPressed: state.isPlaying ? null : () => vm.playAudio(),
              icon:
                  state.isPlaying
                      ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : const Icon(Icons.play_arrow),
              label: Text(state.isPlaying ? "Playing..." : "Play Sound"),
            ),
          ],
        ),
      ),
    );
  }
}
