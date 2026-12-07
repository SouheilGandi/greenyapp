import crypto from "crypto";
import { getUserTokens } from "#services/notifications/device_token_service.js";
import { fcm } from "#fb/admin";
import { Messages } from "#constants/messages.js";
import util from "util";

/**
 * Returns non-negative 31-bit integer so Flutter local notifications accept it.
 */
export function notificationIdFor(roomId, sensorName) {
  const h = crypto
    .createHash("md5")
    .update(`${roomId}-${sensorName}`)
    .digest("hex");
  return parseInt(h.slice(0, 8), 16) & 0x7fffffff;
}

//internal use only : send data-only FCM to all user devices
async function sendToUser(userId, data) {
  const tokens = await getUserTokens(userId);
  if (!tokens || tokens.length === 0) {
    console.log(`[Notif]No device tokens for user ${userId}`);
    return null;
  }
  const tokenList = tokens.map((t) => t.token);
  console.log(
    `[Notif] sending to user=${userId} tokensCount=${tokenList.length}`,
  );

  // Build human-friendly title/body for the system notification
  const title =
    (data.roomName ? `${data.roomName} • ` : "") +
    (data.type ? data.type.toUpperCase() : "Alert");
  const body = data.message || `${data.sensorName ?? "Sensor"} breached`;

  const message = {
    notification: {
      title,
      body,
    },
    data: {
      ...Object.fromEntries(
        Object.entries(data).map(([k, v]) => [
          k,
          typeof v === "string" ? v : String(v ?? ""),
        ]),
      ),
    },
    android: {
      priority: "high",
      notification: {
        channelId: "alerts_channel",
        defaultVibrateTimings: true,
        defaultSound: true,
      },
    },
    tokens: tokenList,
    apns: {
      headers: { "apns-priority": "10" },
      payload: {
        aps: {
          alert: { title, body },
          "content-available": 1,
        },
      },
    },
  };

  try {
    const resp = await fcm.sendEachForMulticast(message);
    console.log(`[Notif] FCM response: ${util.inspect(resp, { depth: 2 })}`);
    //Clean up invalid tokens
    if (resp && resp.responses) {
      const toRemove = [];
      resp.responses.forEach((r, i) => {
        if (r.error) {
          const errCode = r.error.code || r.error;
          if (
            errCode === Messages.INVALID_REGISTRATION_TOKEN ||
            errCode === Messages.TOKEN_NOT_REGISTERED
          ) {
            toRemove.push(tokenList[i]);
          }
        }
      });
      if (toRemove.length) {
        console.log(
          `[Notif] Removing ${toRemove.length} invalid tokens for user ${userId}`,
        );
        //remove tokens from db and import devicetoken model lazy to avoid circular imports
        const DeviceToken = (
          await import("#models/notifications/device_token.js")
        ).default;
        await DeviceToken.deleteMany({ token: { $in: toRemove } });
      }
    }
    return resp;
  } catch (error) {
    console.error(`[Notif] Error sending notification: ${error}`);
    throw error;
  }
}

//PUBLIC APIS push active and resolved alerts

export async function pushAlertActive({
  userId,
  roomId,
  roomName = "",
  sensorName,
  type,
  message,
  measuredValue,
  thresholdValue,
}) {
  const id = notificationIdFor(String(roomId), sensorName);
  const data = {
    kind: "alert_active",
    notificationId: String(id),
    roomId: String(roomId),
    roomName: roomName || "",
    sensorName,
    type: type || "",
    message: message || "",
    measuredValue: String(measuredValue ?? ""),
    thresholdValue: String(thresholdValue ?? ""),
    createdAt: new Date().toISOString(),
  };
  return sendToUser(userId, data);
}

export async function pushAlertResolved({ userId, roomId, sensorName }) {
  const id = notificationIdFor(String(roomId), sensorName);
  const data = {
    kind: "alert_resolved",
    notificationId: String(id),
    roomId: String(roomId),
    sensorName,
  };
  return sendToUser(userId, data);
}
