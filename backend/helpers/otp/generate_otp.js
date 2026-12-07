import { Messages } from "#constants/messages.js";
import { sendError, sendSuccess } from "#utils/response.js";

export const generateOTP = async () => {
  try {
    const otp = `${Math.floor(1000 + Math.random() * 9000)}`;
    return sendSuccess(res, Messages.OTP_GENERATED, { otp }, HttpStatus.OK);
  } catch (error) {
    console.error("Error generating OTP:", error);
    sendError(
      res,
      Messages.OTP_GENERATION_FAILED,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
};
