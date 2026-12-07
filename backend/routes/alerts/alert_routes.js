import express from "express";
import { verifyAccessToken } from "#middlewares/auth/auth_middlewares.js";
import {
  getRoomActiveAlerts,
  getResolvedAlertsHistory,
} from "#controllers/alerts/alert_controller.js";

const router = express.Router();

router.get("/:roomId", verifyAccessToken, getRoomActiveAlerts);
router.get("/:roomId/history", verifyAccessToken, getResolvedAlertsHistory);

export default router;
