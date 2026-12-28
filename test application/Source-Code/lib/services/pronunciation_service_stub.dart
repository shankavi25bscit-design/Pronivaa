/// Fallback speech handler for non-web / test environments.
Future<bool> speakTextImpl(String text) async {
  return text.trim().isNotEmpty;
}

void stopSpeakingImpl() {}
