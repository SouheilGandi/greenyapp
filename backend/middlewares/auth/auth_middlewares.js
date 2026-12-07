import jwt from "jsonwebtoken";
import { User } from "#models/auth/user.js";
import { sendError } from "#utils/response.js";
import { HttpStatus } from "#constants/http_status.js";
import { Messages } from "#constants/messages.js";

const { ACCESS_TOKEN_SECRET, JWT_ISSUER, JWT_AUDIENCE } = process.env;

const verifyOpts = {};
if (JWT_ISSUER) verifyOpts.issuer = JWT_ISSUER;
if (JWT_AUDIENCE)
  verifyOpts.audience = JWT_AUDIENCE.split(",").map((s) => s.trim());

export const verifyAccessToken = async (req, res, next) => {
  const raw = req.headers.authorization || "";

  if (!raw.startsWith("Bearer ")) {
    return sendError(
      res,
      Messages.ACCESS_TOKEN_REQUIRED,
      HttpStatus.UNAUTHORIZED
    );
  }

  const token = raw.slice(7);
  let decoded;

  try {
    decoded = jwt.verify(token, ACCESS_TOKEN_SECRET, verifyOpts);
  } catch (err) {
    const msg =
      err.name === "TokenExpiredError"
        ? Messages.ACCESS_TOKEN_EXPIRED
        : Messages.INVALID_ACCESS_TOKEN;

    return sendError(res, msg, HttpStatus.UNAUTHORIZED);
  }

  /* ── optional global-logout / replay protection  */
  const user = await User.findById(decoded.userId).select("tokenVersion");
  if (!user || user.tokenVersion !== decoded.tokenVersion) {
    return sendError(
      res,
      Messages.ACCESS_TOKEN_EXPIRED,
      HttpStatus.UNAUTHORIZED
    );
  }

  req.user = { id: user.id };
  next();
};
