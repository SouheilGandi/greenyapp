import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:greenyapp/core/di/service_locator.dart';
import 'package:greenyapp/features/room/data/models/room.dart';
import 'package:greenyapp/features/room/domain/repositories/room_repository.dart';
import 'package:greenyapp/features/room/presentation/widgets/room/room_card.dart';

class RoomLiveTile extends StatelessWidget {
  const RoomLiveTile(this.initial, {super.key});

  final Room initial;

  @override
  Widget build(BuildContext context) {
    final repo = sl<RoomRepository>();
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return StreamBuilder<Room>(
      stream: repo.watchRoom(uid, initial.roomId),
      initialData: initial, // REST stub
      builder:
          (_, snap) =>
              RoomCard(room: snap.data!, onMenuTap: () {}), // ← your old card
    );
  }
}
