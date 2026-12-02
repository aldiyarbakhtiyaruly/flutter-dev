import 'package:flutter/foundation.dart';

import 'book.dart';

class Cart extends ChangeNotifier {
  final Map<Book, int> _qty = {};

  List<Book> get items {
    return List.unmodifiable(_qty.keys);
  }

  int get count => _qty.length;

  int qtyOf(Book book) {
    return _qty[book] ?? 0;
  }

  int get totalQuantity {
    return _qty.values.fold<int>(0, (sum, quantity) => sum + quantity);
  }

  int get total {
    int sum = 0;

    _qty.forEach((book, quantity) {
      sum += book.price * quantity;
    });

    return sum;
  }

  bool add(Book book) {
    final bool isNew = !_qty.containsKey(book);

    _qty[book] = (_qty[book] ?? 0) + 1;

    notifyListeners();

    return isNew;
  }

  void decrement(Book book) {
    final int? current = _qty[book];

    if (current == null) {
      return;
    }

    if (current <= 1) {
      _qty.remove(book);
    } else {
      _qty[book] = current - 1;
    }

    notifyListeners();
  }


  void remove(Book book) {
    if (_qty.remove(book) != null) {
      notifyListeners();
    }
  }

  void clear() {
    if (_qty.isEmpty) {
      return;
    }

    _qty.clear();

    notifyListeners();
  }
}
