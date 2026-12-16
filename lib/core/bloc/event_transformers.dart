import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stream_transform/stream_transform.dart';

export 'package:bloc_concurrency/bloc_concurrency.dart'
    show concurrent, droppable, restartable, sequential;

/// How a Bloc handles an event that arrives while the previous one of the
/// same type is still running. Pass one as `on<Event>(..., transformer:)`:
///
/// | Transformer | The new event... | For |
/// |---|---|---|
/// | `concurrent()` (default) | runs alongside | independent events |
/// | `sequential()` | waits its turn | ordered writes (a queue) |
/// | `droppable()` | is ignored | "load more", a submit button |
/// | `restartable()` | cancels the running one | the latest wins |
/// | [debounceRestartable] | waits for a pause, then cancels the running one | search as you type |
///
/// Waits until no event came for [duration], then handles only the last
/// one, cancelling the handler of the previous one if it still runs: the
/// screen never shows results for text the user already changed.
EventTransformer<E> debounceRestartable<E>(Duration duration) =>
    (events, mapper) => restartable<E>()(events.debounce(duration), mapper);
