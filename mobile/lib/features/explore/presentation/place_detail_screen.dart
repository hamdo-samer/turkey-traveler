import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../domain/place.dart';
class PlaceDetailScreen extends StatelessWidget {
  const PlaceDetailScreen({super.key,required this.place});
  final Place place;
  @override Widget build(BuildContext context) {
    final l10n=AppLocalizations.of(context)!;
    return Scaffold(appBar:AppBar(title:Text(place.city)),body:ListView(padding:const EdgeInsetsDirectional.all(20),children:[
      Container(height:230,decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),gradient:const LinearGradient(
        begin:AlignmentDirectional.topStart,end:AlignmentDirectional.bottomEnd,colors:[Color(0xFFB9D3C6),Color(0xFFD9B78F)])),
        child:const Icon(Icons.account_balance_rounded,size:82,color:Color(0xFF176E5D))),
      const SizedBox(height:20),Text(place.title,style:Theme.of(context).textTheme.displaySmall),
      const SizedBox(height:8),Text(place.description,style:Theme.of(context).textTheme.bodyLarge),
      if(place.historicalInfo.isNotEmpty)Padding(padding:const EdgeInsetsDirectional.only(top:16),child:Text(place.historicalInfo)),
      if(place.visitingTips.isNotEmpty)Padding(padding:const EdgeInsetsDirectional.only(top:16),child:Text(place.visitingTips)),
      const SizedBox(height:24),FilledButton(onPressed:()=>context.push('/booking/${place.id}',extra:place),child:Text(l10n.bookNow)),
    ]));
  }
}
