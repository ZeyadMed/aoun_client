import 'package:aoun_client/core/http/failure.dart';
import 'package:aoun_client/feature/auth/presentation/screens/register/data/models/register_response.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RegisterResponse.fromJson', () {
    const pending =
        'تم إنشاء حسابك بنجاح. حسابك في انتظار التفعيل من الإدارة.';

    test('parses the data object (as injected by GenericDataSource)', () {
      final r = RegisterResponse.fromJson({
        'clientId': 123,
        'isActive': false,
        'requiresActivation': true,
        'message': pending,
      });
      expect(r.clientId, 123);
      expect(r.isActive, isFalse);
      expect(r.requiresActivation, isTrue);
      expect(r.message, pending);
    });

    test('parses the full envelope', () {
      final r = RegisterResponse.fromJson({
        'statusCode': 200,
        'message': pending,
        'data': {
          'clientId': 123,
          'isActive': false,
          'requiresActivation': true,
          'message': pending,
        },
      });
      expect(r.clientId, 123);
      expect(r.requiresActivation, isTrue);
    });

    test('does not crash on missing fields / no token', () {
      final r = RegisterResponse.fromJson({});
      expect(r.clientId, isNull);
      expect(r.requiresActivation, isFalse);
      expect(r.message, isNotEmpty);
    });
  });

  group('AccountInactiveFailure.matches', () {
    test('matches the inactive message with and without shadda', () {
      expect(
        AccountInactiveFailure.matches(
          'حسابك غير مفعّل. برجاء انتظار التفعيل من الإدارة.',
        ),
        isTrue,
      );
      expect(AccountInactiveFailure.matches('حسابك غير مفعل'), isTrue);
    });

    test('does not match wrong credentials', () {
      expect(
        AccountInactiveFailure.matches('رقم الهاتف أو كلمة المرور غير صحيحة.'),
        isFalse,
      );
      expect(AccountInactiveFailure.matches(null), isFalse);
    });
  });
}
