import mongoose from "mongoose";

const thresholdSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },
    roomId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "Room",
      required: true,
    },
    sensorName: {
      type: String,
      required: true,
      trim: true,
    },
    warningMin: {
      type: Number,
      // required: true,
    },
    warningMax: {
      type: Number,
      // required: true,
    },
    criticalMin: {
      type: Number,
      //required: true,
    },
    criticalMax: {
      type: Number,
      //required: true,
    },
  },
  {
    timestamps: true,
  }
);

//to ensure uniqueness
thresholdSchema.index(
  { userId: 1, roomId: 1, sensorName: 1 },
  { unique: true }
);

export const Threshold = mongoose.model("Threshold", thresholdSchema);
