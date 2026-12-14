import 'package:shlex/shlex.dart' as shlex;

final _strayPlusPattern = RegExp(r'\s\+\s*\n');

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
  // Remove stray '+' line concatenation tokens if present in copied shells
  normalized = _removeStrayPlusTokens(normalized);
  return shlex.split(normalized);
}

String _removeStrayPlusTokens(String input) {
  final output = StringBuffer();
  final unquoted = StringBuffer();
  String? quote;
  var escaped = false;

  void flushUnquoted() {
    output.write(unquoted.toString().replaceAll(_strayPlusPattern, ' '));
    unquoted.clear();
  }

  for (var i = 0; i < input.length; i++) {
    final char = input[i];
    if (quote != null) {
      output.write(char);
      if (escaped) {
        escaped = false;
      } else if (char == r'\' && quote == '"') {
        escaped = true;
      } else if (char == quote) {
        quote = null;
      }
      continue;
    }

    if (char == '"' || char == "'") {
      flushUnquoted();
      quote = char;
      output.write(char);
      continue;
    }

    unquoted.write(char);
    if (char == r'\' && i + 1 < input.length) {
      unquoted.write(input[++i]);
    }
  }
  flushUnquoted();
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
