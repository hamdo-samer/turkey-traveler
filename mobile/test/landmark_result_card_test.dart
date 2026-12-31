import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:turkey_traveler_app/core/localization/generated/app_localizations.dart';
import 'package:turkey_traveler_app/features/ai_lens/domain/landmark_result.dart';
import 'package:turkey_traveler_app/features/ai_lens/presentation/landmark_result_card.dart';

void main() {
  for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
    testWidgets('renders the landmark card in $direction', (tester) async {
      await tester.pumpWidget(MaterialApp(
        locale: Locale(direction == TextDirection.rtl ? 'ar' : 'en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Directionality(textDirection: direction, child: Scaffold(body: LandmarkResultCard(
          result: const LandmarkResult(name: 'Hagia Sophia', historicalSummary: 'Historic landmark.', visitingTips: 'Visit early.', nearbyRecommendations: ['Blue Mosque','Topkapi Palace','Cistern']),
          onPlayAudio: () {},
        ))),
      ));
      expect(find.text('Hagia Sophia'), findsOneWidget);
      expect(find.text('Visit early.'), findsOneWidget);
      expect(find.byType(FilledButton), findsOneWidget);
    });
  }
}
