import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'data.dart';
import 'smart_category.dart';

// Reads all the text inside an image file.
// Returns an empty string if reading fails.
Future<String> extractText(String imagePath) async {
  final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  try {
    final input = InputImage.fromFilePath(imagePath);
    final result = await recognizer.processImage(input);
    return result.text;
  } catch (_) {
    return '';
  } finally {
    await recognizer.close();
  }
}

// Runs OCR for one screenshot (only if ocrText is empty),
// then sets its category, icon and color from the text.
Future<void> analyzeShot(Shot shot) async {
  if (shot.path == null) return;

  if (shot.ocrText.isEmpty) {
    shot.ocrText = await extractText(shot.path!);
  }
  if (shot.ocrText.trim().isEmpty) return;

  final category = categorizeText(shot.ocrText);
  if (categories.contains(category)) {
    shot.category = category;
    shot.icon = Shot.iconFor(category);
    shot.color = Shot.colorFor(category);
  }
}

// Runs OCR for every screenshot that has a file but no text yet.
// Returns how many screenshots were scanned.
Future<int> analyzeAllMissing(List<Shot> items) async {
  int count = 0;
  for (final shot in items) {
    if (shot.path != null && shot.ocrText.isEmpty) {
      await analyzeShot(shot);
      count++;
    }
  }
  return count;
}