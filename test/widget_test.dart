import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';
import 'package:hotel_reservation_app/room_list_page.dart';

/// The app has looping sparkle animations, so pumpAndSettle() would never
/// finish. Instead we pump for a fixed time to let transitions complete.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('app starts on the Signup page', (WidgetTester tester) async {
    await tester.pumpWidget(const HotelReservationApp());
    await settle(tester); // let entrance animations finish
    expect(find.text('Create Account'), findsOneWidget);
  });

  testWidgets('signup shows errors when fields are empty', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HotelReservationApp());
    await settle(tester); // let entrance animations finish
    await tester.ensureVisible(find.text('Sign Up'));
    await tester.tap(find.text('Sign Up'));
    await tester.pump();
    expect(find.text('Full name is required'), findsOneWidget);
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    expect(find.text('Please confirm your password'), findsOneWidget);
  });

  testWidgets('signup → login → dashboard navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HotelReservationApp());
    await settle(tester); // let entrance animations finish

    await tester.ensureVisible(find.text('Log In'));
    await tester.tap(find.text('Log In'));
    await settle(tester);
    expect(find.text('Welcome Back'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('loginEmail')),
      'nica@unimas.my',
    );
    await tester.enterText(find.byKey(const Key('loginPassword')), '123456');
    await tester.ensureVisible(find.text('Log In'));
    await tester.tap(find.text('Log In'));
    await settle(tester);
    expect(find.text('Hello, Nica!'), findsOneWidget);
  });

  group('Room list filters', () {
    Future<void> pumpRooms(WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: RoomListPage()));
      await settle(tester); // let cards slide in
    }

    testWidgets('shows all rooms at start', (WidgetTester tester) async {
      await pumpRooms(tester);
      expect(find.text('6 room(s) match your wishes'), findsOneWidget);
    });

    testWidgets('radio button filters by room type', (
      WidgetTester tester,
    ) async {
      await pumpRooms(tester);
      await tester.ensureVisible(find.byKey(const Key('radio_Suite')));
      await tester.tap(find.byKey(const Key('radio_Suite')));
      await tester.pump();
      expect(find.text('1 room(s) match your wishes'), findsOneWidget);
    });

    testWidgets('checkbox filters by facility', (WidgetTester tester) async {
      await pumpRooms(tester);
      await tester.ensureVisible(find.byKey(const Key('check_Parking')));
      await tester.tap(find.byKey(const Key('check_Parking')));
      await tester.pump();
      expect(find.text('3 room(s) match your wishes'), findsOneWidget);
    });

    testWidgets('slider lowers the max price', (WidgetTester tester) async {
      await pumpRooms(tester);
      await tester.ensureVisible(find.byKey(const Key('priceSlider')));
      await tester.drag(
        find.byKey(const Key('priceSlider')),
        const Offset(-1000, 0),
      );
      await tester.pump();
      expect(find.text('No rooms match your filters'), findsOneWidget);
    });

    testWidgets('expansion panel reveals room details', (
      WidgetTester tester,
    ) async {
      await pumpRooms(tester);
      final header = find.text('View details & facilities').first;
      await tester.ensureVisible(header);
      await tester.tap(header);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Hide details'), findsOneWidget);
    });
  });
}
