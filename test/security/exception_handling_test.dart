import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:phokat_to_focus/features/auth/presentation/login_screen.dart';
import 'package:phokat_to_focus/features/auth/providers/auth_provider.dart';
import 'package:phokat_to_focus/features/planner/providers/planner_provider.dart';
import 'package:phokat_to_focus/features/premium/presentation/paywall_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Mock AuthProvider that always throws
class FailingAuthProvider extends AuthProvider {
  @override
  Future<void> login(String email, String password) async {
    throw Exception('Sensitive database connection error: user_db_01 timeout');
  }

  @override
  Future<void> signInWithGoogle() async {
    throw Exception('Google API Key Revoked: AIzaSyD-S8...');
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('LoginScreen shows generic error on login failure', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>(create: (_) => FailingAuthProvider()),
            ChangeNotifierProvider<PlannerProvider>(create: (_) => PlannerProvider()),
          ],
          child: const LoginScreen(),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'test@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.text('Sign In'));
    await tester.pump();

    // Verify sensitive info is NOT shown
    expect(find.textContaining('Sensitive database connection error'), findsNothing);
    // Verify generic info IS shown
    expect(find.text('Authentication failed. Please try again.'), findsOneWidget);
  });

  testWidgets('LoginScreen shows generic error on Google sign-in failure', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>(create: (_) => FailingAuthProvider()),
            ChangeNotifierProvider<PlannerProvider>(create: (_) => PlannerProvider()),
          ],
          child: const LoginScreen(),
        ),
      ),
    );

    await tester.tap(find.text('Continue with Google'));
    await tester.pump();

    // Verify sensitive info is NOT shown
    expect(find.textContaining('Google API Key'), findsNothing);
    // Verify generic info IS shown
    expect(find.text('Authentication failed. Please try again.'), findsOneWidget);
  });

  testWidgets('PremiumPaywallScreen shows generic error on payment failure', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
          ],
          child: const PremiumPaywallScreen(),
        ),
      ),
    );

    await tester.tap(find.textContaining('Upgrade for'));
    await tester.pump();

    // Verify the hardcoded exception message from paywall_screen.dart is NOT shown
    expect(find.textContaining('In-App Purchases are not configured'), findsNothing);
    // Verify generic info IS shown
    expect(find.text('Payment processing failed. Please try again later.'), findsOneWidget);
  });
}
