import mongoose from "mongoose";

const actionSchema = new mongoose.Schema(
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
    name: {
      type: String,
      enum: ["waterflow", "nutrientA", "nutrientB", "phDown"],
      required: true,
    },
    state: {
      type: String,
      enum: ["on", "off"],
      required: true,
      default: "off",
    },
    requestedAt: Date,
    executedAt: Date,
  },
  { timestamps: true, versionKey: false }
);

export const Action = mongoose.model("Action", actionSchema);
