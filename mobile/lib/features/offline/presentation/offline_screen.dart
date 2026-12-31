import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/localization/locale_provider.dart';
import '../data/mapbox_offline_service.dart';
import '../data/offline_providers.dart';
class OfflineScreen extends ConsumerStatefulWidget {
  const OfflineScreen({super.key});
  @override ConsumerState<OfflineScreen> createState()=>_OfflineScreenState();
}
class _OfflineScreenState extends ConsumerState<OfflineScreen> {
  final _mapbox=MapboxOfflineService();
  final Set<String> _downloading={};
  final Map<String,double> _progress={};
  String? _error;
  Future<void> _download(String city) async {
    final online=ref.read(connectionAvailableProvider).valueOrNull??false;
    if(!online){setState(()=>_error='Connect to the internet to download a city pack.');return;}
    setState(()=>{_downloading.add(city),_progress[city]=0,_error=null});
    try {
      final language=ref.read(localeProvider).languageCode;
      await ref.read(offlinePackRepositoryProvider).downloadContent(city,language);
      if(AppConstants.mapboxAccessToken.isNotEmpty)await _mapbox.downloadCity(city,onProgress:(value){if(mounted)setState(()=>_progress[city]=value);});
      if(mounted){ref.invalidate(savedOfflinePacksProvider);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(AppLocalizations.of(context)!.packSaved)));}
    } catch(error){if(mounted)setState(()=>_error=error.toString());}
    finally{if(mounted)setState(()=>_downloading.remove(city));}
  }
  @override Widget build(BuildContext context) {
    final l10n=AppLocalizations.of(context)!;
    final packs=ref.watch(savedOfflinePacksProvider);
    final online=ref.watch(connectionAvailableProvider).valueOrNull??false;
    final saved=packs.valueOrNull?.map((pack)=>pack.city).toSet()??<String>{};
    return Scaffold(appBar:AppBar(title:Text(l10n.offline)),body:ListView(padding:const EdgeInsetsDirectional.all(18),children:[
      Text('Keep the essentials with you, even without a connection.',style:Theme.of(context).textTheme.titleLarge),
      const SizedBox(height:8),Text('City guides include landmark descriptions, emergency numbers and useful Turkish phrases.'),
      if(AppConstants.mapboxAccessToken.isEmpty)const Padding(padding:EdgeInsetsDirectional.only(top:10),child:Text('Add a Mapbox public token to enable offline map tiles.')),
      if(AppConstants.mapboxAccessToken.isNotEmpty)const Padding(padding:EdgeInsetsDirectional.only(top:8),child:Text('Offline map downloads require a Mapbox token with offline tile access. Large regions may use substantial storage.')),
      if(!online)Padding(padding:const EdgeInsetsDirectional.only(top:12),child:Text(l10n.offlineBanner,style:const TextStyle(color:Color(0xFF9B382F)))),
      if(_error!=null)Padding(padding:const EdgeInsetsDirectional.only(top:12),child:Text(_error!,style:const TextStyle(color:Color(0xFFB63C36)))),
      const SizedBox(height:18),
      for(final city in AppConstants.cities)Card(child:Padding(padding:const EdgeInsetsDirectional.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Row(children:[const Icon(Icons.location_city_rounded,color:Color(0xFF176E5D)),const SizedBox(width:10),Expanded(child:Text(city,style:Theme.of(context).textTheme.titleLarge)),
          if(saved.contains(city))const Icon(Icons.check_circle_rounded,color:Color(0xFF176E5D))]),
        if(_downloading.contains(city))Padding(padding:const EdgeInsetsDirectional.only(top:12),child:LinearProgressIndicator(value:_progress[city])),
        const SizedBox(height:10),OutlinedButton.icon(onPressed:_downloading.contains(city)?null:()=>_download(city),
          icon:Icon(saved.contains(city)?Icons.refresh_rounded:Icons.download_rounded),label:Text(_downloading.contains(city)?'Downloading…':l10n.downloadPack)),
      ]))),
      if(saved.contains(city))_OfflineCityGuide(city:city),
    ]));
  }
}

class _OfflineCityGuide extends ConsumerWidget {
  const _OfflineCityGuide({required this.city});
  final String city;
  @override Widget build(BuildContext context,WidgetRef ref) {
    final pack=ref.watch(offlineCityContentProvider(city));
    final language=ref.watch(localeProvider).languageCode;
    return pack.when(data:(payload){
      if(payload==null)return const SizedBox.shrink();
      final landmarks=(payload['landmarks'] as List<dynamic>?)?.whereType<Map<String,dynamic>>().toList()??const [];
      final phrases=(payload['basicPhrases'] as List<dynamic>?)?.whereType<Map<String,dynamic>>().toList()??const [];
      final emergency=payload['emergencyNumbers'] as Map<String,dynamic>? ?? const {};
      return Card(child:ExpansionTile(title:Text('Open $city offline guide'),leading:const Icon(Icons.menu_book_rounded),childrenPadding:const EdgeInsetsDirectional.fromSTEB(16,0,16,14),children:[
        Align(alignment:AlignmentDirectional.centerStart,child:Text('Emergency: 112 · Police: 155\nSaved directory: ${emergency['general']??'112'}',style:Theme.of(context).textTheme.bodyMedium)),
        const SizedBox(height:10),for(final phrase in phrases)Padding(padding:const EdgeInsetsDirectional.only(bottom:6),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Expanded(child:Text('TR: ${phrase['tr']??''}',style:const TextStyle(fontWeight:FontWeight.w600))),const SizedBox(width:8),Expanded(child:Text('${language.toUpperCase()}: ${phrase[language]??phrase['en']??''}')),
        ])),
        if(landmarks.isNotEmpty)Align(alignment:AlignmentDirectional.centerStart,child:Text('Saved landmarks',style:Theme.of(context).textTheme.titleMedium)),
        for(final place in landmarks.take(12))ListTile(contentPadding:EdgeInsets.zero,dense:true,title:Text(place['title'] as String? ?? 'Landmark'),subtitle:Text(place['description'] as String? ?? '',maxLines:2,overflow:TextOverflow.ellipsis)),
      ]));
    },error:(_,_)=>const SizedBox.shrink(),loading:()=>const LinearProgressIndicator());
  }
}
