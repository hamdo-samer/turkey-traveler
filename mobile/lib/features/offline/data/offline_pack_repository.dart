import '../../../core/network/api_client.dart';
import '../../../core/offline/database.dart';
class OfflinePackRepository {
  OfflinePackRepository(this._api,this._database);
  final ApiClient _api; final AppDatabase _database;
  Future<Map<String,dynamic>> downloadContent(String city,String language) async {
    final response=await _api.dio.get<Map<String,dynamic>>('/offline/${Uri.encodeComponent(city)}',queryParameters:{'language':language});
    final payload=response.data!;
    await _database.saveCityPack(city,payload);
    return payload;
  }
  Future<Map<String,dynamic>?> read(String city)=>_database.readCityPack(city);
  Future<List<OfflinePack>> savedPacks()=>_database.allCityPacks();
}
