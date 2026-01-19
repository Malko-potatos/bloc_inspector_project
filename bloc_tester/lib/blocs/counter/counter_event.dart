import 'package:equatable/equatable.dart';

/// CounterBloc Events
abstract class CounterEvent extends Equatable {
  const CounterEvent();

  @override
  List<Object?> get props => [];
}

/// Event to increment counter
class CounterIncremented extends CounterEvent {
  const CounterIncremented();
}

/// Event to decrement counter
class CounterDecremented extends CounterEvent {
  const CounterDecremented();
}

/// Event to reset counter
class CounterReset extends CounterEvent {
  const CounterReset();
}
