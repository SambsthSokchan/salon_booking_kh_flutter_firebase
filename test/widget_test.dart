import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:salon_booking_kh/main.dart';

void main() {
  testWidgets('SalonBookingKhApp renders splash welcome screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: SalonBookingKhApp()));
    await tester.pumpAndSettle();

    expect(find.text('SalonBookingKH'), findsOneWidget);
  });
}
