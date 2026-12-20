import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vietgara_core/vietgara_core.dart';

Future<CoreLocalizations> strings(String code) =>
    CoreLocalizations.delegate.load(Locale(code));

void main() {
  group('format', () {
    // Apps get intl's date data from the localization delegates.
    setUpAll(initializeDateFormatting);

    test('money in VND per language', () {
      expect(formatMoney(1250000, 'en'), '₫1,250,000');
      expect(formatMoney(1250000, 'vi'), contains('1.250.000'));
    });

    test('quantities without a trailing .0', () {
      expect(formatQuantity('2.0'), '2');
      expect(formatQuantity('1.5'), '1.5');
      expect(formatQuantity('abc'), 'abc');
    });

    test('dates are empty when missing', () {
      expect(formatDate(null, 'en'), '');
      expect(formatDate(DateTime(2026, 10, 5), 'en'), '10/5/2026');
    });
  });

  group('validators', () {
    late Validators validators;
    setUpAll(() async => validators = Validators(await strings('en')));

    test('e-mail, password and OTP rules', () {
      expect(validators.email(''), 'Required.');
      expect(validators.email('owner'), 'Enter a valid e-mail.');
      expect(validators.email('owner@example.com'), isNull);
      expect(validators.password('short'), 'At least 8 characters.');
      expect(validators.password('long enough'), isNull);
      expect(validators.otp('12345'), 'Enter the 6-digit code.');
      expect(validators.otp('123456'), isNull);
    });
  });

  group('errorText', () {
    test('translates stable error codes, else the server message', () async {
      final l10n = await strings('en');
      expect(
        errorText(l10n, const ApiException(status: 0, code: 'NETWORK')),
        'Cannot reach VietGara. Check your connection.',
      );
      expect(
        errorText(
          l10n,
          const ApiException(status: 409, code: 'PLAN_CODE_TAKEN'),
        ),
        'A plan with this code already exists.',
      );
      expect(
        errorText(
          l10n,
          const ApiException(status: 409, code: 'PLAN_HAS_SUBSCRIBERS'),
        ),
        "This plan has subscribers, so its price, billing cycle, limits and features can't change. Create a new plan instead.",
      );
      expect(
        errorText(
          l10n,
          const ApiException(status: 409, code: 'BOOKING_SLOT_FULL'),
        ),
        'This time slot is full.',
      );
      expect(
        errorText(
          l10n,
          const ApiException(status: 409, code: 'BOOKING_ALREADY_CONVERTED'),
        ),
        l10n.errorBookingAlreadyConverted,
      );
      expect(
        errorText(
          l10n,
          const ApiException(status: 409, code: 'CUSTOMER_INACTIVE'),
        ),
        l10n.errorCustomerInactive,
      );
      expect(
        errorText(
          l10n,
          const ApiException(status: 409, code: 'VEHICLE_INACTIVE'),
        ),
        l10n.errorVehicleInactive,
      );
      expect(
        errorText(l10n, const ApiException(status: 409, code: 'BAY_IN_USE')),
        l10n.errorBayInUse,
      );
      expect(
        errorText(
          l10n,
          const ApiException(status: 409, code: 'BOOKING_BAY_CONFLICT'),
        ),
        l10n.errorBookingBayConflict,
      );
      expect(
        errorText(
          l10n,
          const ApiException(status: 409, code: 'BOOKING_TECHNICIAN_CONFLICT'),
        ),
        l10n.errorBookingTechnicianConflict,
      );
      expect(
        errorText(
          l10n,
          const ApiException(status: 409, code: 'CUSTOMER_EMAIL_EXISTS'),
        ),
        'Another customer of this garage already has this e-mail.',
      );
      expect(
        errorText(
          l10n,
          const ApiException(status: 409, code: 'CREDIT_EXPIRED'),
        ),
        'Credit in this quote expired while it was awaiting review. Cancel this request and create a new quote.',
      );
      expect(
        errorText(
          l10n,
          const ApiException(status: 422, code: 'IDEMPOTENCY_KEY_REUSED'),
        ),
        l10n.errorIdempotencyKeyReused,
      );
      expect(
        errorText(
          l10n,
          const ApiException(status: 403, code: 'USER_SUSPENDED'),
        ),
        'This user is suspended.',
      );
      expect(
        errorText(
          l10n,
          const ApiException(status: 400, code: 'NEW_CODE', message: 'Nope'),
        ),
        'Nope',
      );
      expect(errorText(l10n, Exception()), l10n.errorGeneric);
    });

    test('has a Vietnamese text for each code', () async {
      final vi = await strings('vi');
      expect(
        errorText(vi, const ApiException(status: 401, code: 'OTP_INVALID')),
        'Mã không đúng.',
      );
      expect(
        errorText(
          vi,
          const ApiException(status: 409, code: 'PLAN_HAS_SUBSCRIBERS'),
        ),
        'Gói đang có người đăng ký nên không thể đổi giá, chu kỳ thanh toán, giới hạn và tính năng. Hãy tạo gói mới.',
      );
      expect(
        errorText(vi, const ApiException(status: 409, code: 'CREDIT_EXPIRED')),
        'Tín dụng trong báo giá đã hết hạn khi chờ duyệt. Hãy huỷ yêu cầu hiện tại và lấy báo giá mới.',
      );
    });
  });

  test('User has value equality and reads platformAdmin', () {
    final a = User.fromJson({
      'id': 'a',
      'email': 'a@b.c',
      'fullName': 'A',
      'platformAdmin': true,
    });
    final b = User.fromJson({
      'id': 'a',
      'email': 'a@b.c',
      'fullName': 'A',
      'platformAdmin': true,
    });
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a.platformAdmin, isTrue);
    expect(a.emailVerified, isFalse);
  });

  test('Session reads the user field from the API response', () {
    final session = Session.fromJson({
      'accessToken': 'access',
      'refreshToken': 'refresh',
      'user': {'id': 'user-1', 'email': 'user@example.com'},
    });

    expect(session.user.id, 'user-1');
    expect(session.user.email, 'user@example.com');
  });
}
