import { HttpStatus } from "#constants/http_status.js";
import { Messages } from "#constants/messages.js";
import { sendError } from "#utils/response.js";

export function authorizeRole(...allowed) {
  return (req, res, next) => {
    if (!req.user) {
      return sendError(res, Messages.UNAUTHORIZED, HttpStatus.UNAUTHORIZED);
    }
    if (!allowed.includes(req.user.role)) {
      return sendError(res, Messages.FORBIDDEN, HttpStatus.FORBIDDEN);
    }
    next();
  };
}
