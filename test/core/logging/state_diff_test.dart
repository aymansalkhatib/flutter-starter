import 'package:flutter_starter/core/logging/state_diff.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lists only the fields that changed', () {
    const before = 'SignInState(status: ViewStatus.initial, failure: null)';
    const after = 'SignInState(status: ViewStatus.loading, failure: null)';

    expect(StateDiff.describe(before, after), ['status: initial → loading']);
  });

  test('follows nested states with a dotted path', () {
    const before =
        'ProductsState(products: PaginationState<Product>(status: '
        'ViewStatus.loading, items: [], hasMore: true))';
    const after =
        'ProductsState(products: PaginationState<Product>(status: '
        'ViewStatus.success, items: [Product(id: 1), Product(id: 2)], '
        'hasMore: true))';

    expect(StateDiff.describe(before, after), [
      'products.status: loading → success',
      'products.items: [] → [2 items]',
    ]);
  });

  test('says a list changed when its length stayed the same', () {
    expect(
      StateDiff.describe('S(items: [A(id: 1)])', 'S(items: [A(id: 2)])'),
      ['items: [1 item] → [1 item] (changed)'],
    );
  });

  test('keeps a comma inside a value with its field', () {
    expect(
      StateDiff.describe(
        'P(title: Socks, blue, price: 5)',
        'P(title: Socks, red, price: 5)',
      ),
      ['title: Socks, blue → Socks, red'],
    );
  });

  test('shows the real difference when free text unbalances the brackets', () {
    const before =
        'ProductsState(products: PaginationState<Product>(status: '
        'ViewStatus.loading, items: [Product(id: 1, title: Nice :) phone)], '
        'hasMore: true))';
    const after =
        'ProductsState(products: PaginationState<Product>(status: '
        'ViewStatus.success, items: [Product(id: 1, title: Nice :) phone)], '
        'hasMore: true))';

    final [line] = StateDiff.describe(before, after);

    // Not field by field (a bracket in the title skews the nesting), but
    // the window around the first difference says what changed.
    final [was, now] = line.split(' → ');
    expect(was, contains('status: ViewStatus.loading'));
    expect(now, contains('status: ViewStatus.success'));
  });

  test('shows long texts around their first difference', () {
    final before = 'S(log: ${'x' * 80}A${'y' * 80})';
    final after = 'S(log: ${'x' * 80}B${'y' * 80})';

    final [line] = StateDiff.describe(before, after);

    expect(line, startsWith('log: …${'x' * 20}A'));
    expect(line, contains('→ …${'x' * 20}B'));
  });

  test('reads an empty string field', () {
    expect(
      StateDiff.describe(
        'S(query: , results: R(status: ViewStatus.initial))',
        'S(query: phone, results: R(status: ViewStatus.initial))',
      ),
      ['query: "" → phone'],
    );
  });

  test('compares plain values', () {
    expect(StateDiff.describe(1, 2), ['1 → 2']);
    expect(StateDiff.describe(1, 1), isEmpty);
  });
}
