import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/localization/generated/app_localizations.dart';
import 'sos_button.dart';
class SosScreen extends ConsumerWidget {
  const SosScreen({super.key});
  @override Widget build(BuildContext context,WidgetRef ref) {
    final l10n=AppLocalizations.of(context)!;
    return Scaffold(appBar:AppBar(title:Text(l10n.emergency)),body:Padding(padding:const EdgeInsetsDirectional.all(24),child:Column(
      crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        const Spacer(),Container(width:150,height:150,alignment:Alignment.center,decoration:const BoxDecoration(shape:BoxShape.circle,color:Color(0xFFFFE6E0)),
          child:const Icon(Icons.sos_rounded,size:90,color:Color(0xFFB63C36))),const SizedBox(height:28),
        Text(l10n.sosNotice,textAlign:TextAlign.center,style:Theme.of(context).textTheme.bodyLarge),const SizedBox(height:20),
        const SosButton(),const Spacer(),
      ])));
  }
}
