import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

void main() {
  const rawJson = r'''
  {
    "id": 1,
    "name": "Leanne Graham",
    "username": "Bret",
    "email": "Sincere@april.biz",
    "address": {
      "street": "Kulas Light",
      "suite": "Apt. 556",
      "city": "Gwenborough",
      "zipcode": "92998-3874",
      "geo": {
        "lat": "-37.3159",
        "lng": "81.1496"
      }
    },
    "phone": "1-770-736-8031 x56442",
    "website": "hildegard.org",
    "company": {
      "name": "Romaguera-Crona",
      "catchPhrase": "Multi-layered client-server neural-net",
      "bs": "harness real-time e-markets"
    }
  }
  ''';

  Map<String, dynamic> freshJson() {
    return jsonDecode(rawJson) as Map<String, dynamic>;
  }

  test('Correct JSON parses successfully', () {
    final user = User.fromJson(freshJson());

    expect(user.id, 1);
    expect(user.name, 'Leanne Graham');
    expect(user.address.city, 'Gwenborough');
    expect(user.address.geo.lat, -37.3159);
    expect(user.phoneDigits, '1770736803156442');
  });

  test('JSON round-trip preserves fields', () {
    final original = User.fromJson(freshJson());
    final restored = User.fromJson(original.toJson());

    expect(restored.toJson(), original.toJson());
  });

  test('Wrong id type throws an error', () {
    final json = freshJson();
    json['id'] = '1';

    expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
  });

  test('Wrong latitude type throws an error', () {
    final json = freshJson();

    final address = json['address'] as Map<String, dynamic>;
    final geo = address['geo'] as Map<String, dynamic>;

    geo['lat'] = -37.3159;

    expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
  });

  test('Nullable website is accepted', () {
    final json = freshJson();
    json.remove('website');

    final user = User.fromJson(json);

    expect(user.website, isNull);
  });
}
