import { fetchRawRoomData, connectionStatus } from "#helpers/room/room_data.js";
import { Room } from "#models/rooms/room.js";
import { Alert } from "#models/alerts/alert.js";
import mongoose from "mongoose";
import { scanOneRoom } from "#services/alerts/alert_service.js";
import { rt_database } from "#fb/admin";
import { getRoomPath } from "#utils/database/paths.js";

/*
TODO tfasakh alerts w counts w lastupdated w connection status ( connection status lezem tetgad fil front) , tabdila lezm front w back 
*/

//Create new room ( it's needed because we need the roomid in the rtdb )
export async function createRoom(userId, { name, mode }) {
  if (!userId || !mongoose.Types.ObjectId.isValid(userId)) {
    console.error(`[createRoom] Invalid userId: ${userId}`);
    throw new Error("Invalid user ID");
  }
  const validMode = ["manual", "autopilot"].includes(mode) ? mode : "manual";
  const newRoom = new Room({
    userId: userId,
    name,
    mode: validMode,
  });
  try {
    const savedRoom = await newRoom.save();
    console.log(
      `[createRoom] Created new room ${savedRoom._id} for user ${userId}`
    );

    return savedRoom;
  } catch (error) {
    console.error(
      `[createRoom] Error saving new room for user ${userId}:`,
      error
    );
    throw new Error("Failed to create room");
  }
}

//Fetches one room's data then add additional data (connected, alerts, etc.)
export async function fetchRoomData(roomId, userId) {
  if (!roomId || !userId) {
    console.warn(
      `[fetchRoomData] Missing roomId or userId: roomId=${roomId}, userId=${userId}`
    );
    return null;
  }
  const raw = await fetchRawRoomData(userId, roomId);
  if (!raw) {
    console.warn(`[fetchRoomData] No RTDB data found for room ${roomId}.`);
    return null;
  }
  const monitoring =
    typeof raw.monitoring === "object" && raw.monitoring !== null
      ? raw.monitoring
      : {};
  const lastUpdatedStr = raw.last_updated;
  const connected = connectionStatus(lastUpdatedStr);
  await scanOneRoom(userId, roomId);

  const activeAlerts = await Alert.find({
    userId: userId,
    roomId: roomId,
    status: "active",
  }).lean();

  let warningsCount = 0;
  let criticalCount = 0;

  activeAlerts.forEach((alert) => {
    if (alert.type === "critical") {
      criticalCount++;
    } else {
      warningsCount++;
    }
  });

  return {
    monitoring,
    last_updated: lastUpdatedStr,
    connected,
    warnings: warningsCount,
    criticalAlerts: criticalCount,
    alerts: activeAlerts,
  };
}

export async function fetchAllRooms(userId) {
  if (!userId || !mongoose.Types.ObjectId.isValid(userId)) {
    console.error(`[fetchAllRooms] Invalid userId: ${userId}`);
    throw new Error("Invalid user ID");
  }
  let mongoRooms;
  try {
    mongoRooms = await Room.find({ userId: userId }).lean();
  } catch (error) {
    console.error(
      `[fetchAllRooms] Error fetching rooms from MongoDB for user ${userId}:`,
      error
    );
    throw new Error("Failed to fetch rooms from database.");
  }

  const results = [];
  for (let r of mongoRooms) {
    const roomId = r._id.toString();
    const rtdbData = await fetchRoomData(roomId, userId);
    if (rtdbData) {
      results.push({
        roomId,
        name: r.name,
        mode: r.mode,
        ...rtdbData,
      });
    } else {
      results.push({
        roomId,
        name: r.name,
        mode: r.mode,
        monitoring: {},
        last_updated: null,
        connected: false,
        warnings: 0,
        criticalAlerts: 0,
        alerts: [],
      });
    }
  }
  return results;
}

export async function fetchRoomById(userId, roomId) {
  if (!mongoose.Types.ObjectId.isValid(roomId)) {
    console.warn(`[fetchRoomById] Invalid roomId format: ${roomId}`);
    return null;
  }
  if (!mongoose.Types.ObjectId.isValid(userId)) {
    console.warn(`[fetchRoomById] Invalid userId format: ${userId}`);
    return null;
  }

  let room;
  try {
    room = await Room.findOne({ _id: roomId, userId: userId }).lean();
  } catch (error) {
    console.error(
      `[fetchRoomById] Error fetching room ${roomId} from MongoDB for user ${userId}:`,
      error
    );
    throw new Error("Failed to fetch room details from database.");
  }

  if (!room) {
    console.warn(
      `[fetchRoomById] Room ${roomId} not found or not owned by user ${userId}.`
    );
    return null;
  }

  const processedRTDBData = await fetchRoomData(roomId, userId);

  if (processedRTDBData) {
    return {
      roomId,
      name: room.name,
      mode: room.mode,
      ...processedRTDBData,
    };
  } else {
    return {
      roomId,
      name: room.name,
      mode: room.mode,
      monitoring: {},
      last_updated: null,
      connected: false,
      warnings: 0,
      criticalAlerts: 0,
      alerts: [],
    };
  }
}

export async function updateRoomMode(userId, roomId, mode) {
  if (!["manual", "autopilot"].includes(mode))
    throw new Error("Invalid mode value");

  const updated = await Room.findOneAndUpdate(
    { _id: roomId, userId },
    { mode },
    { new: true, projection: "_id mode" }
  );
  if (!updated) return null;

  // push change to RTDB
  const path = `${getRoomPath(userId, roomId)}/mode`;
  rt_database.ref(path).set(mode).catch(console.error);

  return updated;
}
