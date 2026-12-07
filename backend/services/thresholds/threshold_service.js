import mongoose from "mongoose";
import { Threshold } from "#models/thresholds/threshold.js";
import { Messages } from "#constants/messages.js";

//Create or update if it's already created
export async function upsertThreshold(
  userId,
  roomId,
  sensorName,
  { warningMin, warningMax, criticalMin, criticalMax }
) {
  if (
    !mongoose.Types.ObjectId.isValid(userId) ||
    !mongoose.Types.ObjectId.isValid(roomId)
  ) {
    throw new Error(Messages.INVALID_ID);
  }

  if (typeof sensorName !== "string" || sensorName.trim() === "") {
    throw new Error(Messages.SENSOR_NAME_REQUIRED);
  }

  const thresholdValues = { warningMin, warningMax, criticalMin, criticalMax };
  for (const [key, value] of Object.entries(thresholdValues)) {
    if (value !== undefined && value !== null && typeof value !== "number") {
      throw new Error(`${key} must be a number if provided`);
    }
  }

  // Validate threshold order logic only for provided values
  validateThresholdOrder({ warningMin, warningMax, criticalMin, criticalMax });

  // Find if a threshold already exists
  const filter = {
    userId: userId,
    roomId: roomId,
    sensorName: sensorName,
  };

  const update = {};
  if (warningMin !== undefined && warningMin !== null)
    update.warningMin = warningMin;
  if (warningMax !== undefined && warningMax !== null)
    update.warningMax = warningMax;
  if (criticalMin !== undefined && criticalMin !== null)
    update.criticalMin = criticalMin;
  if (criticalMax !== undefined && criticalMax !== null)
    update.criticalMax = criticalMax;

  // If no threshold values provided, throw error
  if (Object.keys(update).length === 0) {
    throw new Error("At least one threshold value must be provided");
  }

  const opts = {
    new: true,
    upsert: true, // create if not exists
    setDefaultsOnInsert: true,
    runValidators: true,
  };

  const thresholdDoc = await Threshold.findOneAndUpdate(
    filter,
    update,
    opts
  ).lean();
  return thresholdDoc;
}

// Helper function to validate threshold order
function validateThresholdOrder({
  warningMin,
  warningMax,
  criticalMin,
  criticalMax,
}) {
  // Warning range validation
  if (
    warningMin !== undefined &&
    warningMin !== null &&
    warningMax !== undefined &&
    warningMax !== null
  ) {
    if (warningMin > warningMax) {
      throw new Error("warningMin cannot be greater than warningMax");
    }
  }

  // Critical range validation
  if (
    criticalMin !== undefined &&
    criticalMin !== null &&
    criticalMax !== undefined &&
    criticalMax !== null
  ) {
    if (criticalMin > criticalMax) {
      throw new Error("criticalMin cannot be greater than criticalMax");
    }
  }
}

//Fetch all thresholds for a given user & room
export async function getThresholdsForRoom(userId, roomId) {
  if (
    !mongoose.Types.ObjectId.isValid(userId) ||
    !mongoose.Types.ObjectId.isValid(roomId)
  ) {
    throw new Error(Messages.INVALID_ID);
  }
  return await Threshold.find({
    userId: userId,
    roomId: roomId,
  })
    .select("-__v")
    .lean();
}

// Delete a single threshold (by its ID) if it belongs to this user
export async function deleteOneThreshold(userId, roomId, thresholdId) {
  if (
    !mongoose.Types.ObjectId.isValid(userId) ||
    !mongoose.Types.ObjectId.isValid(roomId) ||
    !mongoose.Types.ObjectId.isValid(thresholdId)
  ) {
    throw new Error(Messages.INVALID_ID);
  }

  const deleted = await Threshold.findOneAndDelete({
    _id: thresholdId,
    userId: userId,
    roomId: roomId,
  }).lean();

  return deleted; // null if not found or belongs to another user
}

// Delete all thresholds if it belongs to this user
export async function deleteAllThresholds(userId, roomId) {
  if (
    !mongoose.Types.ObjectId.isValid(userId) ||
    !mongoose.Types.ObjectId.isValid(roomId)
  ) {
    throw new Error(Messages.INVALID_ID);
  }

  const deleted = await Threshold.deleteMany({
    userId: userId,
    roomId: roomId,
  }).lean();

  return deleted; // null if not found or belongs to another user
}
