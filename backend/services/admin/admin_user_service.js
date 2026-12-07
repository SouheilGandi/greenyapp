import { Messages } from "#constants/messages.js";
import {
  ALLOWED_SENSORS,
  ALLOWED_ACTIONS,
} from "#constants/sensors_actions.js";
import { rt_database } from "#fb/admin";
import { User } from "#models/auth/user.js";
import { Room } from "#models/rooms/room.js";
import { RefreshToken } from "#models/auth/refresh_token.js";
import { PasswordResetToken } from "#models/auth/password_reset_token.js";
import { createRoom } from "#services/room/room_service.js";
import {
  getRoomEnabledSensorsPath,
  getRoomAlertsPath,
  getRoomEnabledActionsPath,
  getRoomMonitoringPath,
  getRoomActionsPath,
  getRoomActionKeyPath,
  userBasePath,
} from "#utils/database/paths.js";
import { Threshold } from "#models/thresholds/threshold.js";
import { resolveSensorAlerts } from "#helpers/alerts/alert_helper.js";
import mongoose from "mongoose";
import { Alert } from "#models/alerts/alert.js";
import bcrypt from "bcrypt";
import { sendWelcomeEmail } from "#services/email/email_service.js";

//Check for the correct id
const isId = (v) => mongoose.Types.ObjectId.isValid(v);
//convert sensors to arrays
const toArray = (v) => (Array.isArray(v) ? v.map(String) : []);

export async function createUser({
  email,
  password,
  firstName,
  lastName,
  phoneNumber,
  avatar,
}) {
  if (!email || !password) {
    throw new Error(Messages.EMAIL_PWD_REQUIRED);
  }

  try {
    const user = await User.create({
      email,
      password,
      firstName,
      lastName,
      phoneNumber,
      avatar,
      role: "user",
    });

    // Send welcome email asynchronously (fire and forget)
    // Don't block user creation if email fails
    sendWelcomeEmail(user.email, user.firstName).catch((err) => {
      console.error("[Welcome Email Failed]", user.email, err.message);
    });

    return user;
  } catch (error) {
    if (error?.code === 11000) {
      throw new Error(Messages.EMAIL_IN_USE);
    }
    // Re-throw any other error
    throw error;
  }
}

export async function createRoomForUser(userId, { name, mode }) {
  if (!isId(userId)) {
    throw new Error(Messages.INVALID_USER_ID);
  }
  if (!name) {
    throw new Error(Messages.MISSING_ROOM_NAME);
  }
  const room = await createRoom(userId, { name, mode });
  return room;
}

export async function setDefaultSensorsforRoom(userId, roomId, enabledSensors) {
  if (!isId(userId) || !isId(roomId)) {
    throw new Error("Invalid user ID or room ID");
  }
  let next = toArray(enabledSensors).filter((k) => ALLOWED_SENSORS.includes(k));

  //read prev as array
  const ref = rt_database.ref(getRoomEnabledSensorsPath(userId, roomId));
  const prevSnap = await ref.get();
  const prev = toArray(prevSnap.exists() ? prevSnap.val() : []);

  //compute removed
  const nextSet = new Set(next);
  const removed = prev.filter((k) => !nextSet.has(k));

  //write arrays
  await ref.set(next);

  //clean the monitoring to match the enabled sensors
  const monRef = rt_database.ref(getRoomMonitoringPath(userId, roomId));
  const monSnap = await monRef.get();
  const mon =
    monSnap.exists() && typeof monSnap.val() === "object"
      ? { ...monSnap.val() }
      : {};

  //set sensors to default 0 for newly enabled sensors
  for (const s of next) {
    if (!(s in mon)) mon[s] = 0;
  }
  //apply seeding as a batch update
  if (Object.keys(mon).length > 0) {
    await monRef.update(mon);
  }

  //remove monitroring sensors for removed sensors
  for (const s of removed) {
    try {
      await monRef.child(s).remove();
    } catch (error) {
      console.warn("[remove monitoring sensor]", s, error);
    }
  }

  //cleanup removed sensors data if any
  if (removed.length > 0) {
    await Threshold.deleteMany({
      userId,
      roomId,
      sensorName: { $in: removed },
    });

    for (const sensorName of removed) {
      try {
        await resolveSensorAlerts({
          userId,
          roomId,
          sensorName,
          session: null,
        });
      } catch (error) {
        console.warn("[resolveSensorAlerts]", error);
      }
      try {
        await rt_database
          .ref(getRoomAlertsPath(userId, roomId, sensorName))
          .remove();
      } catch (error) {
        console.warn("[RTDB remove alerts]", error);
      }
    }
  }
  return { enabledSensors: next, removed };
}

