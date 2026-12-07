import 'package:greenyapp/apps/mobile_user/features/action/data/models/action.dart';

abstract class ActionsRepository {
  Stream<List<ActionItem>> watch(String uid, String roomId);
  Future<void> toggle(String roomId, String name, bool state);
}
