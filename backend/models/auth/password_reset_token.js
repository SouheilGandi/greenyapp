import mongoose from "mongoose";
import ms from "ms";

const PasswordResetTokenSchema = new mongoose.Schema({
  user: {
    type: mongoose.Schema.Types.ObjectId,
    ref: "User",
    required: true,
  },
  token: {
    type: String,
    required: true,
    unique: true,
  },
  expiresAt: {
    type: Date,
    required: true,
  },
  used: {
    type: Boolean,
    default: false,
  },
});

PasswordResetTokenSchema.statics.createToken = async function (userId) {
  // Generate 6-digit OTP
  const otp = Math.floor(100000 + Math.random() * 900000).toString();
  
  // OTP valid for 5 minutes
  const expiresAt = new Date(Date.now() + ms("5m"));
  
  return this.create({ user: userId, token: otp, expiresAt });
};

export const PasswordResetToken = mongoose.model(
  "PasswordResetToken",
  PasswordResetTokenSchema
);