export async function setDefaultActionsForRoom(userId, roomId, enabledActions) {
  if (!isId(userId) || !isId(roomId)) {
    throw new Error("Invalid user ID or room ID");
  }

  const next = toArray(enabledActions).filter((k) =>
    ALLOWED_ACTIONS.includes(k)
  );
  await rt_database.ref(getRoomEnabledActionsPath(userId, roomId)).set(next);

  //seed action state node for newly enabled actions
  const now = Date.now();
  for (const name of next) {
    const aRef = rt_database.ref(getRoomActionKeyPath(userId, roomId, name));
    const snap = await aRef.get();
    if (!snap.exists()) {
      await aRef.set({ state: "off", ts: now });
    }
  }

  //Remove action nodes for no longer enabled actions
  const actionsRoot = rt_database.ref(getRoomActionsPath(userId, roomId));
  const existingSnap = await actionsRoot.get();
  if (existingSnap.exists() && typeof existingSnap.val() === "object") {
    const existing = Object.keys(existingSnap.val());
    for (const name of existing) {
      if (!next.includes(name)) {
        try {
          await actionsRoot.child(name).remove();
        } catch (error) {
          console.warn("[remove action]", name, error);
        }
      }
    }
  }
  return { enabledActions: next };
}

export async function getAllUsers() {
  const rows = await User.find({ role: "user" })
    .select("_id email firstName lastName phoneNumber avatar")
    .lean();

  return rows.map((u) => ({
    id: u._id.toString(),
    email: u.email,
    firstName: u.firstName ?? null,
    lastName: u.lastName ?? null,
    phoneNumber: u.phoneNumber ?? null,
    avatar: u.avatar ?? null,
  }));
}
export async function getOneUserRooms(userId) {
  if (!isId(userId)) {
    throw new Error("Invalid user ID");
  }
  const rows = await Room.find({ userId: userId })
    .select("_id name mode")
    .lean();

  return rows.map((u) => ({
    id: u._id,
    name: u.name ?? null,
    mode: u.mode ?? null,
  }));
}

export async function adminUpdateUserInfo(userId, payload) {
  const user = await User.findById(userId);
  if (!user) return null;

  if (payload.email && payload.email !== user.email) {
    const exists = await User.exists({
      email: payload.email,
      _id: { $ne: userId },
    });
    if (exists) throw new Error("EMAIL_IN_USE");
    user.email = payload.email;
  }
  if (payload.firstName !== undefined) user.firstName = payload.firstName;
  if (payload.lastName !== undefined) user.lastName = payload.lastName;
  if (payload.phoneNumber !== undefined) user.phoneNumber = payload.phoneNumber;
  if (payload.avatar !== undefined) user.avatar = payload.avatar;

  if (payload.password) {
    const salt = await bcrypt.genSalt(10);
    user.password = await bcrypt.hash(payload.password, salt);
    //bump token version to force logout of existing sessions
    user.tokenVersion = (user.tokenVersion || 0) + 1;
  }

  await user.save();
  return user;
}

export async function adminUpdateRoomMeta(userId, roomId, { name, mode }) {
  const room = await Room.findById({ _id: roomId, userId });
  if (!room) return null;

  if (name !== undefined && name !== "") room.name = name;
  if (mode !== undefined) room.mode = mode;
  await room.save();
  return room;
}

export async function adminUpdateRoomSensors(
  userId,
  roomId,
  incomingEnabledSensors = []
) {
  // filter to safety
  const safe = (incomingEnabledSensors || []).filter((s) =>
    ALLOWED_SENSORS.includes(s)
  );
  const sensorsRef = rt_database.ref(getRoomEnabledSensorsPath(userId, roomId));
  await sensorsRef.set(safe);
  return safe;
}

export async function adminUpdateRoomActions(
  userId,
  roomId,
  incomingEnabledActions = []
) {
  const safe = (incomingEnabledActions || []).filter((a) =>
    ALLOWED_ACTIONS.includes(a)
  );
  const actionsRef = rt_database.ref(getRoomEnabledActionsPath(userId, roomId));
  await actionsRef.set(safe);
  return safe;
}

//Deep delete
export async function adminDeleteUserDeep(userId) {
  const session = await mongoose.startSession();
  session.startTransaction();
  try {
    const rooms = await Room.find({ userId }, "_id").session(session);
    const roomIds = rooms.map((r) => r._id.toString());
    //mongo
    await Threshold.deleteMany({ userId }).session(session);
    await Alert.deleteMany({ userId }).session(session);
    await Room.deleteMany({ userId }).session(session);
    await RefreshToken.deleteMany({ userId }).session(session);
    await PasswordResetToken.deleteMany({ userId }).session(session);
    await User.deleteOne({ _id: userId }).session(session);

    await session.commitTransaction();
    session.endSession();

    //rtdb
    await rt_database.ref(userBasePath(userId)).remove();

    return { deletedRooms: roomIds.length };
  } catch (error) {
    try {
      await session.abortTransaction();
    } catch {}
    session.endSession();
    throw error;
  }
}

export async function adminGetRoomSensors(userId, roomId) {
  if (!isId(userId) || !isId(roomId)) throw new Error("INVALID_ID");
  const snap = await rt_database
    .ref(getRoomEnabledSensorsPath(userId, roomId))
    .get();
  const enabled = Array.isArray(snap.val()) ? snap.val().filter(Boolean) : [];
  return { enabledSensors: enabled, availableSensors: ALLOWED_SENSORS };
}

export async function adminGetRoomActions(userId, roomId) {
  if (!isId(userId) || !isId(roomId)) throw new Error("INVALID_ID");
  const snap = await rt_database
    .ref(getRoomEnabledActionsPath(userId, roomId))
    .get();
  const enabled = Array.isArray(snap.val()) ? snap.val().filter(Boolean) : [];
  return { enabledActions: enabled, availableActions: ALLOWED_ACTIONS };
}
