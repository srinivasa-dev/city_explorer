import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../model/user_model.dart';
import '../repository/user_repository.dart';

// ── Events ──
abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

class LoadUsers extends UserEvent {}

class RefreshUsers extends UserEvent {}

class SearchUsers extends UserEvent {
  final String query;
  const SearchUsers(this.query);

  @override
  List<Object?> get props => [query];
}

// ── States ──
abstract class UserState extends Equatable {
  const UserState();

  @override
  List<Object?> get props => [];
}

class UserInitial extends UserState {}

class UserLoading extends UserState {}

class UserLoaded extends UserState {
  final List<User> users;
  final List<User> filteredUsers;
  final String searchQuery;

  const UserLoaded({
    required this.users,
    required this.filteredUsers,
    this.searchQuery = '',
  });

  @override
  List<Object?> get props => [users, filteredUsers, searchQuery];
}

class UserError extends UserState {
  final String message;
  const UserError(this.message);

  @override
  List<Object?> get props => [message];
}

// ── BLoC ──
class UserBloc extends Bloc<UserEvent, UserState> {
  final UserRepository _repository;

  UserBloc({UserRepository? repository})
      : _repository = repository ?? UserRepository(),
        super(UserInitial()) {
    on<LoadUsers>(_onLoadUsers);
    on<RefreshUsers>(_onRefreshUsers);
    on<SearchUsers>(_onSearchUsers);
  }

  Future<void> _onLoadUsers(LoadUsers event, Emitter<UserState> emit) async {
    emit(UserLoading());
    try {
      final users = await _repository.getUsers();
      emit(UserLoaded(users: users, filteredUsers: users));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onRefreshUsers(
      RefreshUsers event, Emitter<UserState> emit) async {
    try {
      final users = await _repository.getUsers(forceRefresh: true);
      final currentQuery =
          state is UserLoaded ? (state as UserLoaded).searchQuery : '';
      final filtered = _filterUsers(users, currentQuery);
      emit(UserLoaded(
        users: users,
        filteredUsers: filtered,
        searchQuery: currentQuery,
      ));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  void _onSearchUsers(SearchUsers event, Emitter<UserState> emit) {
    if (state is UserLoaded) {
      final currentState = state as UserLoaded;
      final filtered = _filterUsers(currentState.users, event.query);
      emit(UserLoaded(
        users: currentState.users,
        filteredUsers: filtered,
        searchQuery: event.query,
      ));
    }
  }

  List<User> _filterUsers(List<User> users, String query) {
    if (query.trim().isEmpty) return users;
    final lowerQuery = query.toLowerCase();
    return users
        .where((user) =>
            user.name.toLowerCase().contains(lowerQuery) ||
            user.email.toLowerCase().contains(lowerQuery) ||
            user.username.toLowerCase().contains(lowerQuery))
        .toList();
  }
}
