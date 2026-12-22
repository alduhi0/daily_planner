import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/widgets.dart' as pw;

/// Loads the bundled Arabic-capable font once and builds a PDF theme from it.
/// The PDF core fonts contain no Arabic glyphs, so without this any Arabic text
/// renders as blank boxes.
class PdfFonts {
  static pw.ThemeData? _cached;

  static Future<pw.ThemeData> arabicTheme() async {
    if (_cached != null) return _cached!;

    final regular = pw.Font.ttf(
        await rootBundle.load('assets/fonts/Tajawal-Regular.ttf'));
    final bold =
        pw.Font.ttf(await rootBundle.load('assets/fonts/Tajawal-Bold.ttf'));

    _cached = pw.ThemeData.withFont(
      base: regular,
      bold: bold,
      italic: regular,
      boldItalic: bold,
    );
    return _cached!;
  }
}
