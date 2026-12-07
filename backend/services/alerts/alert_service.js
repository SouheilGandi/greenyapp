import { Alert } from "#models/alerts/alert.js";
import { Threshold } from "#models/thresholds/threshold.js";
import { fetchMonitoringData } from "#services/monitoring/monitoring_service.js";
import { processRoomReadings } from "#helpers/alerts/alert_helper.js";
import { AlertDelay } from "#config/alert/alert_delay.js";
import {
  upsertActiveAlertToRTDB,
  removeActiveAlertFromRTDB,
} from "#services/alerts/alert_rtdb.js";

//Scan alerts for one room
export async function scanOneRoom(userId, roomId) {
  if (!userId || !roomId) return;

  // fetch thresholds and readings (same as before)
  const thresholds = await Threshold.find({ userId, roomId }).lean();
  if (!thresholds.length) return;

  const readings = await fetchMonitoringData(userId, roomId);
  if (!readings) return;

  // Use shared processor
  const { bulkOps, rtdbUpserts, rtdbRemovals } = processRoomReadings(
    userId,
    roomId,
    readings,
    thresholds
  );

  if (bulkOps.length) {
    // 1) execute Mongo writes
    await Alert.bulkWrite(bulkOps);

    // 2) flush RTDB writes after Mongo success
    await Promise.all([
      ...rtdbUpserts.map((job) => upsertActiveAlertToRTDB(job)),
      ...rtdbRemovals.map((job) => removeActiveAlertFromRTDB(job)),
    ]);
  }
}

// Flag to prevent concurrent scanning operations
let isScanning = false;

export async function scanAlertsForAllRooms() {
  if (isScanning) return;

  isScanning = true;
  try {
    const rooms = await mongoose.model("Room").find({}, "_id userId").lean();
    await Promise.all(
      rooms.map(({ _id, userId }) => (userId ? scanOneRoom(userId, _id) : null))
    );
  } finally {
    isScanning = false;
  }
}

/**
 * Starts the periodic alert scanning process
 */
export function startAlertScanning() {
  // Run an initial scan immediately
  scanAlertsForAllRooms().catch((err) => {
    console.error("[startAlertScanning] Error in initial scan:", err);
  });

  const intervalId = setInterval(
    scanAlertsForAllRooms,
    AlertDelay.ALERT_SCANNING_SCHEDULE
  );
  console.log(
    `⏱️ Alert scanning scheduled every ${AlertDelay.ALERT_SCANNING_SCHEDULE} ms`
  );

  return intervalId;
}
