import express from "express";
import { verifyAccessToken } from "#middlewares/auth/auth_middlewares.js";
import { authorizeRole } from "#middlewares/auth/authorize_role.js";
import {
  getUserChat,
  sendUserMessage,
  markAdminChatAsRead,
} from "#controllers/chat/chat_controller.js";

export const userChatRouter = (io) => {
  const router = express.Router();
  //middlewares
  router.use(verifyAccessToken);
  router.use(authorizeRole("user"));
  //get chat
  router.get("/", getUserChat);
  //post message
  router.post("/messages", sendUserMessage(io));
  //mark as read
  router.post("/read", markAdminChatAsRead);
  return router;
};
