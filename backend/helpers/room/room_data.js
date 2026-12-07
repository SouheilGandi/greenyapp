import { getRoomPath } from "#utils/database/paths.js";
import { rt_database } from "#fb/admin";
import { RtDb } from "#constants/db_events.js";

//Fetch the data from firebase real time (raw data)
export async function fetchRawRoomData(userId, roomId) {
  const ref = rt_database.ref(getRoomPath(userId, roomId));
  const snapshot = await ref.once(RtDb.VALUE);
  return snapshot.exists() ? snapshot.val() : null;
}

export function parseLocalTimestamp(ts) {
  if (ts === null || ts === undefined) return null;
  if (typeof ts === "number") {
    return new Date(ts);
  }
  if (typeof ts === "string" && ts.trim() !== "") {
    const d = new Date(ts);
    return isNaN(d.getTime()) ? null : d;
  }
  return null;
}

//Compute the connected status : connected <= 5s helper
export function connectionStatus(lastUpdated) {
  const dateObj = parseLocalTimestamp(lastUpdated);
  if (!dateObj) return false;
  return Date.now() - dateObj.getTime() <= 5_000; // online if <5 s old
}
