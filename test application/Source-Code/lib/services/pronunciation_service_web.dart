import 'dart:js_interop';

@JS('SpeechSynthesisUtterance')
extension type _SpeechSynthesisUtterance._(JSObject _) implements JSObject {
  external factory _SpeechSynthesisUtterance(String text);
  external set lang(String value);
  external set rate(num value);
}

@JS('window.speechSynthesis.cancel')
external void _cancelSpeech();

@JS('window.speechSynthesis.speak')
external void _speakUtterance(_SpeechSynthesisUtterance utterance);

/// Uses the browser Web Speech API to speak pronoun words and sentences aloud.
Future<bool> speakTextImpl(String text) async {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return false;
  try {
    _cancelSpeech();
    final utterance = _SpeechSynthesisUtterance(trimmed)
      ..lang = 'en-US'
      ..rate = 0.92;
    _speakUtterance(utterance);
    return true;
  } catch (_) {
    return false;
  }
}

void stopSpeakingImpl() {
  try {
    _cancelSpeech();
  } catch (_) {}
}
