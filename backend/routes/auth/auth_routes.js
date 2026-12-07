import express from "express";
import {
  login,
  logout,
  refreshToken,
  //sendPasswordResetEmail,
  //verifyResetCode,
} from "#controllers/auth/auth_controller.js";
import { verifyAccessToken } from "#middlewares/auth/auth_middlewares.js";

const router = express.Router();

router.post("/login", login);
router.post("/refresh-token", refreshToken);
//router.post("/reset-password", sendPasswordResetEmail);
//router.post("/verify-reset-code", verifyResetCode);
router.post("/logout", verifyAccessToken, logout);

export default router;
