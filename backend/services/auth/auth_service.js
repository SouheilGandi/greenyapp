import { User } from "#models/auth/user.js";
import { Messages } from "#constants/messages.js";
import { generateTokens } from "#helpers/auth/generate_tokens.js";
import { RefreshToken } from "#models/auth/refresh_token.js";
import { createHash } from "crypto";
import { adminAuth } from "#fb/admin";

// Login using email and password

export const loginUser = async (email, password) => {
  const user = await User.findOne({ email }).select("+password");
  if (!user) {
    throw new Error(Messages.INVALID_CREDENTIALS);
  }

  const isMatch = await user.comparePassword(password);

  if (!isMatch) {
    throw new Error(Messages.INVALID_CREDENTIALS);
  }

  const { accessToken, refreshToken, refreshRowId } = await generateTokens(
    user
  );

  //Firebase auth for to get a token in the frontend for rtdb
  const firebaseToken = await adminAuth.createCustomToken(user.id);

  // build safe user object
  const userResponse = user.toObject();
  delete userResponse.password;

  return {
    user: userResponse,
    accessToken,
    refreshToken,
    refreshRowId,
    firebaseToken,
  };
};

// Refresh token.
export const refreshUserTokens = async (plainToken) => {
  if (!plainToken) throw new Error(Messages.REFRESH_TOKEN_REQUIRED);

  const hash = createHash("sha256").update(plainToken).digest("hex");
  const current = await RefreshToken.findOne({ tokenHash: hash });

  // invalid / reused / expired
  if (!current || current.revoked || current.expiresAt < new Date()) {
    throw new Error(Messages.INVALID_REFRESH_TOKEN);
  }

  // rotation
  current.revoked = true;
  await current.save();

  const freshUser = await User.findById(current.user).select("+tokenVersion");

  const { accessToken, refreshToken, refreshRowId } = await generateTokens(
    freshUser
  );

  return { accessToken, refreshToken, refreshRowId };
};

//Logout .
export const logoutUser = async (refreshRowId) => {
  // revoke only the caller's device
  await RefreshToken.findByIdAndUpdate(refreshRowId, { revoked: true });
};
