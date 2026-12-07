part of 'create_user_bloc.dart';

abstract class CreateUserEvent {}

class UserInfoChanged extends CreateUserEvent {
  final String email;
  final String password;
  final String? firstName;
  final String? lastName;
  final String? phoneNumber;
  final String? avatar;

  UserInfoChanged({
    required this.email,
    required this.password,
    this.firstName,
    this.lastName,
    this.phoneNumber,
    this.avatar,
  });
}

class RoomsChanged extends CreateUserEvent {
  final List<TempRoom> rooms;

  RoomsChanged(this.rooms);
}

class SensorsActionsChanged extends CreateUserEvent {
  final Map<int, List<String>> sensorsByIndex;
  final Map<int, List<String>> actionsByIndex;
  SensorsActionsChanged(this.sensorsByIndex, this.actionsByIndex);
}

class Submitted extends CreateUserEvent {}
