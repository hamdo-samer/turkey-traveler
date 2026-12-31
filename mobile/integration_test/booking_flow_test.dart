import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:turkey_traveler_app/core/localization/generated/app_localizations.dart';
import 'package:turkey_traveler_app/features/auth/data/auth_providers.dart';
import 'package:turkey_traveler_app/features/auth/data/auth_repository.dart';
import 'package:turkey_traveler_app/features/bookings/data/booking_checkout_service.dart';
import 'package:turkey_traveler_app/features/bookings/presentation/booking_flow_screen.dart';
import 'package:turkey_traveler_app/features/explore/domain/place.dart';
import 'package:turkey_traveler_app/features/explore/presentation/place_detail_screen.dart';

class _FakeGateway implements PaymentGateway {
  int calls = 0;
  String? bookingId;
  @override Future<void> pay({required BuildContext context, required String bookingId, required double amount, required Place place, required AuthSession user, required CardDetails card}) async {
    calls++;
    this.bookingId = bookingId;
  }
}

class _LoggedInController extends AuthController {
  @override AuthSession? build() => const AuthSession(userId: 'traveler-1', name: 'Test Traveler', email: 'test@example.com', nationality: 'US', preferredLanguage: 'en', accessToken: 'access', refreshToken: 'refresh');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('place detail to booking creation and mocked payment', (tester) async {
    final place = const Place(id: 'place-1', title: 'Hagia Sophia', city: 'Istanbul', category: 'landmark', latitude: 41.0082, longitude: 28.9784);
    final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid'));
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) => handler.resolve(Response(requestOptions: options, data: {'id':'booking-1','totalPriceTry':1250.0}))));
    final gateway = _FakeGateway();
    final checkout = BookingCheckoutService(dio, gateway, isConnected: () async => true);
    final router = GoRouter(initialLocation: '/place', routes: [
      GoRoute(path: '/place', builder: (_, __) => PlaceDetailScreen(place: place)),
      GoRoute(path: '/booking/:id', builder: (context, state) => BookingFlowScreen(place: state.extra! as Place)),
    ]);
    await tester.pumpWidget(ProviderScope(overrides: [
      authControllerProvider.overrideWith(_LoggedInController.new),
      bookingCheckoutProvider.overrideWithValue(checkout),
    ], child: MaterialApp.router(routerConfig: router, localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales)));
    await tester.tap(find.text('Book now'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Select date:'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    const values = ['Test Traveler','4111111111111111','12','2030','123','+15555550123','Istanbul','Test Street 1','X1234567'];
    for (var i = 0; i < values.length; i++) {
      final field = fields.at(i);
      await tester.ensureVisible(field);
      await tester.enterText(field, values[i]);
    }
    await tester.testTextInput.hide();
    await tester.tap(find.text('Continue to payment'));
    await tester.pumpAndSettle();
    expect(gateway.calls, 1);
    expect(gateway.bookingId, 'booking-1');
    router.dispose();
  });
}
