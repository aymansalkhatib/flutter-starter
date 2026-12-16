import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/event_transformers.dart';
import 'package:flutter_test/flutter_test.dart';

class _Typed {
  const _Typed(this.text);

  final String text;
}

class _SearchBloc extends Bloc<_Typed, List<String>> {
  _SearchBloc() : super(const []) {
    on<_Typed>((event, emit) async {
      await Future<void>.delayed(const Duration(milliseconds: 30));
      emit([...state, event.text]);
    }, transformer: debounceRestartable(const Duration(milliseconds: 20)));
  }
}

void main() {
  test('handles only the last event after a pause', () async {
    final bloc = _SearchBloc()
      ..add(const _Typed('p'))
      ..add(const _Typed('ph'))
      ..add(const _Typed('pho'));

    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(bloc.state, ['pho']);
    await bloc.close();
  });

  test('a new event cancels the handler still running', () async {
    final bloc = _SearchBloc()..add(const _Typed('ph'));
    await Future<void>.delayed(const Duration(milliseconds: 25));

    bloc.add(const _Typed('phone'));
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(bloc.state, ['phone']);
    await bloc.close();
  });
}
