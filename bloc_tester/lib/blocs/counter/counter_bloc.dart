import 'package:flutter_bloc/flutter_bloc.dart';
import 'counter_event.dart';
import 'counter_state.dart';

/// Local BLoC for counter screen
/// Tests: Dynamic lifecycle (onCreate/onClose), screen-scoped state
class CounterBloc extends Bloc<CounterEvent, CounterState> {
  CounterBloc() : super(const CounterState()) {
    on<CounterIncremented>(_onIncremented);
    on<CounterDecremented>(_onDecremented);
    on<CounterReset>(_onReset);

    print('🟢 CounterBloc created');
  }

  void _onIncremented(CounterIncremented event, Emitter<CounterState> emit) {
    print('🟢 CounterBloc: Incrementing from ${state.count}');
    emit(state.copyWith(count: state.count + 1));
  }

  void _onDecremented(CounterDecremented event, Emitter<CounterState> emit) {
    print('🟢 CounterBloc: Decrementing from ${state.count}');
    emit(state.copyWith(count: state.count - 1));
  }

  void _onReset(CounterReset event, Emitter<CounterState> emit) {
    print('🟢 CounterBloc: Resetting to 0');
    emit(const CounterState(count: 0));
  }

  @override
  Future<void> close() {
    print('🟢 CounterBloc closed');
    return super.close();
  }
}
