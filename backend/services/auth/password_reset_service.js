import { User } from "#models/auth/user.js";
import { PasswordResetToken } from "#models/auth/password_reset_token.js";
import { sendPasswordResetOTP } from "#services/email/email_service.js";

export const sendResetPasswordEmail = async (email) => {
  const user = await User.findOne({ email });
  if (!user) throw new Error("User not found");

  // Create 6-digit OTP token (expires in 5min)
  const reset = await PasswordResetToken.createToken(user._id);

  // Send OTP via email
  await sendPasswordResetOTP(user.email, user.firstName, reset.token);

  return true;
};
