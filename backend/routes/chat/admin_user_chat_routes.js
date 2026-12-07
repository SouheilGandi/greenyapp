import express from "express";
import { verifyAccessToken } from "#middlewares/auth/auth_middlewares.js";
import { authorizeRole } from "#middlewares/auth/authorize_role.js";
import {
  getAdminChatOverview,
  getAdminChatWithUser,
  markAdminChatAsRead,
  sendAdminMessageToUser,
} from "#controllers/chat/chat_controller.js";

export const adminChatRouter = (io) => {
  const router = express.Router();
  //middlewares
  router.use(verifyAccessToken);
  router.use(authorizeRole("admin"));

  router.get("/overview", getAdminChatOverview);

  router.get("/:userId", getAdminChatWithUser);
  router.post("/:userId/messages", sendAdminMessageToUser(io));

  router.post("/:userId/read", markAdminChatAsRead);

  return router;
};
