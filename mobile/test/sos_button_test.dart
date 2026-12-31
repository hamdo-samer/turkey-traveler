import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:turkey_traveler_app/features/emergency_sos/data/emergency_repository.dart';
import 'package:turkey_traveler_app/features/emergency_sos/presentation/sos_button.dart';

class _FakeEmergencyRepository implements EmergencyRepository {
  int calls = 0;
  @override Future<SosResponse> send() async {
    calls++;
    return const SosResponse(emergencyNumbers: {'ambulance':'112'});
  }
}

void main() {
  testWidgets('SOS button calls the emergency provider', (tester) async {
    final fake = _FakeEmergencyRepository();
    await tester.pumpWidget(ProviderScope(overrides: [emergencyServiceProvider.overrideWithValue(fake)], child: const MaterialApp(home: Scaffold(body: SosButton()))));
    await tester.tap(find.byKey(const Key('sosButton')));
    await tester.pumpAndSettle();
    expect(fake.calls, 1);
    expect(find.textContaining('Call 112'), findsOneWidget);
  });
}
