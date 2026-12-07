// backend/realtime/chat_gateway.js
import jwt from "jsonwebtoken";
import { User } from "#models/auth/user.js";

const { ACCESS_TOKEN_SECRET, JWT_ISSUER, JWT_AUDIENCE } = process.env;

const verifyOpts = {};
if (JWT_ISSUER) verifyOpts.issuer = JWT_ISSUER;
if (JWT_AUDIENCE)
  verifyOpts.audience = JWT_AUDIENCE.split(",").map((s) => s.trim());

export const setupChatSocket = (io) => {
  io.on("connection", async (socket) => {
    try {
      // 1) try auth.token
      let token = socket.handshake.auth?.token;

      // 2) fallback: query ?token=...
      if (!token && socket.handshake.query?.token) {
        token = socket.handshake.query.token;
      }

      // 3) fallback: Authorization: Bearer xxx
      if (!token) {
        const hdr =
          socket.handshake.headers?.authorization ||
          socket.handshake.headers?.Authorization;

        if (hdr && typeof hdr === "string" && hdr.startsWith("Bearer ")) {
          token = hdr.slice(7).trim();
        }
      }

      if (!token) {
        console.warn("chat socket: missing token");
        socket.disconnect(true);
        return;
      }

      const decoded = jwt.verify(token, ACCESS_TOKEN_SECRET, verifyOpts);

      const user = await User.findById(decoded.userId).select("tokenVersion");
      if (!user || user.tokenVersion !== decoded.tokenVersion) {
        console.warn("chat socket: tokenVersion mismatch");
        socket.disconnect(true);
        return;
      }

      const userId = decoded.userId;
      const role = decoded.role;

      socket.data.userId = userId;
      socket.data.role = role;

      if (role === "user") {
        socket.join(`user:${userId}`);
        console.log(`chat socket: user ${userId} joined room user:${userId}`);
      } else if (role === "admin") {
        socket.join("admins");
        console.log(`chat socket: admin ${userId} joined room admins`);
      } else {
        console.warn("chat socket: unknown role");
        socket.disconnect(true);
      }

      socket.on("disconnect", (reason) => {
        console.log(`chat socket disconnected (${role} ${userId}):`, reason);
      });
    } catch (err) {
      console.warn("chat socket auth failed:", err.message);
      socket.disconnect(true);
    }
  });
};
