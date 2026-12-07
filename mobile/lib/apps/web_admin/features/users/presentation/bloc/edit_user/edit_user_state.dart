part of 'edit_user_bloc.dart';

class EditUserState {
  final String? userId;
  final String? email;
  final String? password;
  final String? firstName;
  final String? lastName;
  final String? phoneNumber;
  final String? avatar;

  //Rooms
  final List<AdminRoom> initialRooms;
  final List<Map<String, String>> draftRooms;
  final bool roomsValid;

  //Selections
  final Map<String, List<String>> origSensorsByRoomId;
  final Map<String, List<String>> origActionsByRoomId;
  final Map<int, List<String>> draftSensorsByIndex;
  final Map<int, List<String>> draftActionsByIndex;
  final bool selectionsLoading;
  final bool selectionsReady;

  final bool submitting;
  final bool done;
  final String? error;

  const EditUserState({
    this.userId,
    this.email = '',
    this.password,
    this.firstName,
    this.lastName,
    this.phoneNumber,
    this.avatar,
    this.initialRooms = const [],
    this.draftRooms = const [],
    this.roomsValid = true,
    this.origSensorsByRoomId = const {},
    this.origActionsByRoomId = const {},
    this.draftSensorsByIndex = const {},
    this.draftActionsByIndex = const {},
    this.selectionsLoading = false,
    this.selectionsReady = false,
    this.submitting = false,
    this.done = false,
    this.error,
  });

  EditUserState copyWith({
    String? userId,
    String? email,
    String? password,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? avatar,
    List<AdminRoom>? initialRooms,
    List<Map<String, String>>? draftRooms,
    bool? roomsValid,
    Map<String, List<String>>? origSensorsByRoomId,
    Map<String, List<String>>? origActionsByRoomId,
    Map<int, List<String>>? draftSensorsByIndex,
    Map<int, List<String>>? draftActionsByIndex,
    bool? selectionsLoading,
    bool? selectionsReady,
    bool? submitting,
    bool? done,
    String? error,
  }) {
    return EditUserState(
      userId: userId ?? this.userId,
      email: email ?? this.email,
      password: password ?? this.password,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatar: avatar ?? this.avatar,
      initialRooms: initialRooms ?? this.initialRooms,
      draftRooms: draftRooms ?? this.draftRooms,
      roomsValid: roomsValid ?? this.roomsValid,
      origSensorsByRoomId: origSensorsByRoomId ?? this.origSensorsByRoomId,
      origActionsByRoomId: origActionsByRoomId ?? this.origActionsByRoomId,
      draftSensorsByIndex: draftSensorsByIndex ?? this.draftSensorsByIndex,
      draftActionsByIndex: draftActionsByIndex ?? this.draftActionsByIndex,
      selectionsLoading: selectionsLoading ?? this.selectionsLoading,
      selectionsReady: selectionsReady ?? this.selectionsReady,
      submitting: submitting ?? this.submitting,
      done: done ?? this.done,
      error: error,
    );
  }
}
