import 'package:flutter_test/flutter_test.dart';
import 'package:ghana_tax_collection/services/auth_service.dart';

void main() {
  test('AuthService accepts correct credentials', () {
    expect(AuthService.login('admin', 'admin123'), isTrue);
  });

  test('AuthService rejects wrong credentials', () {
    expect(AuthService.login('wrong', 'wrong'), isFalse);
    expect(AuthService.login('admin', 'wrong'), isFalse);
    expect(AuthService.login('wrong', 'admin123'), isFalse);
  });
}
