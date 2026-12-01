import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/dashboard_page.dart';
import 'package:hotel_reservation_app/validators.dart';

/// The app has looping sparkle animations, so pumpAndSettle() would never
/// finish. Instead we pump for a fixed time to let transitions complete.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  // ---------------- Unit tests: one valid + one invalid per validator -------
  group('Validators', () {
    test('guest name – invalid when empty', () {
      expect(Validators.guestName(''), 'Guest name is required');
    });
    test('guest name – valid when filled', () {
      expect(Validators.guestName('Aminah'), isNull);
    });

    test('full name – invalid when too short', () {
      expect(Validators.fullName('Al'), 'Name must be at least 3 characters');
      expect(Validators.fullName(''), 'Full name is required');
    });
    test('full name – valid', () {
      expect(Validators.fullName('Nur Aisyah'), isNull);
    });

    test('email – invalid', () {
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email('aminah.com'), 'Enter a valid email');
    });
    test('email – valid', () {
      expect(Validators.email('aminah@unimas.my'), isNull);
    });

    test('password – invalid', () {
      expect(Validators.password(''), 'Password is required');
      expect(
        Validators.password('123'),
        'Password must be at least 6 characters',
      );
    });
    test('password – valid', () {
      expect(Validators.password('secret123'), isNull);
    });

    test('confirm password – invalid', () {
      expect(
        Validators.confirmPassword('', 'abc123'),
        'Please confirm your password',
      );
      expect(
        Validators.confirmPassword('abc124', 'abc123'),
        'Passwords do not match',
      );
    });
    test('confirm password – valid', () {
      expect(Validators.confirmPassword('abc123', 'abc123'), isNull);
    });

    test('check-in – invalid when not selected', () {
      expect(Validators.checkIn(null), 'Please select a check-in date');
    });
    test('check-in – valid when selected', () {
      expect(Validators.checkIn(DateTime(2026, 12, 20)), isNull);
    });

    test('check-out – invalid when missing or not after check-in', () {
      final checkIn = DateTime(2026, 12, 20);
      expect(
        Validators.checkOut(checkIn, null),
        'Please select a check-out date',
      );
      expect(
        Validators.checkOut(checkIn, DateTime(2026, 12, 20)),
        'Check-out must be after check-in',
      );
      expect(
        Validators.checkOut(checkIn, DateTime(2026, 12, 18)),
        'Check-out must be after check-in',
      );
    });
    test('check-out – valid when after check-in', () {
      expect(
        Validators.checkOut(DateTime(2026, 12, 20), DateTime(2026, 12, 22)),
        isNull,
      );
    });
  });

  // ---------------- Widget tests on the Dashboard booking form -------------
  Future<void> tapBookNow(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Book Now'));
    await tester.tap(find.text('Book Now'));
    await tester.pump();
  }

  testWidgets('error when guest name is empty', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardPage()));
    await settle(tester); // let entrance animations finish
    await tapBookNow(tester);
    expect(find.text('Guest name is required'), findsOneWidget);
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Please select a check-in date'), findsOneWidget);
    expect(find.text('Please select a check-out date'), findsOneWidget);
  });

  testWidgets('no error when guest name is filled', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardPage()));
    await settle(tester); // let entrance animations finish
    await tester.enterText(find.byKey(const Key('guestName')), 'Aminah');
    await tapBookNow(tester);
    expect(find.text('Guest name is required'), findsNothing);
  });

  testWidgets('invalid email shows an error', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardPage()));
    await settle(tester); // let entrance animations finish
    await tester.enterText(find.byKey(const Key('guestEmail')), 'aminah.com');
    await tapBookNow(tester);
    expect(find.text('Enter a valid email'), findsOneWidget);
  });

  testWidgets('full valid booking opens the confirmation dialog', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardPage()));
    await settle(tester); // let entrance animations finish

    await tester.enterText(find.byKey(const Key('guestName')), 'Aminah');
    await tester.enterText(
      find.byKey(const Key('guestEmail')),
      'aminah@unimas.my',
    );

    // Pick check-in with the Date Picker
    await tester.ensureVisible(find.byKey(const Key('checkIn')));
    await tester.tap(find.byKey(const Key('checkIn')));
    await settle(tester);
    expect(find.text('SELECT CHECK-IN DATE'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await settle(tester);

    // Pick check-out (defaults to the day after check-in)
    await tester.tap(find.byKey(const Key('checkOut')));
    await settle(tester);
    await tester.tap(find.text('OK'));
    await settle(tester);

    expect(find.text('1 night(s) of pure bliss'), findsOneWidget);

    await tapBookNow(tester);
    await settle(tester);
    expect(find.text('Booking Request Sent'), findsOneWidget);
  });
}
