import mongoose from "mongoose";
import { rt_database } from "#fb/admin";
import { Threshold } from "#models/thresholds/threshold.js";
import { Alert } from "#models/alerts/alert.js";
import { Room } from "#models/rooms/room.js";
import { processRoomReadings } from "#helpers/alerts/alert_helper.js";
import {
  upsertActiveAlertToRTDB,
  removeActiveAlertFromRTDB,
} from "#services/alerts/alert_rtdb.js";
import { getRoomMonitoringPath } from "#utils/database/paths.js";
import { backfillActiveAlertsToRTDB } from "#services/alerts/backfill_alerts.js";
import { RtDb } from "#constants/db_events.js";

export async function startRealtimeAlertListeners(userId, roomId) {
  const ref = rt_database.ref(getRoomMonitoringPath(userId, roomId));

  console.log(
    `👂 Listening for monitoring changes at ${getRoomMonitoringPath(
      userId,
      roomId
    )}`
  );

  ref.on(RtDb.VALUE, async (snapshot) => {
    if (!snapshot.exists()) return;

    const readings = snapshot.val();

    // fetch thresholds
    const thresholds = await Threshold.find({ userId, roomId }).lean();
    if (!thresholds.length) return;

    // compute actions
    const { bulkOps, rtdbUpserts, rtdbRemovals } = processRoomReadings(
      userId,
      roomId,
      readings,
      thresholds
    );

    // Mongo write
    if (bulkOps.length) {
      try {
        await Alert.bulkWrite(bulkOps);
      } catch (err) {
        console.error(`[AlertRealtime] Bulk write failed:`, err);
        return;
      }
    }

    // RTDB sync
    await Promise.all([
      ...rtdbUpserts.map((job) => upsertActiveAlertToRTDB(job)),
      ...rtdbRemovals.map((job) => removeActiveAlertFromRTDB(job)),
    ]);
  });
}

export async function startAllRealtimeAlertListeners() {
  await backfillActiveAlertsToRTDB();
  const rooms = await mongoose.model("Room").find({}, "_id userId").lean();

  for (const { _id: roomId, userId } of rooms) {
    if (userId) {
      await startRealtimeAlertListeners(userId.toString(), roomId.toString());
    }
  }

  console.log(`✅ RTDB alert listeners started for ${rooms.length} rooms`);
}
