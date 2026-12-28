/// A pronoun pronunciation entry with phonetic guide and communication example.
class PronunciationEntry {
  const PronunciationEntry({
    required this.id,
    required this.word,
    required this.phonetic,
    required this.category,
    required this.exampleSentence,
    required this.communicationTip,
  });

  final String id;
  final String word;
  final String phonetic;
  final String category;
  final String exampleSentence;
  final String communicationTip;
}

const List<PronunciationEntry> kPronunciationEntries = [
  PronunciationEntry(
    id: 'pa-1',
    word: 'they / them',
    phonetic: '/ðeɪ/ · /ðɛm/',
    category: 'Personal',
    exampleSentence:
        'Maya and Liam prepared the slides, and they shared them with the entire team.',
    communicationTip:
        'Soft "th" sound with a vibrating tongue tip—sounds confident in team updates.',
  ),
  PronunciationEntry(
    id: 'pa-2',
    word: 'theirs',
    phonetic: '/ðɛərz/',
    category: 'Possessive',
    exampleSentence:
        'Our presentation starts at ten, and theirs follows right after the break.',
    communicationTip:
        'End cleanly with a soft "z" sound; never add an apostrophe when writing.',
  ),
  PronunciationEntry(
    id: 'pa-3',
    word: 'ourselves',
    phonetic: '/ˌaʊərˈsɛlvz/',
    category: 'Reflexive',
    exampleSentence:
        'We organized the community workshop ourselves from start to finish.',
    communicationTip:
        'Stress the second syllable ("SELVZ") to highlight pride and teamwork.',
  ),
  PronunciationEntry(
    id: 'pa-4',
    word: 'these / those',
    phonetic: '/ðiːz/ · /ðoʊz/',
    category: 'Demonstrative',
    exampleSentence:
        'These prototypes in my hand are ready, while those on the shelf need testing.',
    communicationTip:
        'Keep the "ee" in "these" bright and long to contrast clearly with "this".',
  ),
  PronunciationEntry(
    id: 'pa-5',
    word: 'whose',
    phonetic: '/huːz/',
    category: 'Relative',
    exampleSentence:
        'The designer whose portfolio impressed the panel just joined our studio.',
    communicationTip:
        'Pronounced just like "who\'s", but spelled "whose" to show belonging.',
  ),
  PronunciationEntry(
    id: 'pa-6',
    word: 'each other',
    phonetic: '/iːtʃ ˈʌðər/',
    category: 'Reciprocal',
    exampleSentence:
        'Great teammates give each other clear, constructive feedback every week.',
    communicationTip:
        'Link "each" and "other" smoothly in speech to sound natural and warm.',
  ),
];
