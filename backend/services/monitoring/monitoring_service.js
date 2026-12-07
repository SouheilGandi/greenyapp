import { getRoomMonitoringPath } from "#utils/database/paths.js";
import { rt_database } from "#fb/admin";
import { RtDb } from "#constants/db_events.js";

export const fetchMonitoringData = async (userId, roomId) => {
  const ref = rt_database.ref(getRoomMonitoringPath(userId, roomId));
  const snapshot = await ref.once(RtDb.VALUE);
  return snapshot.exists() ? snapshot.val() : null;
};
