import {
  registerDeviceToken,
  unregisterDeviceToken,
} from "#services/notifications/device_token_service.js";

export async function registerTokenController(req, res, next) {
  try {
    const userId = req.user.id;
    const { token, platform, appVersion } = req.body;

    await registerDeviceToken(userId, { token, platform, appVersion });
    res.json({ success: true });
  } catch (err) {
    next(err);
  }
}

export async function unregisterTokenController(req, res, next) {
  try {
    const userId = req.user.id;
    const { token } = req.params;

    await unregisterDeviceToken(userId, token);
    res.json({ success: true });
  } catch (err) {
    next(err);
  }
}
