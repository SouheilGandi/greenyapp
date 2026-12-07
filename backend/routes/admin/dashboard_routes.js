import express from "express";
import { verifyAccessToken } from "#middlewares/auth/auth_middlewares.js";
import { authorizeRole } from "#middlewares/auth/authorize_role.js";
import {
  getAdminDashboardActiveAlerts,
  getAdminDashboardRooms,
  getAdminDashboardSummary,
} from "#controllers/admin/dashboard_controller.js";

const router = express.Router();

router.use(verifyAccessToken);
router.use(authorizeRole("admin"));

router.get("/dashboard/summary", getAdminDashboardSummary);
router.get("/dashboard/rooms", getAdminDashboardRooms);
router.get("/dashboard/active-alerts", getAdminDashboardActiveAlerts);

export default router;
