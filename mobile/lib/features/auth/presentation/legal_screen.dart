import 'package:flutter/material.dart';
import '../../../core/localization/generated/app_localizations.dart';
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.privacy});
  final bool privacy;
  @override Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(appBar:AppBar(title:Text(privacy?l10n.privacyPolicy:l10n.terms)), body:ListView(padding:const EdgeInsetsDirectional.all(24), children:[
      Text(privacy?l10n.privacyPolicy:l10n.terms, style:Theme.of(context).textTheme.headlineSmall), const SizedBox(height:16),
      Text(privacy?l10n.privacyBody:l10n.termsBody, style:Theme.of(context).textTheme.bodyLarge),
      if(privacy)Padding(padding:const EdgeInsetsDirectional.only(top:14),child:Text(l10n.mapPrivacyNote,style:Theme.of(context).textTheme.bodySmall)),
    ]));
  }
}
