import 'package:equatable/equatable.dart';

/// CounterBloc State - Simple integer state for lifecycle testing
class CounterState extends Equatable {
  final int count;

  const CounterState({this.count = 0});

  CounterState copyWith({int? count}) {
    return CounterState(count: count ?? this.count);
  }

  /// AI-friendly JSON serialization
  Map<String, dynamic> toJson() {
    return {'count': count};
  }

  @override
  List<Object?> get props => [count];

  @override
  String toString() => 'CounterState(count: $count)';
}
