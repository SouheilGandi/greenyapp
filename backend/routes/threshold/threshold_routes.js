import express from "express";
import { verifyAccessToken } from "#middlewares/auth/auth_middlewares.js";
import {
  createUpdateThreshold,
  getRoomThresholds,
  deleteOneThresholdRoom,
  clearThresholds,
} from "#controllers/threshold/threshold_controllers.js";

const router = express.Router();

router.post("/rooms/:roomId", verifyAccessToken, createUpdateThreshold);
router.get("/rooms/:roomId", verifyAccessToken, getRoomThresholds);
router.delete(
  "/rooms/:roomId/:thresholdId",
  verifyAccessToken,
  deleteOneThresholdRoom
);
router.delete("/rooms/:roomId", verifyAccessToken, clearThresholds);

export default router;
