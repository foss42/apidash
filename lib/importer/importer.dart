import 'package:apidash/consts.dart';
import 'package:apidash_core/apidash_core.dart';

class Importer {
  Future<List<(String?, HttpRequestModel)>?> getHttpRequestModelList(
    ImportFormat fileType,
    String content,
  ) async {
    return switch (fileType) {
      ImportFormat.curl =>
        CurlIO()
            .getHttpRequestModelList(content)
            ?.map(_withGeneratedName)
            .toList(),
      ImportFormat.postman => PostmanIO().getHttpRequestModelList(content),
      ImportFormat.insomnia => InsomniaIO().getHttpRequestModelList(content),
      ImportFormat.har =>
        HarParserIO()
            .getHttpRequestModelList(content)
            ?.map((entry) => _withGeneratedName(entry.$2))
            .toList(),
    };
  }

  (String, HttpRequestModel) _withGeneratedName(HttpRequestModel request) {
    final method = request.method.name.toUpperCase();
    final path = Uri.tryParse(request.url)?.path ?? '';
    return ('$method ${path.isEmpty ? '/' : path}', request);
  }
}

final kImporter = Importer();
