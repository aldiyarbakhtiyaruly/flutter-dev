import '../../fakes/fake_user_repository.dart';

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/users/user_repository.dart';

class _MemorySecureStore extends SecureStore {
  @override
  Future<String?> readToken() async => null;
}

void main() {
  UserRepository repo(MockClient client) {
    final api = ApiClient(client, _MemorySecureStore());
    addTearDown(api.dispose);
    return HttpUserRepository(api);
  }

  test('404 maps to NotFoundException', () async {
    final repository = repo(
      MockClient((_) async => http.Response('{"error":"gone"}', 404)),
    );
    await expectLater(
      repository.getById(99),
      throwsA(isA<NotFoundException>()),
    );
  });
  test('500 maps to ServerException', () async {
    final repository = repo(MockClient((_) async => http.Response('{}', 500)));
    await expectLater(
      repository.getById(99),
      throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
    );
  });
  test('SocketException maps to NoConnectionException', () async {
    final repository = repo(
      MockClient((_) async => throw const SocketException('down')),
    );
    await expectLater(
      repository.getById(99),
      throwsA(isA<NoConnectionException>()),
    );
  });
  test('malformed latitude maps to BadResponseException', () async {
    final data = (await FakeUserRepository().getById(1)).toJson();
    final address = data['address'] as Map<String, dynamic>;
    final geo = address['geo'] as Map<String, dynamic>;
    geo['lat'] = -37.3159;
    final repository = repo(
      MockClient((_) async => http.Response(jsonEncode(data), 200)),
    );
    await expectLater(
      repository.getById(1),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          'users: lat is not a String',
        ),
      ),
    );
  });
}
