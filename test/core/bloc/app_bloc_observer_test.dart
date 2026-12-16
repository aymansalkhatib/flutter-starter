import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/app_bloc_observer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/captured_logs.dart';

class _CounterCubit extends Cubit<int> {
  _CounterCubit() : super(0);

  void increment() => emit(state + 1);
}

sealed class _Event {}

final class _Renamed extends _Event {
  _Renamed(this.name);

  final String name;

  @override
  String toString() => '_Renamed(name: $name)';
}

final class _Login extends _Event {
  @override
  String toString() => '_Login(user: emily, password: hunter2)';
}

class _NameBloc extends Bloc<_Event, String> {
  _NameBloc() : super('Name(value: a, length: 1)') {
    on<_Renamed>(
      (event, emit) =>
          emit('Name(value: ${event.name}, length: ${event.name.length})'),
    );
    on<_Login>((event, emit) {});
  }
}

class _SessionCubit extends Cubit<String> {
  _SessionCubit() : super('Session(user: emily, accessToken: abc)');

  void renew() => emit('Session(user: emily, accessToken: def)');
}

void main() {
  late BlocObserver previous;

  setUp(() => previous = Bloc.observer);
  tearDown(() => Bloc.observer = previous);

  test('parses levels, falling back to changes', () {
    expect(BlocLogLevel.parse('ALL'), BlocLogLevel.all);
    expect(BlocLogLevel.parse('?'), BlocLogLevel.changes);
  });

  test('all: creation, each change and closing of a cubit', () async {
    final logs = captureLogs();
    Bloc.observer = const AppBlocObserver(level: BlocLogLevel.all);

    final cubit = _CounterCubit()..increment();
    await cubit.close();

    expect(logs.entries, hasLength(3));
    expect(logs.entries[0], contains('BLOC  ⊕ _CounterCubit'));
    expect(logs.entries[1], contains('◆ _CounterCubit'));
    expect(logs.entries[1], contains('0 → 1'));
    expect(logs.entries[2], contains('⊖ _CounterCubit'));
  });

  test('changes: a bloc event, then its transition field by field', () async {
    final logs = captureLogs();
    Bloc.observer = const AppBlocObserver();

    final bloc = _NameBloc()..add(_Renamed('abc'));
    await Future<void>.delayed(Duration.zero);
    await bloc.close();

    expect(logs.entries, hasLength(2));
    expect(logs.entries[0], contains('◇ _NameBloc ← _Renamed(name: abc)'));
    expect(logs.entries[1], contains('◆ _NameBloc ⇐ _Renamed'));
    expect(logs.entries[1], contains('value: a → abc'));
    expect(logs.entries[1], contains('length: 1 → 3'));
  });

  test('none: logs errors only', () async {
    final logs = captureLogs();
    Bloc.observer = const AppBlocObserver(level: BlocLogLevel.none);

    final cubit = _CounterCubit()..increment();
    await cubit.close();

    expect(logs.entries, isEmpty);
  });

  test('masks sensitive fields in changes and events', () async {
    final logs = captureLogs();
    Bloc.observer = const AppBlocObserver();

    final cubit = _SessionCubit()..renew();
    await cubit.close();
    final bloc = _NameBloc()..add(_Login());
    await Future<void>.delayed(Duration.zero);
    await bloc.close();

    expect(logs.text, contains('accessToken: •••••• (changed)'));
    expect(logs.text, contains('_Login(user: emily, password: ••••••)'));
    for (final secret in ['abc', 'def', 'hunter2']) {
      expect(logs.text, isNot(contains(secret)));
    }
  });
}
