import 'package:collection/collection.dart' show mergeMaps;
import 'package:seed/seed.dart';
import '../consts.dart';
import 'http_request_utils.dart';

(String?, bool) getUriScheme(Uri uri) {
  if (uri.hasScheme) {
    if (kSupportedUriSchemes.contains(uri.scheme.toLowerCase())) {
      return (uri.scheme, true);
    }
    return (uri.scheme, false);
  }
  return (null, false);
}

String stripUriParams(Uri uri) {
  return "${uri.scheme}://${uri.authority}${uri.path}";
}

String stripUrlParams(String url) {
  var idx = url.indexOf("?");
  return idx > 0 ? url.substring(0, idx) : url;
}

/// Prefixes a WebSocket [url] with [defaultWsScheme] (`ws://` or `wss://`)
/// when the user omitted the scheme, mirroring what [getValidRequestUri]
/// does for HTTP. localhost / bare IPs always get `ws://`.
/// URLs that already carry a scheme are returned untouched.
String getWebSocketUrl(
  String url, {
  SupportedWsSchemes defaultWsScheme = kDefaultWsScheme,
}) {
  url = url.trim();
  if (url.isEmpty || url.contains("://")) {
    return url;
  }
  if (kLocalhostRegex.hasMatch(url) || kIPHostRegex.hasMatch(url)) {
    return "ws://$url";
  }
  return "${defaultWsScheme.name}://$url";
}

(Uri?, String?) getValidRequestUri(
  String? url,
  List<NameValueModel>? requestParams, {
  SupportedUriSchemes defaultUriScheme = kDefaultUriScheme,
}) {
  final (uri, error) = parseRequestUri(url, defaultUriScheme: defaultUriScheme);
  if (uri == null) return (null, error);
  return (mergeRequestParams(uri, requestParams), null);
}

/// Normalizes the URL before grouping query keys or adding editor rows.
(Uri?, String?) parseRequestUri(
  String? url, {
  SupportedUriSchemes defaultUriScheme = kDefaultUriScheme,
}) {
  url = url?.trim();
  if (url == null || url == "") {
    return (null, "URL is missing!");
  }

  if (kLocalhostRegex.hasMatch(url) || kIPHostRegex.hasMatch(url)) {
    url = '${SupportedUriSchemes.http.name}://$url';
  }

  Uri? uri = Uri.tryParse(url);
  if (uri == null) {
    return (null, "Check URL (malformed)");
  }
  (String?, bool) urlScheme = getUriScheme(uri);

  if (urlScheme.$1 != null) {
    if (!urlScheme.$2) {
      return (null, "Unsupported URL Scheme (${urlScheme.$1})");
    }
  } else {
    url = "${defaultUriScheme.name}://$url";
  }

  uri = Uri.parse(url);
  if (uri.hasFragment) {
    uri = uri.removeFragment();
  }

  return (uri, null);
}

/// Appends editor values after URL values for each query key.
Uri mergeRequestParams(Uri uri, List<NameValueModel>? requestParams) {
  var queryParams = uri.queryParametersAll;
  final editorParams = rowsToRequestMap(requestParams);
  if (editorParams != null) {
    queryParams = mergeMaps(queryParams, editorParams, value: (a, b) => a + b);
  }
  return queryParams.isEmpty ? uri : uri.replace(queryParameters: queryParams);
}
