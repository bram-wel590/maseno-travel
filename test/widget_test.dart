// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maseno_travels/email_auth_page.dart';
import 'package:maseno_travels/kenyan_towns.dart';
import 'package:maseno_travels/main.dart';

void main() {
  testWidgets('searching Nairobi to Kisumu shows available buses', (
    tester,
  ) async {
    await tester.pumpWidget(const MasenoTravelsApp(demoMode: true));

    final searchButton = find.text('Find a bus');
    await tester.ensureVisible(searchButton);
    await tester.tap(searchButton);
    await tester.pumpAndSettle();

    expect(find.text('Available buses'), findsOneWidget);
    expect(find.text('Maseno Coaches'), findsNWidgets(2));
    expect(find.textContaining('KDK 123V'), findsOneWidget);
    expect(find.textContaining('KCG 290M'), findsOneWidget);
  });

  test('town list has at least 47 entries and includes Maseno and Luanda', () {
    expect(kenyanTowns.length, greaterThanOrEqualTo(47));
    expect(kenyanTowns, contains('Maseno'));
    expect(kenyanTowns, contains('Luanda'));
    expect(kenyanTowns.toSet().length, kenyanTowns.length);
  });

  testWidgets('email sign-in defaults to the primary email address', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: EmailAuthPage()),
    );

    expect(find.text('Sign in with email'), findsOneWidget);
    final emailField = tester.widget<TextField>(find.byType(TextField).first);
    expect(emailField.controller?.text, 'bramwelimberi@gmail.com');
    expect(find.text('Send verification code'), findsOneWidget);
  });
}
