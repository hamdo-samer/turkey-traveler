import 'package:flutter/material.dart';
import '../domain/place.dart';
class PlaceCard extends StatelessWidget {
  const PlaceCard({super.key, required this.place, this.onTap});
  final Place place;
  final VoidCallback? onTap;
  @override Widget build(BuildContext context) => Card(child: InkWell(onTap:onTap,borderRadius:BorderRadius.circular(22),child:Padding(
    padding:const EdgeInsetsDirectional.all(16),child:Row(children:[
      Container(width:64,height:64,decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),gradient:const LinearGradient(
        begin:AlignmentDirectional.topStart,end:AlignmentDirectional.bottomEnd,colors:[Color(0xFFD8E6DC),Color(0xFFDDBB98)])),
        child:Icon(place.category=='restaurant'?Icons.restaurant:Icons.account_balance_outlined,color:const Color(0xFF176E5D),size:30)),
      const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(place.title,style:Theme.of(context).textTheme.titleLarge,maxLines:2,overflow:TextOverflow.ellipsis),
        const SizedBox(height:4),Text(place.city,style:Theme.of(context).textTheme.bodyMedium?.copyWith(color:Colors.black54)),
        if(place.rating!=null||place.priceLevel!=null)Padding(padding:const EdgeInsetsDirectional.only(top:6),child:Text([
          if(place.rating!=null)'★ ${place.rating!.toStringAsFixed(1)}',if(place.priceLevel!=null)'Price ${place.priceLevel}/4',
        ].join(' · '),style:Theme.of(context).textTheme.bodySmall?.copyWith(color:const Color(0xFF176E5D)))),
        if(place.description.isNotEmpty)Padding(padding:const EdgeInsetsDirectional.only(top:6),child:Text(place.description,maxLines:2,overflow:TextOverflow.ellipsis)),
      ])),
      const Icon(Icons.chevron_right_rounded,color:Color(0xFF176E5D)),
    ]))));
}
