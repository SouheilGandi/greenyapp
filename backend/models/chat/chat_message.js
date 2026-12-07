import { UserInfo } from "firebase-admin/auth";
import mongoose from "mongoose";

const chatMessageSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
      index: true,
    },
    senderRole: {
      type: String,
      enum: ["user", "admin"],
      required: true,
    },
    senderId: {
      type: mongoose.Schema.Types.ObjectId,
      required: true,
    },
    text: {
      type: String,
      required: true,
      trim: true,
    },

    expireAt: {
      type: Date,
      required: true,
    },
  },
  { timestamps: true }
);

chatMessageSchema.index({ expireAt: 1 }, { expireAfterSeconds: 0 });

export const ChatMessage = mongoose.model("ChatMessage", chatMessageSchema);
