import 'dart:convert';
import '../../../core/network/api_client.dart';

class CurrencyRates {
  const CurrencyRates({required this.tryPerUnit, required this.updatedAt});
  final Map<String, double> tryPerUnit;
  final String updatedAt;
  factory CurrencyRates.fromJson(Map<String, dynamic> json) {
    final raw = json['allRates'];
    if (raw is! Map) throw const FormatException('Exchange rate data is unavailable.');
    final rates = <String, double>{};
    for (final entry in raw.entries) { if (entry.value is num && (entry.value as num) > 0) rates[entry.key.toString()] = (entry.value as num).toDouble(); }
    return CurrencyRates(tryPerUnit: rates, updatedAt: json['updatedAt'] as String? ?? '');
  }
}

class CurrencyRepository {
  CurrencyRepository(this._api);
  final ApiClient _api;
  Future<CurrencyRates> rates() async {
    final response = await _api.dio.get<Map<String, dynamic>>('/currency/rates', queryParameters: {'base': 'USD'});
    return CurrencyRates.fromJson(response.data!);
  }
  Future<Map<String, dynamic>> readPrice(List<int> bytes, {required String category, required int priceLevel}) async {
    final response = await _api.dio.post<Map<String, dynamic>>('/ai/price', data: {
      'imageBase64': base64Encode(bytes), 'currency': 'TRY', 'category': category, 'priceLevel': priceLevel,
    });
    return response.data!;
  }
}
