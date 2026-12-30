import 'package:better_networking/better_networking.dart';
import 'package:json5/json5.dart' as json5;

Map<String, String>? rowsToMap(
  List<NameValueModel>? kvRows, {
  bool isHeader = false,
}) {
  if (kvRows == null) {
    return null;
  }
  Map<String, String> finalMap = {};
  for (var row in kvRows) {
    if (row.name.trim() != "") {
      String key = row.name;
      if (isHeader) {
        key = key.toLowerCase();
      }
      finalMap[key] = row.value.toString();
    }
  }
  return finalMap;
}

/// Converts request header rows to the single-value map used by the HTTP client.
/// Header names are case-insensitive and repeated values retain their order.
Map<String, String> headerRowsToMap(List<NameValueModel>? rows) {
  final headers = <String, String>{};
  final names = <String, String>{};
  for (final row in rows ?? <NameValueModel>[]) {
    final name = row.name.trim();
    if (name.isEmpty) continue;
    final lowerName = name.toLowerCase();
    final originalName = names.putIfAbsent(lowerName, () => name);
    final value = row.value.toString();
    if (headers.containsKey(originalName)) {
      final separator = lowerName == 'cookie' ? '; ' : ', ';
      headers[originalName] = '${headers[originalName]}$separator$value';
    } else {
      headers[originalName] = value;
    }
  }
  return headers;
}

/// Reject repeated fields whose definitions require a single value.
void validateRequestHeaders(List<NameValueModel>? rows) {
  const singleValueHeaders = {
    'authorization',
    'proxy-authorization',
    'content-type',
    'content-length',
    'host',
    'referer',
    'origin',
    'user-agent',
  };
  final seen = <String>{};
  for (final row in rows ?? <NameValueModel>[]) {
    final name = row.name.trim().toLowerCase();
    if (singleValueHeaders.contains(name) && !seen.add(name)) {
      throw FormatException('Duplicate request header: ${row.name}');
    }
  }
}

List<NameValueModel>? mapToRows(Map<String, String>? kvMap) {
  if (kvMap == null) {
    return null;
  }
  List<NameValueModel> finalRows = [];
  for (var k in kvMap.keys) {
    finalRows.add(NameValueModel(name: k, value: kvMap[k]));
  }
  return finalRows;
}

List<Map<String, String>>? rowsToFormDataMapList(List<FormDataModel>? kvRows) {
  if (kvRows == null) {
    return null;
  }
  List<Map<String, String>> finalMap = kvRows
      .map(
        (FormDataModel formData) =>
            (formData.name.trim().isEmpty && formData.value.trim().isEmpty)
            ? null
            : {
                "name": formData.name,
                "value": formData.value,
                "type": formData.type.name,
              },
      )
      .nonNulls
      .toList();
  return finalMap;
}

List<FormDataModel>? mapListToFormDataModelRows(List<Map>? kvMap) {
  if (kvMap == null) {
    return null;
  }
  List<FormDataModel> finalRows = kvMap.map((formData) {
    return FormDataModel(
      name: formData["name"],
      value: formData["value"],
      type: getFormDataType(formData["type"]),
    );
  }).toList();
  return finalRows;
}

FormDataType getFormDataType(String? type) {
  return FormDataType.values.firstWhere(
    (element) => element.name == type,
    orElse: () => FormDataType.text,
  );
}

List<NameValueModel>? getEnabledRows(
  List<NameValueModel>? rows,
  List<bool>? isRowEnabledList,
) {
  if (rows == null ||
      isRowEnabledList == null ||
      rows.length != isRowEnabledList.length) {
    return rows;
  }
  List<NameValueModel> finalRows = rows
      .asMap()
      .entries
      .where((entry) => isRowEnabledList[entry.key])
      .map((entry) => entry.value)
      .toList();
  return finalRows.isEmpty ? null : finalRows;
}

String? getRequestBody(APIType type, HttpRequestModel httpRequestModel) {
  return switch (type) {
    APIType.rest =>
      (httpRequestModel.hasJsonData || httpRequestModel.hasTextData)
          ? httpRequestModel.body
          : null,
    APIType.graphql => getGraphQLBody(httpRequestModel),
    APIType.ai => null, //TODO: TAKE A LOOK
    APIType.websocket => null,
    APIType.mqtt => null,
    APIType.grpc => null,
  };
}

Map<String, List<String>>? rowsToRequestMap(List<NameValueModel>? rows) {
  if (rows == null) {
    return null;
  }
  final Map<String, List<String>> finalMap = {};
  for (var row in rows) {
    final key = row.name.trim();
    if (key.isEmpty) continue;
    final value = row.value.toString();
    if (finalMap.containsKey(key)) {
      finalMap[key]!.add(value);
    } else {
      finalMap[key] = [value];
    }
  }
  return finalMap;
}

List<NameValueModel>? requestMapToRows(Map<String, List<String>>? requestMap) {
  if (requestMap == null) {
    return null;
  }
  final List<NameValueModel> finalRows = [];
  requestMap.forEach((key, values) {
    for (var value in values) {
      finalRows.add(NameValueModel(name: key, value: value));
    }
  });
  return finalRows;
}

// TODO: Expose this function to remove JSON comments
String? removeJsonComments(String? json) {
  try {
    if (json == null) return null;
    var parsed = json5.json5Decode(json);
    return kJsonEncoder.convert(parsed);
  } catch (e) {
    return json;
  }
}
