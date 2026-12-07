import { Messages } from "#constants/messages.js";
import {
  loginUser,
  logoutUser,
  refreshUserTokens,
} from "#services/auth/auth_service.js";
import { sendSuccess, sendError } from "#utils/response.js";
import { HttpStatus } from "#constants/http_status.js";
import { ErrorCodes } from "#constants/error_codes.js";

export const login = async (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return sendError(res, Messages.MISSING_FIELDS, HttpStatus.BAD_REQUEST);
  }

  try {
    const { user, accessToken, refreshToken, refreshRowId, firebaseToken } =
      await loginUser(email, password);
    return sendSuccess(
      res,
      Messages.LOGIN_SUCCESS,
      { user, accessToken, refreshToken, refreshRowId, firebaseToken },
      HttpStatus.OK
    );
  } catch (error) {
    console.error("❌ Login error:", error.message);
    const msg =
      error.message === ErrorCodes.INVALID_CREDENTIALS
        ? Messages.INVALID_CREDENTIALS
        : Messages.LOGIN_FAILED;

    return sendError(res, msg, HttpStatus.UNAUTHORIZED);
  }
};

export const refreshToken = async (req, res) => {
  const { refreshToken: providedRefreshToken } = req.body;

  if (!providedRefreshToken) {
    return sendError(
      res,
      Messages.REFRESH_TOKEN_REQUIRED,
      HttpStatus.BAD_REQUEST
    );
  }

  try {
    const { accessToken, refreshToken, refreshRowId } = await refreshUserTokens(
      providedRefreshToken
    );
    return sendSuccess(
      res,
      Messages.REFRESH_SUCCESS,
      { accessToken, refreshToken, refreshRowId },
      HttpStatus.OK
    );
  } catch (error) {
    console.error("❌ Refresh token error:", error.message);
    const code =
      error.message === ErrorCodes.INVALID_REFRESH_TOKEN
        ? HttpStatus.FORBIDDEN
        : HttpStatus.INTERNAL_SERVER_ERROR;

    return sendError(res, error.message, code);
  }
};

export const logout = async (req, res) => {
  const { refreshRowId } = req.body;
  if (!refreshRowId) {
    return sendError(res, Messages.USER_NOT_FOUND, HttpStatus.UNAUTHORIZED);
  }
  try {
    await logoutUser(refreshRowId);
    return sendSuccess(res, Messages.LOGOUT_SUCCESS, null, HttpStatus.OK);
  } catch (error) {
    console.error("❌ Logout error:", error.message);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
};
