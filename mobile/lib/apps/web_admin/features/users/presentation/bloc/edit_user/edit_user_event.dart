part of 'edit_user_bloc.dart';

abstract class EditUserEvent {}

class EditUserStarted extends EditUserEvent {
  final AdminUser user;
  EditUserStarted(this.user);
}

class EditUserInfoChanged extends EditUserEvent {
  final String? email;
  final String? password;
  final String? firstName;
  final String? lastName;
  final String? phoneNumber;
  final String? avatar;

  EditUserInfoChanged({
    this.email,
    this.password,
    this.firstName,
    this.lastName,
    this.phoneNumber,
    this.avatar,
  });
}

class EditRoomsChanged extends EditUserEvent {
  final List<Map<String, String>> rooms;
  EditRoomsChanged(this.rooms);
}

class EditSelectionsChanged extends EditUserEvent {
  final Map<int, List<String>> sensorsByIndex;
  final Map<int, List<String>> actionsByIndex;
  EditSelectionsChanged(this.sensorsByIndex, this.actionsByIndex);
}

class EditUserReset extends EditUserEvent {}

class EditUserSubmitted extends EditUserEvent {}
