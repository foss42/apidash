// http://www.softwareishard.com/blog/har-12-spec/
// https://github.com/ahmadnassri/har-spec/blob/master/versions/1.2.md

import 'dart:convert';
import 'package:apidash/consts.dart';
import 'package:apidash/utils/utils.dart' show getNewUuid, getFilenameFromPath;
import 'package:apidash/models/models.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:package_info_plus/package_info_plus.dart';

Future<Map<String, dynamic>> collectionToHAR(
    List<RequestModel>? collection) async {
  Map<String, dynamic> harJson = {
    "log": {
      "creator": {
        "comment": "For support, check out API Dash repo - $kGitUrl",
        "version": (await PackageInfo.fromPlatform()).version,
        "name": "API Dash"
      },
      "entries": <Map<String, dynamic>>[],
      "comment": "",
      "browser": {
        "version": (await PackageInfo.fromPlatform()).version,
        "comment": "",
        "name": "API Dash"
      },
      "version": "1.2"
    },
  };

  if (collection != null) {
    for (final req in collection) {
      harJson["log"]["entries"].add(entryToHAR(req));
    }
  }
  return harJson;
}

Map<String, dynamic> entryToHAR(RequestModel requestModel) {
  Map<String, dynamic> entryJson = {
    "startedDateTime": DateTime.now().toUtc().toIso8601String(),
    "comment":
        "${requestModel.name.isNotEmpty ? '${requestModel.name} | ' : ''}id:${requestModel.id}",
    "serverIPAddress": "",
    "time": 0,
    "timings": {
      "connect": -1,
      "comment": "",
      "blocked": -1,
      "dns": -1,
      "receive": 0,
      "send": 0,
      "wait": 0,
      "ssl": -1
    },
    "response": {
      "status": 200,
      "statusText": "OK",
      "httpVersion": "HTTP/1.1",
      "cookies": [],
      "headers": [],
      "content": {"size": 0, "mimeType": "", "comment": "", "text": ""},
      "redirectURL": "",
      "headersSize": 0,
      "bodySize": 0,
      "comment": ""
    },
    "request": requestModel.httpRequestModel != null
        ? requestModelToHARJsonRequest(
            requestModel.httpRequestModel!,
            exportMode: true,
          )
        : {},
    "cache": {},
  };
  return entryJson;
}

List<NameValueModel> _getUrlParams(HttpRequestModel requestModel) {
  final uri = Uri.tryParse(requestModel.url);
  if (uri == null || uri.query.isEmpty) {
    return [];
  }

  final rows = <NameValueModel>[];
  for (final pair in uri.query.split('&')) {
    if (pair.isEmpty) continue;
    final separator = pair.indexOf('=');
    final name = separator >= 0 ? pair.substring(0, separator) : pair;
    final value = separator >= 0 ? pair.substring(separator + 1) : '';
    rows.add(
      NameValueModel(
        name: _decodeQueryComponent(name),
        value: _decodeQueryComponent(value),
      ),
    );
  }
  return rows;
}

String _decodeQueryComponent(String value) {
  return Uri.decodeComponent(value.replaceAll('+', ' '));
}

List<NameValueModel> _getUrlOnlyParams(HttpRequestModel requestModel) {
  final matchedParams = List<NameValueModel>.from(requestModel.params ?? []);
  final urlOnlyParams = <NameValueModel>[];

  for (final urlParam in _getUrlParams(requestModel)) {
    final matchIndex = matchedParams.indexWhere(
      (param) => param.name == urlParam.name && param.value == urlParam.value,
    );
    if (matchIndex >= 0) {
      matchedParams.removeAt(matchIndex);
    } else {
      urlOnlyParams.add(urlParam);
    }
  }

  return urlOnlyParams;
}

List<NameValueModel> _getUnmatchedUrlParams(HttpRequestModel requestModel) {
  final unmatched = List<NameValueModel>.from(requestModel.params ?? []);
  final urlParams = _getUrlParams(requestModel);

  for (final urlParam in urlParams) {
    final matchIndex = unmatched.indexWhere(
      (param) => param.name == urlParam.name && param.value == urlParam.value,
    );
    if (matchIndex >= 0) {
      unmatched.removeAt(matchIndex);
    }
  }

  return unmatched;
}

