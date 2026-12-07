import 'package:firebase_database/firebase_database.dart';
import 'package:greenyapp/apps/mobile_user/features/action/data/models/action.dart';

class ActionRealtimeDatasource {
  Stream<List<ActionItem>> watch(String uid, String roomId) => FirebaseDatabase
      .instance
      .ref('users/$uid/rooms/$roomId/actions')
      .onValue
      .map((ev) {
        if (ev.snapshot.value is! Map) return const <ActionItem>[];
        final map = Map<String, dynamic>.from(ev.snapshot.value as Map);
        return map.entries
            .map(
              (e) => ActionItem(
                name: e.key,
                state: (e.value as Map)['state'] == 'on',
              ),
            )
            .toList(growable: false);
      });
}
