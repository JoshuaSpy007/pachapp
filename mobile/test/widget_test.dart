import 'package:flutter_test/flutter_test.dart';
import 'package:pachapp_household/core/strings.dart';

void main() {
  test('AppStrings switches cleanly between English and Malayalam', () {
    const en = AppStrings('en');
    const ml = AppStrings('ml');

    expect(en.navHome, 'Home');
    expect(ml.navHome, 'ഹോം');
    expect(en.forgotPassword, 'Forgot password?');
    expect(ml.forgotPassword, 'പാസ്‌വേഡ് മറന്നോ?');
    expect(en.allTransactions, 'Transaction Ledger');
  });
}
