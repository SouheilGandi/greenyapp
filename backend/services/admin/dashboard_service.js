import { User } from "#models/auth/user.js";
import { Room } from "#models/rooms/room.js";
import { Alert } from "#models/alerts/alert.js";
import { getAdminConversationOverview } from "#services/chat/chat_service.js";

//Admin dashboard KPIS ( connection status is not included yet )
export async function getDashboardSummary() {
  const now = new Date();

  const last24h = new Date(now.getTime() - 24 * 60 * 60 * 1000);

  const [
    totalUsers,
    totalRooms,
    activeCriticalAlerts,
    activeWarningAlerts,
    alertsLast24h,
    conversationsOverview,
    ,
  ] = await Promise.all([
    User.countDocuments({ role: "user" }),
    Room.countDocuments({}),
    Alert.countDocuments({ status: "active", type: "critical" }),
    Alert.countDocuments({ status: "active", type: "warning" }),
    Alert.countDocuments({ createdAt: { $gte: last24h } }),
    getAdminConversationOverview(),
  ]);
  const openChats = conversationsOverview.filter(
    (conv) => (conv.unreadForAdmin || 0) > 0
  ).length;
  return {
    totalUsers,
    totalRooms,
    activeCriticalAlerts,
    activeWarningAlerts,
    alertsLast24h,
    openChats,
  };
}

//room overview ( rooms , owner , active alerts counts )
export async function getRoomOverview() {
  const rooms = await Room.find({})
    .populate("userId", "email firstName lastName")
    .lean();

  if (!rooms.length) return [];

  const roomIds = rooms.map((r) => r._id);

  //aggregate active alerts per room
  const alertsAgg = await Alert.aggregate([
    {
      $match: {
        roomId: { $in: roomIds },
        status: "active",
      },
    },
    {
      $group: {
        _id: "$roomId",
        critical: {
          $sum: {
            $cond: [{ $eq: ["$type", "critical"] }, 1, 0],
          },
        },
        warning: {
          $sum: {
            $cond: [{ $eq: ["$type", "warning"] }, 1, 0],
          },
        },
      },
    },
  ]);

  const alertsByRoomId = new Map();
  for (const row of alertsAgg) {
    alertsByRoomId.set(String(row._id), {
      activeCriticalAlerts: row.critical || 0,
      activeWarningAlerts: row.warning || 0,
    });
  }

  return rooms.map((room) => {
    const key = String(room._id);
    const alertCounts = alertsByRoomId.get(key) || {
      activeCriticalAlerts: 0,
      activeWarningAlerts: 0,
    };

    const owner = room.userId || {};
    const ownerName =
      [owner.firstName, owner.lastName].filter(Boolean).join(" ") ||
      owner.email ||
      "Unknown User";

    return {
      roomId: key,
      roomName: room.name,
      mode: room.mode,
      userId: owner._id ? String(owner._id) : null,
      userName: ownerName,
      userEmail: owner.email || "",
      ...alertCounts,
    };
  });
}

//list of the most recent active alerts
export async function getActiveAlertsOverview(limit = 5) {
  const alerts = await Alert.find({ status: "active" })
    .sort({ createdAt: -1 })
    .limit(limit)
    .populate("roomId", "name")
    .populate("userId", "email firstName lastName")
    .lean();

  return alerts.map((alert) => {
    const room = alert.roomId || {};
    const user = alert.userId || {};
    const userName =
      [user.firstName, user.lastName].filter(Boolean).join(" ") ||
      user.email ||
      "Unknown User";

    return {
      alertId: String(alert._id),
      severity: alert.type,
      parameter: alert.sensorName || "",
      message: alert.message || "",
      roomName: room.name || "",
      userName,
      userEmail: user.email || "",
      since: (
        alert.firstDetectedAt ||
        alert.createdAt ||
        new Date()
      ).toISOString(),
    };
  });
}
