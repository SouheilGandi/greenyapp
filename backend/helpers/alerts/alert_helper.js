import { AlertDelay } from "#config/alert/alert_delay.js";

export function getReadingStatus(sensor, readingValue, thresholdDoc) {
  if (typeof readingValue !== "number" || isNaN(readingValue)) {
    console.warn(
      `[getReadingStatus] Invalid reading value for ${sensor}: ${readingValue}`
    );
    return null;
  }

  if (!thresholdDoc) {
    console.warn(`[getReadingStatus] Missing threshold document for ${sensor}`);
    return null;
  }

  const { warningMin, warningMax, criticalMin, criticalMax } = thresholdDoc;

  if (criticalMin !== undefined && readingValue <= criticalMin) {
    return {
      type: "critical",
      thresholdValue: criticalMin,
      message: `${sensor} (${readingValue}) fell below critical minimum (${criticalMin}).`,
    };
  }

  if (criticalMax !== undefined && readingValue >= criticalMax) {
    return {
      type: "critical",
      thresholdValue: criticalMax,
      message: `${sensor} (${readingValue}) exceeded critical maximum (${criticalMax}).`,
    };
  }

  if (warningMin !== undefined && readingValue <= warningMin) {
    return {
      type: "warning",
      thresholdValue: warningMin,
      message: `${sensor} (${readingValue}) fell below warning minimum (${warningMin}).`,
    };
  }

  if (warningMax !== undefined && readingValue >= warningMax) {
    return {
      type: "warning",
      thresholdValue: warningMax,
      message: `${sensor} (${readingValue}) exceeded warning maximum (${warningMax}).`,
    };
  }

  // No breach detected
  return null;
}

/* helper exported for threshold deletes */
export async function resolveSensorAlerts({
  userId,
  roomId,
  sensorName,
  session,
}) {
  await Alert.updateMany(
    { userId, roomId, sensorName, status: { $in: ["active", "pending"] } },
    {
      $set: {
        status: "resolved",
        resolvedAt: new Date(),
        updatedAt: new Date(),
      },
    },
    { session }
  );
}

/*
 * This function does NOT perform DB writes. It only produces the work lists.
 * Caller is responsible for running Alert.bulkWrite(...) and flush RTDB jobs.
 */
export function processRoomReadings(userId, roomId, readings, thresholds) {
  const debounceCache =
    processRoomReadings.__debounceCache ||
    (processRoomReadings.__debounceCache = new Map());
  const keyFor = (rId, sensor) => `${rId}:${sensor}`;

  const now = Date.now();
  const debounceMs = AlertDelay.ALERT_CONSECUTIVE_TRIGGER_DELAY_MS;
  const hysteresisPc = 0.05; // 5%
  const bulkOps = [];
  const rtdbUpserts = [];
  const rtdbRemovals = [];

  if (!Array.isArray(thresholds) || !thresholds.length) {
    return { bulkOps, rtdbUpserts, rtdbRemovals };
  }

  for (const th of thresholds) {
    const sensorName = th.sensorName;
    const reading = readings?.[sensorName];
    const cacheK = keyFor(String(roomId), sensorName);

    // 1) Missing or NaN → resolve + remove RTDB
    if (typeof reading !== "number" || Number.isNaN(reading)) {
      // remove debounce entry
      debounceCache.delete(cacheK);

      bulkOps.push({
        updateMany: {
          filter: {
            userId,
            roomId,
            sensorName,
            status: { $in: ["active", "pending"] },
          },
          update: { $set: { status: "resolved", resolvedAt: new Date() } },
        },
      });

      rtdbRemovals.push({
        userId: String(userId),
        roomId: String(roomId),
        sensorName,
      });
      continue;
    }

    // 2) Determine breach using helper
    const breach = getReadingStatus(sensorName, reading, th);
    if (breach) {
      // debounce: store firstSeen time if not present
      const firstSeen = debounceCache.get(cacheK) ?? now;
      debounceCache.set(cacheK, firstSeen);

      if (now - firstSeen < debounceMs) {
        // not yet old enough -> wait
        continue;
      }

      // Past debounce window -> promote to active
      debounceCache.delete(cacheK);

      bulkOps.push({
        updateOne: {
          filter: { userId, roomId, sensorName },
          update: {
            $setOnInsert: {
              userId,
              roomId,
              sensorName,
              firstDetectedAt: new Date(firstSeen),
            },
            $set: {
              type: breach.type,
              message: breach.message,
              measuredValue: reading,
              thresholdValue: breach.thresholdValue,
              lastBreachAt: new Date(),
              status: "active",
              resolvedAt: null,
            },
          },
          upsert: true,
        },
      });

      rtdbUpserts.push({
        userId: String(userId),
        roomId: String(roomId),
        sensorName,
        payload: {
          sensorName,
          type: breach.type,
          message: breach.message,
          measuredValue: reading,
          thresholdValue: breach.thresholdValue,
          firstDetectedAt: firstSeen,
          lastBreachAt: now,
          createdAt: now,
        },
      });

      continue;
    }

    // 3) No breach -> consider resolving if comfortably safe using hysteresis
    debounceCache.delete(cacheK);

    const safeHigh = th.warningMax ?? th.criticalMax;
    const safeLow = th.warningMin ?? th.criticalMin;

    const upperBand =
      safeHigh !== undefined ? safeHigh * (1 - hysteresisPc) : Infinity;
    const lowerBand =
      safeLow !== undefined ? safeLow * (1 + hysteresisPc) : -Infinity;
    const comfortablySafe = reading < upperBand && reading > lowerBand;

    if (comfortablySafe) {
      bulkOps.push({
        updateMany: {
          filter: {
            userId,
            roomId,
            sensorName,
            status: { $in: ["pending", "active"] },
          },
          update: { $set: { status: "resolved", resolvedAt: new Date() } },
        },
      });

      rtdbRemovals.push({
        userId: String(userId),
        roomId: String(roomId),
        sensorName,
      });
    }
  } // end for thresholds

  return { bulkOps, rtdbUpserts, rtdbRemovals };
}
