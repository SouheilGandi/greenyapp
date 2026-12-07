import mongoose from "mongoose";
import { sendError, sendSuccess } from "#utils/response.js";
import { HttpStatus } from "#constants/http_status.js";
import { Messages } from "#constants/messages.js";
import {
  upsertThreshold,
  getThresholdsForRoom,
  deleteOneThreshold,
  deleteAllThresholds,
} from "#services/thresholds/threshold_service.js";
import { Alert } from "#models/alerts/alert.js";
import { getRoomAlertsPath, roomBasePath } from "#utils/database/paths.js";
import { rt_database } from "#fb/admin";

export const createUpdateThreshold = async (req, res) => {
  const userId = req.user.id;
  const { roomId } = req.params;
  const { sensorName, warningMin, warningMax, criticalMin, criticalMax } =
    req.body;

  // Only require sensorName, threshold values are optional
  if (!sensorName) {
    return sendError(
      res,
      Messages.SENSOR_NAME_REQUIRED,
      HttpStatus.BAD_REQUEST
    );
  }

  // Check if at least one threshold value is provided
  if (
    warningMin === undefined &&
    warningMax === undefined &&
    criticalMin === undefined &&
    criticalMax === undefined
  ) {
    return sendError(
      res,
      Messages.THRESHOLD_VALUES_REQUIRED,
      HttpStatus.BAD_REQUEST
    );
  }

  if (!mongoose.Types.ObjectId.isValid(roomId)) {
    return sendError(res, Messages.INVALID_ID, HttpStatus.BAD_REQUEST);
  }

  try {
    const safeNumber = (value) => {
      if (value === undefined || value === null || value === "") {
        return undefined;
      }
      const num = Number(value);
      return isNaN(num) ? undefined : num;
    };

    const thresholdDoc = await upsertThreshold(userId, roomId, sensorName, {
      warningMin: safeNumber(warningMin),
      warningMax: safeNumber(warningMax),
      criticalMin: safeNumber(criticalMin),
      criticalMax: safeNumber(criticalMax),
    });

    console.log("Threshold added successfully");
    return sendSuccess(
      res,
      Messages.THRESHOLD_UPDATED,
      { threshold: thresholdDoc },
      HttpStatus.OK
    );
  } catch (err) {
    console.error("❌ Error in upsertThreshold:", err);

    switch (err.message) {
      case Messages.INVALID_ID:
        return sendError(res, Messages.INVALID_ID, HttpStatus.BAD_REQUEST);
      case Messages.SENSOR_NAME_REQUIRED:
        return sendError(
          res,
          Messages.SENSOR_NAME_REQUIRED,
          HttpStatus.BAD_REQUEST
        );
      case Messages.INVALID_THRESHOLD_ORDER:
        return sendError(
          res,
          Messages.INVALID_THRESHOLD_ORDER,
          HttpStatus.BAD_REQUEST
        );
      case Messages.THRESHOLD_VALUES_REQUIRED:
        return sendError(
          res,
          Messages.THRESHOLD_VALUES_REQUIRED,
          HttpStatus.BAD_REQUEST
        );
      default:
        // Handle dynamic validation messages from the service
        if (
          err.message.includes(Messages.NUMBER_MUST_BE_PROVIDED) ||
          err.message.includes(Messages.CANNOT_BE_GREATER_THAN) ||
          err.message.includes(Messages.CANNOT_BE_LESS_THAN)
        ) {
          return sendError(res, err.message, HttpStatus.BAD_REQUEST);
        }
        return sendError(
          res,
          Messages.INTERNAL_ERROR,
          HttpStatus.INTERNAL_SERVER_ERROR
        );
    }
  }
};

export const getRoomThresholds = async (req, res) => {
  const userId = req.user.id;
  const { roomId } = req.params;

  if (!mongoose.Types.ObjectId.isValid(roomId)) {
    return sendError(res, Messages.INVALID_ID, HttpStatus.BAD_REQUEST);
  }

  try {
    const thresholds = await getThresholdsForRoom(userId, roomId);
    console.log("Threshold fetched successfully : ", thresholds);
    return sendSuccess(
      res,
      Messages.THRESHOLDS_FETCHED,
      { thresholds },
      HttpStatus.OK
    );
  } catch (err) {
    console.error("❌ Error in getThresholdsForRoom:", err);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
};

export const deleteOneThresholdRoom = async (req, res) => {
  const userId = req.user.id;
  const { roomId, thresholdId } = req.params;

  if (
    !mongoose.Types.ObjectId.isValid(userId) ||
    !mongoose.Types.ObjectId.isValid(roomId) ||
    !mongoose.Types.ObjectId.isValid(thresholdId)
  ) {
    return sendError(res, Messages.INVALID_ID, HttpStatus.BAD_REQUEST);
  }

  try {
    const deleted = await deleteOneThreshold(userId, roomId, thresholdId);

    if (!deleted) {
      return sendError(
        res,
        Messages.THRESHOLD_NOT_FOUND_OR_FORBIDDEN,
        HttpStatus.NOT_FOUND
      );
    }

    // Instead of deleteMany, mark alerts as resolved
    await Alert.updateMany(
      {
        userId: deleted.userId,
        roomId: deleted.roomId,
        sensorName: deleted.sensorName,
        status: { $in: ["pending", "active"] },
      },
      {
        $set: {
          status: "resolved",
          resolvedAt: new Date(),
        },
      }
    );

    // 2. Remove related alerts from RTDB
    const alertsRef = rt_database.ref(
      getRoomAlertsPath(userId, roomId, deleted.sensorName)
    );
    await rt_database.ref(alertsRef).remove();

    console.log("Threshold and related alerts marked resolved successfully");
    return sendSuccess(
      res,
      Messages.THRESHOLD_DELETED,
      { threshold: deleted },
      HttpStatus.OK
    );
  } catch (err) {
    console.error("❌ Error in deleteThreshold:", err);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
};

export const clearThresholds = async (req, res) => {
  const userId = req.user.id;
  const { roomId } = req.params;

  if (
    !mongoose.Types.ObjectId.isValid(userId) ||
    !mongoose.Types.ObjectId.isValid(roomId)
  ) {
    return sendError(res, Messages.INVALID_ID, HttpStatus.BAD_REQUEST);
  }

  try {
    const result = await deleteAllThresholds(userId, roomId);

    // Mark all alerts as resolved
    await Alert.updateMany(
      {
        userId,
        roomId,
        status: { $in: ["pending", "active"] },
      },
      {
        $set: {
          status: "resolved",
          resolvedAt: new Date(),
        },
      }
    );

    // 2. Remove related alerts from RTDB
    const alertsRef = rt_database.ref(roomBasePath(userId, roomId) + "/alerts");
    await rt_database.ref(alertsRef).remove();

    console.log(
      "All thresholds deleted and related alerts resolved successfully"
    );
    return sendSuccess(
      res,
      Messages.ALL_THRESHOLDS_DELETED,
      { deletedCount: result.deletedCount },
      HttpStatus.OK
    );
  } catch (err) {
    console.error("❌ Error in deleteAllUserThresholds:", err);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
};
