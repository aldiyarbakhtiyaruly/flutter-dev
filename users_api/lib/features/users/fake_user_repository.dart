import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});
  final bool fail;
  final Duration delay;
  final List<User> _items = [
    for (var id = 1; id <= 2; id++)
      User(
        id: id,
        name: 'User $id',
        username: 'user$id',
        email: 'user$id@example.com',
        phone: '',
        website: null,
        address: const Address(
          street: '',
          suite: '',
          city: 'Almaty',
          zipcode: '',
          geo: Geo(lat: 0, lng: 0),
        ),
        company: (name: '', catchPhrase: ''),
      ),
  ];
  Future<void> _wait() async {
    if (delay != Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<UsersResult> getAll() async {
    await _wait();
    return (items: List<User>.unmodifiable(_items), fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _wait();
    for (final user in _items) {
      if (user.id == id) return user;
    }
    throw const NotFoundException();
  }

  @override
  Future<User> create(User draft) async {
    await _wait();
    final user = User.fromJson({...draft.toJson(), 'id': _items.length + 1});
    _items.add(user);
    return user;
  }
}
