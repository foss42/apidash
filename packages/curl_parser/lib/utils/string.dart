import 'package:shlex/shlex.dart' as shlex;

/// Matches a stray '+' line-continuation token before a real newline.
final _strayPlusBeforeNewlinePattern = RegExp(r'\s\+[ \t]*\n');

/// Matches a stray '+' token at the end of the entire command.
final _strayPlusAtInputEndPattern = RegExp(r'\s\+[ \t]*$');

/// Splits a cURL command into tokens suitable for ArgParser.
///
/// - Normalizes backslash-newline continuations and CRLF endings.
/// - Removes stray '+' concatenation artifacts from some shells.
/// - Uses shlex to respect quoted strings.
List<String> splitAsCommandLineArgs(String command) {
  // Normalize common shell continuations: backslash + newline
  var normalized = command
      .replaceAll(RegExp(r"\\\s*\r?\n"), ' ')
      .replaceAll('\r', '')
      .trim();
  // Remove stray '+' line concatenation tokens if present in copied shells.
  // This must only apply outside quoted strings: a '+' inside a quoted
  // body or header (e.g. {"expression": "1 + 2"}) is data, not syntax.
  normalized = _removeStrayPlusTokens(normalized);
  return shlex.split(normalized);
}

/// Removes stray '+' continuation tokens that appear outside quotes.
///
/// Quoted segments are copied verbatim. Unquoted segments are scanned for
/// pluses before real newlines, while only the final segment can treat the
/// end of the input as a line ending.
String _removeStrayPlusTokens(String input) {
  final output = StringBuffer();
  final unquoted = StringBuffer();
  String? quote;
  var escaped = false;

  void flushUnquoted({required bool isFinalSegment}) {
    var segment = unquoted.toString().replaceAll(
      _strayPlusBeforeNewlinePattern,
      ' ',
    );
    if (isFinalSegment) {
      segment = segment.replaceAll(_strayPlusAtInputEndPattern, ' ');
    }
    output.write(segment);
    unquoted.clear();
  }

  for (var i = 0; i < input.length; i++) {
    final char = input[i];
    if (quote != null) {
      output.write(char);
      if (escaped) {
        escaped = false;
      } else if (char == r'\' && quote == '"') {
        // Inside double quotes a backslash escapes the next character
        // (e.g. \"), so it must not toggle the quote state.
        escaped = true;
      } else if (char == quote) {
        quote = null;
      }
      continue;
    }
    if (char == '"' || char == "'") {
      flushUnquoted(isFinalSegment: false);
      quote = char;
      output.write(char);
      continue;
    }
    unquoted.write(char);
    if (char == r'\' && i + 1 < input.length) {
      // Keep escaped characters (e.g. \') attached to the unquoted
      // segment so they are not mistaken for quote delimiters.
      unquoted.write(input[++i]);
    }
  }
  flushUnquoted(isFinalSegment: true);
  return output.toString();
}

/// Removes surrounding quotes from a url/string token.
String? clean(String? url) {
  return url?.replaceAll('"', '').replaceAll("'", '');
}

/// Provides `firstOrNull` for lists.
extension FirstOrNull<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
