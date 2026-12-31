import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/localization/locale_provider.dart';
import '../../auth/data/auth_providers.dart';
import '../../emergency_sos/presentation/sos_button.dart';
import '../data/places_providers.dart';
import 'place_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override Widget build(BuildContext context,WidgetRef ref) {
    final l10n=AppLocalizations.of(context)!;
    final places=ref.watch(cityPlacesProvider('Istanbul'));
    final user=ref.watch(authControllerProvider);
    return Scaffold(body:SafeArea(child:CustomScrollView(slivers:[
      SliverPadding(padding:const EdgeInsetsDirectional.fromSTEB(20,10,20,0),sliver:SliverToBoxAdapter(child:Row(children:[
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(l10n.tagline,style:Theme.of(context).textTheme.bodyMedium?.copyWith(color:Colors.black54)),
          const SizedBox(height:4),Text(l10n.discover,style:Theme.of(context).textTheme.headlineSmall),
        ])),
        PopupMenuButton<String>(tooltip:'Choose language',onSelected:(code)=>ref.read(localeProvider.notifier).select(code),
          icon:const Icon(Icons.language_rounded),itemBuilder:(_)=>const [
            PopupMenuItem(value:'ar',child:Text('العربية')),PopupMenuItem(value:'en',child:Text('English')),
            PopupMenuItem(value:'ru',child:Text('Русский')),PopupMenuItem(value:'de',child:Text('Deutsch')),
            PopupMenuItem(value:'fa',child:Text('فارسی')),PopupMenuItem(value:'zh',child:Text('中文')),
            PopupMenuItem(value:'es',child:Text('Español')),PopupMenuItem(value:'fr',child:Text('Français'))]),
        IconButton(tooltip:user==null?l10n.signIn:user.name,onPressed:()=>context.push(user==null?'/login':'/profile'),icon:CircleAvatar(
          backgroundColor:const Color(0xFFD8ECE5),child:Text(user?.name.isNotEmpty==true?user!.name[0].toUpperCase():'T'))),
      ]))),
      SliverPadding(padding:const EdgeInsetsDirectional.fromSTEB(20,20,20,0),sliver:SliverToBoxAdapter(child:Container(height:210,padding:const EdgeInsetsDirectional.all(22),
        decoration:BoxDecoration(borderRadius:BorderRadius.circular(28),gradient:const LinearGradient(begin:AlignmentDirectional.topStart,end:AlignmentDirectional.bottomEnd,
          colors:[Color(0xFF174C43),Color(0xFF39836D)])),child:Stack(children:[
            const PositionedDirectional(end:-10,bottom:-22,child:Icon(Icons.mosque_rounded,size:142,color:Color(0x3348B99B))),
            Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(l10n.todayPick,style:const TextStyle(color:Color(0xFFA8D4C6),fontSize:11,letterSpacing:1.6,fontWeight:FontWeight.w700)),
              const Spacer(),Text('Istanbul\nthrough your eyes',style:Theme.of(context).textTheme.headlineSmall?.copyWith(color:Colors.white,fontSize:29)),
              const SizedBox(height:8),Text('Stories, routes and little discoveries.',style:TextStyle(color:Colors.white.withValues(alpha:.82))),
              const Spacer(),Align(alignment:AlignmentDirectional.centerStart,child:TextButton.icon(onPressed:()=>context.go('/explore'),
                icon:const Icon(Icons.arrow_forward_rounded),label:Text(l10n.explore),style:TextButton.styleFrom(foregroundColor:Colors.white))),
            ]),
          ])))),
      SliverPadding(padding:const EdgeInsetsDirectional.fromSTEB(20,24,20,0),sliver:SliverToBoxAdapter(child:Text(l10n.nearby,style:Theme.of(context).textTheme.titleLarge))),
      SliverPadding(padding:const EdgeInsetsDirectional.fromSTEB(20,12,20,0),sliver:places.when(
        data:(items)=>SliverList.separated(itemCount:items.take(3).length,separatorBuilder:(_,_)=>const SizedBox(height:10),
          itemBuilder:(context,index)=>PlaceCard(place:items[index],onTap:()=>context.push('/place/${items[index].id}',extra:items[index]))),
        error:(_,_)=>SliverToBoxAdapter(child:TextButton(onPressed:()=>ref.invalidate(cityPlacesProvider('Istanbul')),child:Text(l10n.retry))),
        loading:()=>const SliverToBoxAdapter(child:LinearProgressIndicator()))),
      SliverPadding(padding:const EdgeInsetsDirectional.fromSTEB(20,24,20,0),sliver:SliverToBoxAdapter(child:Text(l10n.popularCities,style:Theme.of(context).textTheme.titleLarge))),
      SliverPadding(padding:const EdgeInsetsDirectional.fromSTEB(20,12,20,0),sliver:SliverToBoxAdapter(child:Wrap(spacing:9,runSpacing:9,children:[
        for(final city in const ['Istanbul','Antalya','Cappadocia','Trabzon'])ActionChip(avatar:const Icon(Icons.location_city_rounded,size:17),label:Text(city),onPressed:()=>context.go('/explore')),
      ]))),
      SliverPadding(padding:const EdgeInsetsDirectional.fromSTEB(20,24,20,0),sliver:SliverToBoxAdapter(child:Wrap(spacing:10,runSpacing:10,children:[
        _Shortcut(icon:Icons.camera_alt_outlined,label:l10n.lens,onTap:()=>context.push('/lens')),
        _Shortcut(icon:Icons.mic_none_rounded,label:l10n.translator,onTap:()=>context.push('/translator')),
        _Shortcut(icon:Icons.currency_exchange_rounded,label:l10n.currency,onTap:()=>context.push('/currency')),
      ]))),
      SliverPadding(padding:const EdgeInsetsDirectional.fromSTEB(20,18,20,26),sliver:SliverToBoxAdapter(child:SosButton())),
    ])));
  }
}
class _Shortcut extends StatelessWidget {
  const _Shortcut({required this.icon,required this.label,required this.onTap});
  final IconData icon; final String label; final VoidCallback onTap;
  @override Widget build(BuildContext context)=>SizedBox(width:108,height:104,child:Card(child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(22),child:Column(
    mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,color:const Color(0xFF176E5D),size:28),const SizedBox(height:8),Text(label,textAlign:TextAlign.center,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w600))]))));
}
