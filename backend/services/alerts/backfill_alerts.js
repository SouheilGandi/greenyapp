import { Alert } from "#models/alerts/alert.js";
import { upsertActiveAlertToRTDB } from "#services/alerts/alert_rtdb.js";

//repopulates RTDB from Mongo at startup
export async function backfillActiveAlertsToRTDB() {
  console.log("🔄 Backfilling active alerts into RTDB...");
  const activeAlerts = await Alert.find({ status: "active" }).lean();
  console.log(`Found ${activeAlerts.length} active alerts to backfill.`);

  const jobs = activeAlerts.map((a) =>
    upsertActiveAlertToRTDB({
      userId: String(a.userId),
      roomId: String(a.roomId),
      sensorName: a.sensorName,
      payload: {
        sensorName: a.sensorName,
        type: a.type,
        message: a.message,
        measuredValue: a.measuredValue,
        thresholdValue: a.thresholdValue,
        firstDetectedAt: a.firstDetectedAt
          ? new Date(a.firstDetectedAt).getTime()
          : Date.now(),
        lastBreachAt: a.lastBreachAt
          ? new Date(a.lastBreachAt).getTime()
          : Date.now(),
        createdAt: a.createdAt ? new Date(a.createdAt).getTime() : Date.now(),
      },
    })
  );

  await Promise.all(jobs);
  console.log("✅ Backfill complete: RTDB is now synced with Mongo.");
}
