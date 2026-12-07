import DeviceToken from "#models/notifications/device_token.js";

export async function registerDeviceToken(
  userId,
  { token, platform, appVersion }
) {
  if (!token || !platform) {
    throw new Error("Token and platform are required");
  }
  return await DeviceToken.updateOne(
    { token },
    {
      $set: { userId, platform, appVersion, lastSeenAt: new Date() },
      $setOnInsert: { createdAt: new Date() },
    },
    { upsert: true }
  );
}

export async function unregisterDeviceToken(userId, token) {
  return await DeviceToken.deleteOne({ userId, token });
}

export async function getUserTokens(userId) {
  return await DeviceToken.find({ userId }).lean();
}
