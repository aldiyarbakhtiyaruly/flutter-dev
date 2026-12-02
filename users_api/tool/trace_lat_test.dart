import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/fake_user_repository.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_model.dart';

class _BrokenRepository extends FakeUserRepository {
  @override
  Future<UsersResult> getAll() async {
    final result = await super.getAll();
    final json = result.items.first.toJson();
    final address = json['address'] as Map<String, dynamic>;
    final geo = address['geo'] as Map<String, dynamic>;
    geo['lat'] = -37.3159;
    return (items: [User.fromJson(json)], fromCache: false);
  }
}

void main() {
  test('Capture malformed latitude trace', () async {
    final model = UsersModel(_BrokenRepository());
    addTearDown(model.dispose);
    try {
      await model.load();
      fail('Expected TypeError');
    } on TypeError catch (error, stack) {
      debugPrint('TRACE_START');
      debugPrintSynchronously(error.toString());
      debugPrintSynchronously(stack.toString());
      debugPrint('TRACE_END');
    }
  });
}
