import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

class ListeState<T> {
  const ListeState({this.loading = true, this.items = const [], this.error});
  final bool loading;
  final List<T> items;
  final Object? error;
}

/// Base des cubits qui affichent une liste Firestore en temps réel.
abstract class ListeCubit<T> extends Cubit<ListeState<T>> {
  ListeCubit(Stream<List<T>> source) : super(ListeState<T>()) {
    _subscription = source.listen(
      (items) => emit(ListeState(loading: false, items: items)),
      onError: (Object error) => emit(ListeState(loading: false, error: error)),
    );
  }

  late final StreamSubscription<List<T>> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
