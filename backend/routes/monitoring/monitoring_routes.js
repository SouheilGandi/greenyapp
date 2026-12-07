import express from "express";
import { getMonitoringDataByRoomId } from "#controllers/monitoring/monitoring_controller.js";
import { verifyAccessToken } from "#middlewares/auth/auth_middlewares.js";

const router = express.Router();

router.get("/:roomId/sensors/", verifyAccessToken, getMonitoringDataByRoomId);

export default router;
