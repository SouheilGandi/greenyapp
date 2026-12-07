// services/notifications/alert_notification_listener.js
import mongoose from "mongoose";
import { rt_database } from "#fb/admin";
import { RtDb } from "#constants/db_events.js";
import {
  pushAlertActive,
  pushAlertResolved,
} from "#services/notifications/notification_service.js";
import { getRoomAlertsRootPath } from "#utils/database/paths.js";

/*
 Attaching notif listeners for a single room using rising/falling edge :
 - child_added => new alert created (rising edge)
 - child_removed => alert resolved (falling edge)
 Suppress pushes for children that existed at attach time (backfill/old alerts).
*/
export function startAlertNotificationListener(userId, roomId) {
  const path = getRoomAlertsRootPath(userId, roomId);
  const ref = rt_database.ref(path);

  console.log(`[AlertNotif] attaching listeners for ${path}`);

  // Step 1: fetch existing children and suppress them
  ref
    .once(RtDb.VALUE)
    .then((snap) => {
      const existing = snap.exists() ? Object.keys(snap.val() || {}) : [];
      const existingSet = new Set(existing);

      console.log(
        `[AlertNotif] existing alerts at ${path}: ${existing.length} keys — suppressing initial adds`,
      );

      // Rising edge (new child)
      ref.on(RtDb.CHILD_ADDED, async (snapshot) => {
        try {
          if (!snapshot.exists()) return;
          const sensorName = snapshot.key;
          const payload = snapshot.val();

          // skip first event for pre-existing children
          if (existingSet.has(sensorName)) {
            existingSet.delete(sensorName);
            return;
          }

          console.log(
            `[AlertNotif] child_added user=${userId} room=${roomId} sensor=${sensorName} payload=${JSON.stringify(
              payload,
            )}`,
          );

          await pushAlertActive({
            userId,
            roomId,
            roomName: payload.roomName || "",
            sensorName,
            type: payload.type,
            message: payload.message,
            measuredValue: payload.measuredValue,
            thresholdValue: payload.thresholdValue,
          });
        } catch (err) {
          console.error(
            `[AlertNotif] child_added handler error user=${userId} room=${roomId}`,
            err,
          );
        }
      });

      // Falling edge (child removed)
      ref.on(RtDb.CHILD_REMOVED, async (snapshot) => {
        try {
          const sensorName = snapshot.key;
          console.log(
            `[AlertNotif] child_removed user=${userId} room=${roomId} sensor=${sensorName}`,
          );
          await pushAlertResolved({ userId, roomId, sensorName });
        } catch (err) {
          console.error(
            `[AlertNotif] child_removed handler error user=${userId} room=${roomId}`,
            err,
          );
        }
      });
    })
    .catch((err) => {
      console.error(
        `[AlertNotif] failed to read existing children for ${path}:`,
        err,
      );
      // Fallback: still attach listeners (without suppression)
      ref.on(RtDb.CHILD_ADDED, async (snapshot) => {
        if (!snapshot.exists()) return;
        const sensorName = snapshot.key;
        const payload = snapshot.val();
        console.log(
          `[AlertNotif] child_added (no suppression) user=${userId} room=${roomId} sensor=${sensorName}`,
        );
        await pushAlertActive({
          userId,
          roomId,
          roomName: payload.roomName || "",
          sensorName,
          type: payload.type,
          message: payload.message,
          measuredValue: payload.measuredValue,
          thresholdValue: payload.thresholdValue,
        });
      });

      ref.on(RtDb.CHILD_REMOVED, async (snapshot) => {
        const sensorName = snapshot.key;
        console.log(
          `[AlertNotif] child_removed (no suppression) user=${userId} room=${roomId} sensor=${sensorName}`,
        );
        await pushAlertResolved({ userId, roomId, sensorName });
      });
    });
}

// Attach listeners for all rooms
export async function startAllAlertNotificationListeners() {
  const rooms = await mongoose.model("Room").find({}, "_id userId").lean();
  for (const { _id: roomId, userId } of rooms) {
    if (!userId) continue;
    startAlertNotificationListener(String(userId), String(roomId));
  }
  console.log(`[AlertNotif] listeners started for ${rooms.length} rooms`);
}
