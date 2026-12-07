import mongoose from "mongoose";
import { Schema, model } from "mongoose";

const chatConversationSchema = new Schema(
  {
    userId: {
      type: Schema.Types.ObjectId,
      ref: "User",
      required: true,
      unique: true,
      index: true,
    },
    lastMessageAt: { type: Date },
    lastMessageText: { type: String },
    lastMessageSenderRole: {
      type: String,
      enum: ["user", "admin"],
    },
    lastAdminReadAt: { type: Date },
    lastUserReadAt: { type: Date },
  },
  { timestamps: true }
);

export const ChatConversation = model(
  "ChatConversation",
  chatConversationSchema
);
