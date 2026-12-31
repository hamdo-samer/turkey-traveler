import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
class MapboxOfflineService {
  static const _regions=<String,List<double>>{
    'Istanbul':[28.58,40.84,29.48,41.30],
    'Antalya':[30.52,36.79,30.93,37.03],
    'Cappadocia':[34.47,38.24,35.22,38.77],
    'Trabzon':[39.56,40.85,40.08,41.11],
  };
  Future<void> downloadCity(String city,{void Function(double progress)? onProgress}) async {
    final bounds=_regions[city];
    if(bounds==null)throw ArgumentError.value(city,'city','No tile region is configured');
    final manager=await OfflineManager.create();
    final tileStore=await TileStore.createDefault();
    final style=MapboxStyles.STANDARD;
    await manager.loadStylePack(style,StylePackLoadOptions(glyphsRasterizationMode:GlyphsRasterizationMode.IDEOGRAPHS_RASTERIZED_LOCALLY,
      metadata:{'app':'turkey-traveler','city':city},acceptExpired:true),(progress){
        final required=progress.requiredResourceCount;
        if(required>0)onProgress?.call(progress.completedResourceCount/required*.25);
      });
    final west=bounds[0],south=bounds[1],east=bounds[2],north=bounds[3];
    final geometry=<String,Object>{'type':'Polygon','coordinates':[[
      [west,south],[east,south],[east,north],[west,north],[west,south],
    ]]};
    await tileStore.loadTileRegion('turkey-traveler-${city.toLowerCase()}',TileRegionLoadOptions(
      geometry:geometry,descriptorsOptions:[TilesetDescriptorOptions(styleURI:style,minZoom:8,maxZoom:13)],
      acceptExpired:true,networkRestriction:NetworkRestriction.NONE),(progress){
        final required=progress.requiredResourceCount;
        if(required>0)onProgress?.call(.25+progress.completedResourceCount/required*.75);
      });
  }
}
