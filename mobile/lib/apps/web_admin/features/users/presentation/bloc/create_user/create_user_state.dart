part of 'create_user_bloc.dart';

class TempRoom {
  final String name;
  final String mode;
  TempRoom({required this.name, required this.mode});
}

class CreateUserState {
  // step 1 ( add users basic infos )
  final String email;
  final String password;
  final String? firstName;
  final String? lastName;
  final String? phoneNumber;
  final String? avatar;

  // step 2 ( add rooms )
  final List<TempRoom> rooms;

  // step 3 ( add sensors/actions )
  final Map<int, List<String>> sensorsByIndex;
  final Map<int, List<String>> actionsByIndex;

  // misc
  final bool submitting;
  final String? error;
  final bool done;

  const CreateUserState({
    this.email = '',
    this.password = '',
    this.firstName,
    this.lastName,
    this.phoneNumber,
    this.avatar,
    this.rooms = const [],
    this.sensorsByIndex = const {},
    this.actionsByIndex = const {},
    this.submitting = false,
    this.error,
    this.done = false,
  });

  CreateUserState copyWith({
    String? email,
    String? password,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? avatar,
    List<TempRoom>? rooms,
    Map<int, List<String>>? sensorsByIndex,
    Map<int, List<String>>? actionsByIndex,
    bool? submitting,
    String? error,
    bool? done,
  }) {
    return CreateUserState(
      email: email ?? this.email,
      password: password ?? this.password,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatar: avatar ?? this.avatar,
      rooms: rooms ?? this.rooms,
      sensorsByIndex: sensorsByIndex ?? this.sensorsByIndex,
      actionsByIndex: actionsByIndex ?? this.actionsByIndex,
      submitting: submitting ?? this.submitting,
      error: error,
      done: done ?? this.done,
    );
  }
}
