import { rt_database } from "#fb/admin";
import { getRoomAlertsPath } from "#utils/database/paths.js";

//Push to RTDB
export async function upsertActiveAlertToRTDB({
  userId,
  roomId,
  sensorName,
  payload,
}) {
  const ref = rt_database.ref(getRoomAlertsPath(userId, roomId, sensorName));
  await ref.update({ ...payload, status: "active", updatedAt: Date.now() });
}

//Once resolved or deleted , remove it from RTDB
export async function removeActiveAlertFromRTDB({
  userId,
  roomId,
  sensorName,
}) {
  const ref = rt_database.ref(getRoomAlertsPath(userId, roomId, sensorName));
  await ref.remove();
}
