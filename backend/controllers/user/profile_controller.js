import { updateUserProfile } from "#services/user/profile_service.js";
import { sendSuccess, sendError } from "#utils/response.js";
import { HttpStatus } from "#constants/http_status.js";
import { Messages } from "#constants/messages.js";

export const updateProfile = async (req, res) => {
  try {
    const userId = req.user?.id;
    if (!userId)
      return sendError(res, Messages.USER_NOT_FOUND, HttpStatus.UNAUTHORIZED);

    const { firstName, lastName, phoneNumber } = req.body;
    const file = req.file;

    let appUrl = process.env.APP_URLL?.trim();
    //GET the appurl automatically from incoming request if not set in env
    if (!appUrl) {
      const protocol = req.protocol;
      const host = req.get("host"); // e.g. '192.168.1.100:3000'
      appUrl = `${protocol}://${host}`;
    } else {
      appUrl = appUrl.replace(/\/$/, "");
    }

    const allowed = (process.env.ALLOWED_HOSTS || "")
      .split(",")
      .map((s) => s.trim())
      .filter(Boolean);
    if (allowed.length > 0 && !allowed.includes(new URL(appUrl).host)) {
      if (process.env.APP_URL) {
        appUrl = process.env.APP_URL.replace(/\/$/, "");
      } else {
        console.warn(
          `[ProfileController] Host ${
            new URL(appUrl).host
          } not in ALLOWED_HOSTS`
        );
      }
    }
    const updated = await updateUserProfile(
      userId,
      { firstName, lastName, phoneNumber },
      file,
      appUrl
    );
    return sendSuccess(
      res,
      Messages.UPDATE_SUCCESS,
      { user: updated },
      HttpStatus.OK
    );
  } catch (err) {
    console.error("Profile update error:", err);
    return sendError(res, err.message, HttpStatus.INTERNAL_SERVER_ERROR);
  }
};
