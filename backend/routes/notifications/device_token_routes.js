import express from "express";
import { verifyAccessToken } from "#middlewares/auth/auth_middlewares.js";
import {
  registerTokenController,
  unregisterTokenController,
} from "#controllers/notifications/device_token_controller.js";

const router = express.Router();

router.post("/register", verifyAccessToken, registerTokenController);
router.delete("/:token", verifyAccessToken, unregisterTokenController);

export default router;
