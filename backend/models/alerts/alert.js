import mongoose from "mongoose";

const alertSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
      index: true,
    },
    roomId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "Room",
      required: true,
      index: true,
    },
    sensorName: {
      type: String,
      required: true,
      trim: true,
      lowercase: true,
    },
    type: {
      type: String,
      enum: ["warning", "critical"],
      required: true,
    },
    message: { type: String, required: true },
    measuredValue: { type: Number, required: true },
    thresholdValue: { type: Number, required: true },
    status: {
      type: String,
      enum: ["pending", "active", "resolved"],
      default: "pending",
      index: true,
    },
    firstDetectedAt: Date,
    lastBreachAt: Date,
    resolvedAt: Date,
  },
  {
    timestamps: true,
    versionKey: false,
  }
);

//  Hot-path compound index: speeds 99 % of queries
alertSchema.index(
  { userId: 1, roomId: 1, sensorName: 1, status: 1 },
  { name: "userRoomSensorStatus" }
);

//  TTL – only delete RESOLVED alerts 30 d after resolution
alertSchema.index(
  { resolvedAt: 1 },
  {
    expireAfterSeconds: 60 * 60 * 24 * 30, // 30 days
    partialFilterExpression: { status: "resolved" },
    name: "ttl_resolved",
  }
);

/* ──────────────────────────────────────────────────────────────
   Query helpers (optional sugar)
   ------------------------------------------------------------------ */
alertSchema.query.byRoom = function (userId, roomId) {
  return this.where({ userId, roomId });
};

/* ────────────────────────────────────────────────────────────── */

export const Alert = mongoose.model("Alert", alertSchema);