Map<String, dynamic> requestModelToHARJsonRequest(
  HttpRequestModel? requestModel, {
  SupportedUriSchemes defaultUriScheme = kDefaultUriScheme,
  bool exportMode = false,
  bool useEnabled = false,
  String? boundary,
}) {
  Map<String, dynamic> json = {};
  bool hasBody = false;

  if (requestModel == null) {
    return json;
  }

  List<NameValueModel> unmatchedParams = requestModel.params ?? [];
  if (exportMode) {
    unmatchedParams = _getUnmatchedUrlParams(requestModel);
  }

  var rec = getValidRequestUri(
    requestModel.url,
    exportMode
        ? unmatchedParams
        : useEnabled
        ? requestModel.enabledParams
        : requestModel.params,
    defaultUriScheme: defaultUriScheme,
  );

  Uri? uri = rec.$1;
  var u = "";

  if (uri != null) {
    u = uri.toString();
    if (u[u.length - 1] == "?") {
      u = u.substring(0, u.length - 1);
    }

    json["method"] = requestModel.method.name.toUpperCase();
    json["url"] = u;
    json["httpVersion"] = "HTTP/1.1";
    json["queryString"] = [];
    json["headers"] = [];

    // Preserve every parameter row and its enabled state during HAR export.
    if (exportMode) {
      final params = requestModel.params ?? [];
      final enabledList = requestModel.isParamEnabledList;

      for (var i = 0; i < params.length; i++) {
        final param = params[i];
        final isEnabled =
            enabledList == null ||
            enabledList.length != params.length ||
            enabledList[i];

        json["queryString"].add({
          "name": param.name,
          "value": param.value,
          "comment": "",
          "disabled": !isEnabled,
        });
      }

      for (final param in _getUrlOnlyParams(requestModel)) {
        json["queryString"].add({
          "name": param.name,
          "value": param.value,
          "comment": "",
          "disabled": false,
        });
      }
    } else {
      final params = uri.queryParametersAll;

      for (final entry in params.entries) {
        for (final value in entry.value) {
          json["queryString"].add({"name": entry.key, "value": value});
        }
      }
    }

    if (requestModel.hasJsonData || requestModel.hasTextData) {
      hasBody = true;
      json["postData"] = {};
      json["postData"]["mimeType"] = requestModel.bodyContentType.header;
      json["postData"]["text"] = requestModel.body;

      if (exportMode) {
        json["postData"]["comment"] = "";
      }
    }

    if (requestModel.hasFormData) {
      boundary = boundary ?? getNewUuid();
      hasBody = true;
      json["postData"] = {};
      json["postData"]["mimeType"] =
          "${requestModel.bodyContentType.header}; boundary=$boundary";
      json["postData"]["params"] = [];

      for (var item in requestModel.formDataList) {
        Map<String, String> d = exportMode ? {"comment": ""} : {};

        if (item.type == FormDataType.text) {
          d["name"] = item.name;
          d["value"] = item.value;
        }

        if (item.type == FormDataType.file) {
          d["name"] = item.name;
          d["fileName"] = getFilenameFromPath(item.value);
        }

        json["postData"]["params"].add(d);
      }

      if (exportMode) {
        json["postData"]["comment"] = "";
      }
    }

    // Preserve every header row, including duplicates and disabled rows.
    if (exportMode) {
      final headers = requestModel.headers ?? [];
      final enabledList = requestModel.isHeaderEnabledList;

      final hasContentType = headers.any(
        (header) =>
            header.name.toLowerCase() == kHeaderContentType.toLowerCase(),
      );

      if (hasBody && !hasContentType) {
        json["headers"].add({
          "name": kHeaderContentType,
          "value": json["postData"]["mimeType"],
          "comment": "",
          "disabled": false,
        });
      }

      for (var i = 0; i < headers.length; i++) {
        final header = headers[i];
        final isEnabled =
            enabledList == null ||
            enabledList.length != headers.length ||
            enabledList[i];

        json["headers"].add({
          "name": header.name,
          "value": header.value,
          "comment": "",
          "disabled": !isEnabled,
        });
      }
    } else {
      final headersList = useEnabled
          ? requestModel.enabledHeaders
          : requestModel.headers;

      if (headersList != null || hasBody) {
        final headers = useEnabled
            ? requestModel.enabledHeadersMap
            : requestModel.headersMap;

        if (headers.isNotEmpty || hasBody) {
          if (hasBody && !requestModel.hasContentTypeHeader) {
            json["headers"].add({
              "name": kHeaderContentType,
              "value": json["postData"]["mimeType"],
            });
          }

          for (final k in headers.keys) {
            json["headers"].add({"name": k, "value": headers[k]});
          }
        }
      }
    }

    if (exportMode) {
      json["comment"] = "";
      json["cookies"] = [];
      json["headersSize"] = -1;
      json["bodySize"] = hasBody
          ? utf8.encode(json["postData"]["text"] ?? "").length
          : 0;
    }
  }

  return json;
}
