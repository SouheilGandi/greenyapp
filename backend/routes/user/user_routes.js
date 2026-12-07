import express from "express";
import { verifyAccessToken } from "#middlewares/auth/auth_middlewares.js";
import { updateProfile } from "#controllers/user/profile_controller.js";
import { avatarUpload } from "#utils/uploads/avatars.js";

const router = express.Router();

router.patch(
  "/me",
  verifyAccessToken,
  avatarUpload.single("image"),
  updateProfile
);

export default router;
