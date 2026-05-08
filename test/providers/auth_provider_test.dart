import 'package:flutter_test/flutter_test.dart';
import 'package:phokat_to_focus/features/auth/providers/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AuthProvider Security Tests', () {
    test('local login generates unique, dynamic UIDs', () async {
      final provider1 = AuthProvider();
      await provider1.login('test1@example.com', 'password');
      final uid1 = provider1.uid;

      final provider2 = AuthProvider();
      await provider2.login('test2@example.com', 'password');
      final uid2 = provider2.uid;

      expect(uid1, isNotNull);
      expect(uid2, isNotNull);
      expect(uid1, startsWith('local_'));
      expect(uid2, startsWith('local_'));
      expect(uid1, isNot(equals(uid2)));
    });

    test('local signup generates unique, dynamic UIDs', () async {
      final provider1 = AuthProvider();
      await provider1.signup('test1@example.com', 'password', 'User 1');
      final uid1 = provider1.uid;

      final provider2 = AuthProvider();
      await provider2.signup('test2@example.com', 'password', 'User 2');
      final uid2 = provider2.uid;

      expect(uid1, isNotNull);
      expect(uid2, isNotNull);
      expect(uid1, startsWith('local_'));
      expect(uid2, startsWith('local_'));
      expect(uid1, isNot(equals(uid2)));
    });

    test('local Google sign-in generates unique, dynamic UIDs', () async {
      final provider1 = AuthProvider();
      await provider1.signInWithGoogle();
      final uid1 = provider1.uid;

      final provider2 = AuthProvider();
      await provider2.signInWithGoogle();
      final uid2 = provider2.uid;

      expect(uid1, isNotNull);
      expect(uid2, isNotNull);
      expect(uid1, startsWith('local_'));
      expect(uid2, startsWith('local_'));
      expect(uid1, isNot(equals(uid2)));
    });
  });
}
