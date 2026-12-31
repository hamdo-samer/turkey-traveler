import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../data/places_providers.dart';
import '../domain/place.dart';
import 'place_card.dart';
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});
  @override ConsumerState<ExploreScreen> createState()=>_ExploreScreenState();
}
class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  String _city='Istanbul';
  String _category='all';
  int _minimumPrice=0;
  double _minimumRating=0;
  @override Widget build(BuildContext context) {
    final l10n=AppLocalizations.of(context)!;
    final places=ref.watch(cityPlacesProvider(_city));
    return Scaffold(appBar:AppBar(title:Text(l10n.explore)),body:Column(children:[
      SizedBox(height:68,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsetsDirectional.symmetric(horizontal:18),children:[
        for(final city in const ['Istanbul','Antalya','Cappadocia','Trabzon'])Padding(padding:const EdgeInsetsDirectional.only(end:8),child:ChoiceChip(
          label:Text(city),selected:_city==city,onSelected:(_)=>setState(()=>_city=city))),
      ])),
      SizedBox(height:54,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsetsDirectional.symmetric(horizontal:18),children:[
        for(final category in const ['all','landmark','hotel','restaurant','activity'])Padding(padding:const EdgeInsetsDirectional.only(end:8),child:ChoiceChip(
          label:Text(switch(category){'all'=>l10n.allCategories,'landmark'=>l10n.landmark,'hotel'=>l10n.hotel,'restaurant'=>l10n.restaurant,_=>l10n.activity}),
          selected:_category==category,onSelected:(_)=>setState(()=>_category=category))),
      ])),
      Padding(padding:const EdgeInsetsDirectional.fromSTEB(18,0,18,8),child:Row(children:[
        Expanded(child:InputDecorator(decoration:InputDecoration(labelText:l10n.minPriceLevel,contentPadding:const EdgeInsetsDirectional.fromSTEB(10,4,8,4)),child:DropdownButtonHideUnderline(child:DropdownButton<int>(isExpanded:true,value:_minimumPrice,
          items:[DropdownMenuItem(value:0,child:Text(l10n.allCategories)),for(var level=1;level<=4;level++)DropdownMenuItem(value:level,child:Text('$level / 4'))],onChanged:(value)=>setState(()=>_minimumPrice=value??0))))),
        const SizedBox(width:10),
        Expanded(child:InputDecorator(decoration:InputDecoration(labelText:l10n.minRating,contentPadding:const EdgeInsetsDirectional.fromSTEB(10,4,8,4)),child:DropdownButtonHideUnderline(child:DropdownButton<double>(isExpanded:true,value:_minimumRating,
          items:const [DropdownMenuItem(value:0,child:Text('Any')),DropdownMenuItem(value:4,child:Text('4.0+')),DropdownMenuItem(value:4.5,child:Text('4.5+'))],onChanged:(value)=>setState(()=>_minimumRating=value??0))))),
      ])),
      Expanded(child:places.when(data:(items){
        final filtered=items.where((place)=>
          (_category=='all'||place.category==_category)&&(_minimumPrice==0||(place.priceLevel??0)>=_minimumPrice)&&(_minimumRating==0&&(place.rating==null)||((place.rating??0)>=_minimumRating))).toList();
        if(filtered.isEmpty)return Center(child:Text(l10n.noResults));
        return ListView.separated(padding:const EdgeInsetsDirectional.fromSTEB(18,4,18,28),itemCount:filtered.length,separatorBuilder:(_,_)=>const SizedBox(height:12),
          itemBuilder:(context,index)=>PlaceCard(place:filtered[index],onTap:()=>context.push('/place/${filtered[index].id}',extra:filtered[index])));
      },error:(error,_)=>_ErrorRetry(message:error.toString(),onRetry:()=>ref.invalidate(cityPlacesProvider(_city))),loading:()=>const Center(child:CircularProgressIndicator()))),
    ]));
  }
}
class _ErrorRetry extends StatelessWidget {
  const _ErrorRetry({required this.message,required this.onRetry});
  final String message; final VoidCallback onRetry;
  @override Widget build(BuildContext context)=>Center(child:Padding(padding:const EdgeInsetsDirectional.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
    Text(message,textAlign:TextAlign.center),const SizedBox(height:12),OutlinedButton(onPressed:onRetry,child:const Text('Try again')),
  ])));
}
