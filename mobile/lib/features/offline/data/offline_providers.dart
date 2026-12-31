import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/offline/offline_database_provider.dart';
import 'offline_pack_repository.dart';
final offlinePackRepositoryProvider=Provider((ref)=>OfflinePackRepository(ApiClient.instance,ref.watch(offlineDatabaseProvider)));
final savedOfflinePacksProvider=FutureProvider((ref)=>ref.watch(offlinePackRepositoryProvider).savedPacks());
final offlineCityContentProvider=FutureProvider.family<Map<String,dynamic>?,String>((ref,city)=>ref.watch(offlinePackRepositoryProvider).read(city));
final connectionAvailableProvider=StreamProvider<bool>((ref) async* {
  final connectivity=Connectivity();
  List<ConnectivityResult> status;
  try { status=await connectivity.checkConnectivity(); } catch (_) { status=[ConnectivityResult.none]; }
  yield status.any((result)=>result!=ConnectivityResult.none);
  yield* connectivity.onConnectivityChanged.map((items)=>items.any((result)=>result!=ConnectivityResult.none));
});
