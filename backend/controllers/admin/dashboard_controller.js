import {
  getActiveAlertsOverview,
  getDashboardSummary,
  getRoomOverview,
} from "#services/admin/dashboard_service.js";
import { sendSuccess, sendError } from "#utils/response.js";
import { Messages } from "#constants/messages.js";
import { HttpStatus } from "#constants/http_status.js";

export async function getAdminDashboardSummary(req, res) {
  try {
    const summary = await getDashboardSummary();
    return sendSuccess(
      res,
      Messages.DASHBOARD_SUCCESS,
      { summary },
      HttpStatus.OK
    );
  } catch (error) {
    console.error("Error in getAdminDashboardSummary:", error);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}

export async function getAdminDashboardRooms(req, res) {
  try {
    const rooms = await getRoomOverview();
    return sendSuccess(
      res,
      Messages.DASHBOARD_ROOMS_SUCCESS,
      { rooms },
      HttpStatus.OK
    );
  } catch (error) {
    console.error("Error in getAdminDashboardRooms:", error);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}

export async function getAdminDashboardActiveAlerts(req, res) {
  try {
    const limitRaw = req.query.limit;
    const limit = Math.max(1, Math.min(20, parseInt(limitRaw || "5", 10) || 5));

    const alerts = await getActiveAlertsOverview(limit);
    return sendSuccess(
      res,
      Messages.DASHBOARD_ACTIVE_ALERTS_SUCCESS,
      { alerts },
      HttpStatus.OK
    );
  } catch (err) {
    console.error(" Error in getAdminDashboardActiveAlerts:", err);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}
