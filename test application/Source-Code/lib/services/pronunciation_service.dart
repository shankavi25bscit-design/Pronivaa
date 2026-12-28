import 'pronunciation_service_stub.dart'
    if (dart.library.js_interop) 'pronunciation_service_web.dart';

/// Cross-platform pronunciation audio helper for speaking pronoun words
/// and example sentences aloud.
class PronunciationService {
  const PronunciationService._();

  static Future<bool> speak(String text) => speakTextImpl(text);

  static void stop() => stopSpeakingImpl();
}
