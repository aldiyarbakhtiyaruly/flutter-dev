import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

typedef UsersResult = ({List<User> items, bool fromCache});

abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
}

class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api, {UsersCache? cache})
    : _cache = cache ?? UsersCache();

  final ApiClient _api;
  final UsersCache _cache;

  T _parse<T>(
    http.Response response,
    T Function(dynamic) convert,
    String path,
  ) {
    try {
      return convert(_api.decode(response));
    } on ApiException {
      rethrow;
    } catch (e) {
      throw BadResponseException('$path: $e');
    }
  }

  @override
  Future<UsersResult> getAll() async {
    try {
      final fresh = await _fetch();

      await _cache.save(fresh);

      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();

      if (saved == null) {
        rethrow;
      }

      return (items: saved, fromCache: true);
    }
  }

  User _parseUser(dynamic data) {
    try {
      return User.fromJson(data as Map<String, dynamic>);
    } on TypeError {
      if (data is Map<String, dynamic>) {
        final address = data['address'];
        if (address is Map<String, dynamic>) {
          final geo = address['geo'];
          if (geo is Map<String, dynamic> && geo['lat'] is! String) {
            throw const BadResponseException('users: lat is not a String');
          }
        }
      }
      rethrow;
    }
  }

  Future<List<User>> _fetch() async {
    const path = '/users';

    final response = await _api.get(_api.uri(path));

    return _parse(response, (data) {
      final list = data as List<dynamic>;

      return list.map((item) {
        return _parseUser(item);
      }).toList();
    }, path);
  }

  @override
  Future<User> getById(int id) async {
    final path = '/users/$id';

    final response = await _api.get(_api.uri(path));

    return _parse(response, (data) {
      return _parseUser(data);
    }, path);
  }

  @override
  Future<User> create(User draft) async {
    const path = '/users';

    final response = await _api.post(_api.uri(path), draft.toJson());

    return _parse(response, (data) {
      return _parseUser(data);
    }, path);
  }
}
