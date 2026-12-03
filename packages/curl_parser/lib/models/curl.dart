
static Curl parse(String curlString) {
  if (!curlString.startsWith('curl ')) {
    throw FormatException("curlString doesn't start with 'curl '");
  }

  final parser = _buildArgParser();

  final tokens = splitAsCommandLineArgs(
    curlString.replaceFirst('curl ', ''),
  );

  // Filter out unrecognized flags before parsing to avoid ArgParser errors.
  final recognizedOptions = parser.options.keys.toSet();

  final optionsByAbbr = {
    for (final opt in parser.options.values)
      if (opt.abbr != null) '-${opt.abbr}': opt,
  };

  final recognizedAbbrs = optionsByAbbr.keys.toSet();

  // Check whether an option requires a separate value.
  bool takesSeparateValue(String token) {
    if (token.startsWith('--')) {
      final name = token.substring(2).split('=').first;
      final option = parser.options[name];

      return option != null &&
          !option.isFlag &&
          !token.contains('=');
    }

    final option = optionsByAbbr[token];

    return option != null && !option.isFlag;
  }

  // Filter tokens while preserving values of recognized options.
  final filteredTokens = <String>[];

  for (var i = 0; i < tokens.length; i++) {
    final token = tokens[i];

    if (token.startsWith('--')) {
      final name = token.split('=').first.substring(2);

      if (recognizedOptions.contains(name)) {
        filteredTokens.add(token);

        // Preserve the next token as the option's value.
        if (takesSeparateValue(token) &&
            i + 1 < tokens.length) {
          filteredTokens.add(tokens[++i]);
        }
      } else {
        // Drop unknown long option.
        continue;
      }
    } else if (token.startsWith('-') && token != '-') {
      if (recognizedAbbrs.contains(token)) {
        filteredTokens.add(token);

        // Preserve the next token as the option's value.
        if (takesSeparateValue(token) &&
            i + 1 < tokens.length) {
          filteredTokens.add(tokens[++i]);
        }
      } else {
        // Drop unknown short option.
        continue;
      }
    } else {
      // Positional argument (likely URL).
      filteredTokens.add(token);
    }
  }

  final result = parser.parse(filteredTokens);

  // Headers
  Map<String, String>? headers;
  final List<String> headersList = result['header'] as List<String>;

  if (headersList.isNotEmpty) {
    headers = <String, String>{};

    for (final headerString in headersList) {
      final colonIndex = headerString.indexOf(':');

      if (colonIndex == -1) {
        throw FormatException(
          'Failed to split the `$headerString` header',
        );
      }

      final key = headerString.substring(0, colonIndex).trim();
      final value = headerString.substring(colonIndex + 1).trim();

      headers[key] = value;
    }
  }

  // Form data
  List<FormDataModel>? formData;
  final List<String> formEntries = result['form'] as List<String>;

  if (formEntries.isNotEmpty) {
    formData = <FormDataModel>[];

    for (final entry in formEntries) {
      final eqIndex = entry.indexOf('=');

      if (eqIndex == -1) {
        throw FormatException(
          'Form data entry $entry is not in key=value format',
        );
      }

      final key = entry.substring(0, eqIndex);
      final value = entry.substring(eqIndex + 1);

      final model = value.startsWith('@')
          ? FormDataModel(
              name: key,
              value: value.substring(1),
              type: FormDataType.file,
            )
          : FormDataModel(
              name: key,
              value: value,
              type: FormDataType.text,
            );

      formData.add(model);
    }

    headers ??= <String, String>{};

    if (!(headers.containsKey(kHeaderContentType) ||
        headers.containsKey(kHeaderContentType.toLowerCase()))) {
      headers[kHeaderContentType] = 'multipart/form-data';
    }
  }

  // URL
  String? url = clean(result['url']);

  if (url == null) {
    String? firstUrlLike;

    for (final tok in result.rest) {
      final s = clean(tok);

      if (s == null) continue;

      final lower = s.toLowerCase();

      if (lower.startsWith('http://') ||
          lower.startsWith('https://')) {
        firstUrlLike = s;
        break;
      }
    }

    url = firstUrlLike ?? clean(result.rest.firstOrNull);
  }

  if (url == null) {
    throw const FormatException('URL is null');
  }

  final uri = Uri.parse(url);

  // Method
  String method = result['head']
      ? 'HEAD'
      : ((result['request'] as String?)?.toUpperCase() ?? 'GET');

  // Data (preserve order)
  final dataPieces = <String>[];

  void addDataList(Object? v) {
    if (v is List<String>) dataPieces.addAll(v);
    if (v is String) dataPieces.add(v);
  }

  addDataList(result['data-urlencode']);
  addDataList(result['data-raw']);
  addDataList(result['data-binary']);
  addDataList(result['data']);

  final String? data =
      dataPieces.isNotEmpty ? dataPieces.join('&') : null;

  final String? cookie = result['cookie'];
  final String? user = result['user'];
  final String? oauth2Bearer = result['oauth2-bearer'];
  final String? referer = result['referer'];
  final String? userAgent = result['user-agent'];

  final bool form = formData != null && formData.isNotEmpty;
  final bool insecure = result['insecure'] ?? false;
  final bool location = result['location'] ?? false;

  // Apply oauth2-bearer to headers if present
  // and no Authorization header is provided.
  if (oauth2Bearer != null && oauth2Bearer.isNotEmpty) {
    headers ??= <String, String>{};

    final hasAuthHeader =
        headers.keys.any((k) => k.toLowerCase() == 'authorization');

    if (!hasAuthHeader) {
      headers['Authorization'] = 'Bearer $oauth2Bearer';
    }
  }

  // Default method to POST if body/form is present
  // and no explicit method is provided.
  if ((data != null || form) &&
      result['request'] == null &&
      !result['head']) {
    method = 'POST';
  }

  return Curl(
    method: method,
    uri: uri,
    headers: headers,
    data: data,
    cookie: cookie,
    user: user,
    referer: referer,
    userAgent: userAgent,
    form: form,
    formData: formData,
    insecure: insecure,
    location: location,
  );
}
