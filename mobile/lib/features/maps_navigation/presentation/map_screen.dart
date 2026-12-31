import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../explore/data/places_providers.dart';
import '../../explore/domain/place.dart';
import '../../explore/presentation/place_card.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});
  @override ConsumerState<MapScreen> createState()=>_MapScreenState();
}
class _MapScreenState extends ConsumerState<MapScreen> {
  String _city='Istanbul';
  MapboxMap? _map;
  CircleAnnotationManager? _markers;
  String? _markerCity;
  static const _centers=<String,Position>{
    'Istanbul':Position(28.9784,41.0082),'Antalya':Position(30.7133,36.8969),
    'Cappadocia':Position(34.8300,38.6431),'Trabzon':Position(39.7168,41.0027),
  };
  Future<void> _onMapCreated(MapboxMap map) async {
    _map=map;
    await map.setCamera(CameraOptions(center:Point(coordinates:_centers[_city]!),zoom:11));
    _markers=await map.annotations.createCircleAnnotationManager();
    _markers!.tapEvents(onTap:(annotation){
      final id=annotation.customData?['placeId'];
      final places=ref.read(cityPlacesProvider(_city)).valueOrNull??const [];
      final matches=places.where((candidate)=>candidate.id==id);
      if(mounted&&matches.isNotEmpty){final place=matches.first;context.push('/place/${place.id}',extra:place);}
    });
    _addMarkers(ref.read(cityPlacesProvider(_city)).valueOrNull??const []);
  }
  Future<void> _addMarkers(List<Place> places) async {
    final manager=_markers;if(manager==null)return;
    await manager.deleteAll();
    final options=places.map((place)=>CircleAnnotationOptions(geometry:Point(coordinates:Position(place.longitude,place.latitude)),
      circleColor:const Color(0xFF176E5D).value,circleStrokeColor:Colors.white.value,circleStrokeWidth:3,circleRadius:8,
      customData:{'placeId':place.id,'title':place.title})).toList();
    if(options.isNotEmpty)await manager.createMulti(options);
    _markerCity=_city;
  }
  Future<void> _selectCity(String city) async {
    setState(()=>_city=city);
    _markerCity=null;
    await _map?.setCamera(CameraOptions(center:Point(coordinates:_centers[city]!),zoom:11));
    final places=await ref.read(cityPlacesProvider(city).future);
    await _addMarkers(places);
  }
  @override Widget build(BuildContext context) {
    final l10n=AppLocalizations.of(context)!;
    final places=ref.watch(cityPlacesProvider(_city));
    if(places.hasValue&&_map!=null&&_markerCity!=_city){WidgetsBinding.instance.addPostFrameCallback((_)=>_addMarkers(places.value!));}
    return Scaffold(appBar:AppBar(title:Text(l10n.map),actions:[PopupMenuButton<String>(onSelected:_selectCity,itemBuilder:(_)=>
      AppConstants.cities.map((city)=>PopupMenuItem(value:city,child:Text(city))).toList(),icon:const Icon(Icons.location_city_rounded))]),
      body:CustomScrollView(slivers:[
        SliverToBoxAdapter(child:Container(height:340,margin:const EdgeInsetsDirectional.fromSTEB(12,4,12,14),clipBehavior:Clip.antiAlias,
          decoration:BoxDecoration(borderRadius:BorderRadius.circular(24)),child:AppConstants.mapboxAccessToken.isEmpty
            ?_MapPreview(city:_city,center:_centers[_city]!)
            :MapWidget(key:ValueKey(_city),styleUri:MapboxStyles.STANDARD,
              onMapCreated:_onMapCreated))),
        SliverPadding(padding:const EdgeInsetsDirectional.fromSTEB(18,0,18,12),sliver:SliverToBoxAdapter(child:Card(child:Padding(
          padding:const EdgeInsetsDirectional.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(l10n.transitTitle,style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),
            Text(l10n.transitModes,style:Theme.of(context).textTheme.bodyLarge),const SizedBox(height:6),
            Text(l10n.transitNotice,style:Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height:10),Text(_city=='Istanbul'?l10n.istanbulkartTips:l10n.kentkartTips,
              style:Theme.of(context).textTheme.bodyMedium?.copyWith(color:const Color(0xFF176E5D))),
          ])))),
        SliverPadding(padding:const EdgeInsetsDirectional.fromSTEB(18,0,18,24),sliver:places.when(
          data:(items)=>SliverList.separated(itemCount:items.length,separatorBuilder:(_,_)=>const SizedBox(height:10),
            itemBuilder:(context,index)=>PlaceCard(place:items[index],onTap:()=>context.push('/place/${items[index].id}',extra:items[index]))),
          error:(e,_)=>SliverToBoxAdapter(child:Text(e.toString())),
          loading:()=>const SliverToBoxAdapter(child:Center(child:CircularProgressIndicator()))))),
      ]));
  }
}
class _MapPreview extends StatelessWidget {
  const _MapPreview({required this.city,required this.center});
  final String city;final Position center;
  @override Widget build(BuildContext context)=>Container(color:const Color(0xFFE5EEE8),child:Stack(children:[
    const PositionedDirectional(start:0,end:0,top:55,child:Divider(color:Color(0xFFCCDCD3),thickness:9)),
    const PositionedDirectional(start:35,end:25,bottom:100,child:Divider(color:Color(0xFFCCDCD3),thickness:8)),
    const Center(child:Icon(Icons.location_on_rounded,size:56,color:Color(0xFF176E5D))),
    PositionedDirectional(top:14,start:14,child:Chip(label:Text('$city • ${center.lat.toStringAsFixed(3)}, ${center.lng.toStringAsFixed(3)}'))),
    if(AppConstants.mapboxAccessToken.isEmpty)const PositionedDirectional(bottom:16,start:16,end:16,child:Text('Add MAPBOX_ACCESS_TOKEN to show interactive maps and download offline tiles.',textAlign:TextAlign.center)),
  ]));
}
