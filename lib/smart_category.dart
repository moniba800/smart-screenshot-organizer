// Keyword rules that decide a category from OCR text.
// A keyword only matches as a whole word (so "rs" does not match "hours").
const Map<String, List<String>> categoryKeywords = {
  'Receipts': ['transaction', 'rs', 'paid', 'balance', 'payment'],
  'Chats': ['message', 'typing', 'online', 'seen'],
  'Study': ['lecture', 'assignment', 'tutorial', 'exam'],
  'Memes': ['meme'],
};

// Returns the best matching category for the given text.
// The category with the most keyword matches wins.
// If nothing matches, it returns "Others".
String categorizeText(String text) {
  final lower = text.toLowerCase();
  if (lower.trim().isEmpty) return 'Others';

  String best = 'Others';
  int bestScore = 0;

  categoryKeywords.forEach((category, keywords) {
    int score = 0;
    for (final k in keywords) {
      final pattern = RegExp('(?<![a-z])$k(?:s|es)?(?![a-z])');
      if (pattern.hasMatch(lower)) score++;
    }
    if (score > bestScore) {
      bestScore = score;
      best = category;
    }
  });

  return best;
}