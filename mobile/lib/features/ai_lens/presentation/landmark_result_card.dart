import 'package:flutter/material.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../domain/landmark_result.dart';

class LandmarkResultCard extends StatelessWidget {
  const LandmarkResultCard({super.key, required this.result, required this.onPlayAudio, this.isPlaying = false});
  final LandmarkResult result;
  final VoidCallback onPlayAudio;
  final bool isPlaying;
  @override Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(child: Padding(padding: const EdgeInsetsDirectional.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(result.name, style: Theme.of(context).textTheme.headlineSmall), const SizedBox(height:10),
      Text(result.historicalSummary), const SizedBox(height:18),
      Text(l10n.visitingTips, style: Theme.of(context).textTheme.titleLarge), const SizedBox(height:6), Text(result.visitingTips),
      const SizedBox(height:18), Text(l10n.nearbyRecommendations, style: Theme.of(context).textTheme.titleLarge),
      ...result.nearbyRecommendations.map((item)=>Padding(padding:const EdgeInsetsDirectional.only(top:6), child:Row(children:[
        const Icon(Icons.place_outlined, size:18, color:Color(0xFF176E5D)), const SizedBox(width:8), Expanded(child:Text(item)),
      ]))),
      const SizedBox(height:18), FilledButton.icon(onPressed:onPlayAudio, icon:Icon(isPlaying?Icons.stop_rounded:Icons.play_arrow_rounded),
        label:Text(isPlaying?l10n.stopAudio:l10n.playAudio)),
    ])));
  }
}
