class DictionaryEntry {
  const DictionaryEntry({
    required this.id,
    required this.word,
    required this.pronunciation,
    required this.partOfSpeech,
    required this.categoryId,
    required this.dialect,
    required this.meaning,
    required this.example,
    required this.translation,
    this.note = '',
  });

  final String id;
  final String word;
  final String pronunciation;
  final String partOfSpeech;
  final String categoryId;
  final String dialect;
  final String meaning;
  final String example;
  final String translation;
  final String note;

  List<String> get partOfSpeechTags {
    if (partOfSpeech.trim().isEmpty) return const [];
    return partOfSpeech
        .split('/')
        .map((part) => part.trim().toLowerCase())
        .where((part) => part.isNotEmpty && part != 'tidak disebutkan')
        .toList(growable: false);
  }

  bool matches(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return true;
    final haystack =
        '$word\n$meaning\n$example\n$translation\n$dialect\n$partOfSpeech'
            .toLowerCase();
    if (haystack.contains(normalizedQuery)) return true;
    final tokens = normalizedQuery
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.length <= 1) return false;
    return tokens.every(haystack.contains);
  }
}
