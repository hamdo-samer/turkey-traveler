import '../../../core/network/api_client.dart';

class TranslatorRepository {
  TranslatorRepository(this._api);
  final ApiClient _api;
  Future<String> translate({required String text, required String source, required String target}) async {
    final response = await _api.dio.post<Map<String, dynamic>>('/ai/translate', data: {
      'text': text, 'sourceLanguage': source, 'targetLanguage': target,
    });
    final translated = response.data?['translatedText'];
    if (translated is! String || translated.isEmpty) throw const FormatException('Translation response was empty.');
    return translated;
  }
}
