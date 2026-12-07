import mongoose from "mongoose";
import { sendError, sendSuccess } from "#utils/response.js";
import { Messages } from "#constants/messages.js";
import { HttpStatus } from "#constants/http_status.js";
import { Alert } from "#models/alerts/alert.js";
import { assertRoomOwned } from "#helpers/ownership.js";

export const getRoomActiveAlerts = async (req, res) => {
  try {
    const { roomId } = req.params;
    await assertRoomOwned({ roomId, userId: req.user.id });

    const activeAlerts = await Alert.find({
      userId: req.user.id,
      roomId,
      status: "active",
    })
      .sort({ createdAt: -1 })
      .lean();

    return sendSuccess(
      res,
      Messages.ALERTS_SENT,
      { activeAlerts },
      HttpStatus.OK
    );
  } catch (err) {
    console.error("❌ Error in getRoomActiveAlerts:", err);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
};

export const getResolvedAlertsHistory = async (req, res) => {
  try {
    const { roomId } = req.params;
    const limit = Math.max(1, parseInt(req.query.limit, 10) || 20);

    await assertRoomOwned({ roomId, userId: req.user.id });

    const history = await Alert.find({
      userId: req.user.id,
      roomId,
      status: "resolved",
    })
      .sort({ resolvedAt: -1 })
      .limit(limit)
      .lean();

    return sendSuccess(
      res,
      Messages.ALERT_HISTORY_SENT,
      { history },
      HttpStatus.OK
    );
  } catch (err) {
    console.error("❌ Error in getResolvedAlertsHistory:", err);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
};
