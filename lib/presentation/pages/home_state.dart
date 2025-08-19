class HomePageState {
  final String? decodedMessage;
  final bool isDecoding;
  final bool isPlaying;

  const HomePageState({
    this.decodedMessage,
    this.isDecoding = false,
    this.isPlaying = false,
  });

  HomePageState copyWith({
    String? decodedMessage,
    bool? isDecoding,
    bool? isPlaying,
  }) {
    return HomePageState(
      decodedMessage: decodedMessage ?? this.decodedMessage,
      isDecoding: isDecoding ?? this.isDecoding,
      isPlaying: isPlaying ?? this.isPlaying,
    );
  }
}
