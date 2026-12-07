import {
  createUser,
  createRoomForUser,
  setDefaultSensorsforRoom,
  setDefaultActionsForRoom,
  getAllUsers,
  adminUpdateUserInfo,
  adminUpdateRoomMeta,
  adminDeleteUserDeep,
  adminUpdateRoomSensors,
  adminUpdateRoomActions,
  adminGetRoomSensors,
  adminGetRoomActions,
  getOneUserRooms,
} from "#services/admin/admin_user_service.js";
import { sendSuccess, sendError } from "#utils/response.js";
import { Messages } from "#constants/messages.js";
import { HttpStatus } from "#constants/http_status.js";

export async function adminCreateUser(req, res) {
  try {
    const user = await createUser(req.body || {});
    console.log("[adminCreateUser]", user);
    return sendSuccess(
      res,
      Messages.USER_CREATED,
      { user },
      HttpStatus.CREATED
    );
  } catch (e) {
    if (e.message === Messages.EMAIL_PWD_REQUIRED) {
      return sendError(res, e.message, HttpStatus.BAD_REQUEST);
    }
    if (e.message === Messages.EMAIL_IN_USE) {
      return sendError(res, e.message, HttpStatus.CONFLICT);
    }
    console.error("[adminCreateUser]", e);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}

export async function adminGetAllUsers(req, res) {
  try {
    const users = await getAllUsers();
    console.log("[adminGetAllUsers]", users);
    return sendSuccess(res, Messages.USERS_FETCHED, { users }, HttpStatus.OK);
  } catch (e) {
    console.error("[adminGetAllUsers]", e);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}
export async function adminGetAllUserRooms(req, res) {
  try {
    const { userId } = req.params;

    const rooms = await getOneUserRooms(userId);
    console.log("[adminGetAllUserRooms]", rooms);
    return sendSuccess(res, Messages.ROOMS_FETCHED, { rooms }, HttpStatus.OK);
  } catch (e) {
    console.error("[adminGetAllUserRooms]", e);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}

export async function adminCreateRoomForUser(req, res) {
  try {
    const { userId } = req.params;
    const { name, mode } = req.body || {};
    const room = await createRoomForUser(userId, { name, mode });
    console.log("[adminCreateRoom]", room);
    return sendSuccess(
      res,
      Messages.ROOM_CREATED,
      {
        roomId: room._id?.toString?.() ?? room.roomId ?? String(room._id),
        name: room.name,
        mode: room.mode,
      },
      HttpStatus.CREATED
    );
  } catch (e) {
    if (e.message === Messages.INVALID_USER_ID) {
      return sendError(res, e.message, HttpStatus.BAD_REQUEST);
    }
    if (e.message === Messages.MISSING_ROOM_NAME) {
      return sendError(res, e.message, HttpStatus.BAD_REQUEST);
    }
    console.error("[adminCreateRoom]", e);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}

export async function adminSetRoomSensors(req, res) {
  try {
    const { userId, roomId } = req.params;
    const { enabledSensors } = req.body || {};
    const out = await setDefaultSensorsforRoom(userId, roomId, enabledSensors);
    console.log("[adminSetRoomSensors]", out);
    return sendSuccess(res, Messages.SENSORS_UPDATED, out, HttpStatus.OK);
  } catch (e) {
    if (
      e.message
        ?.toLowerCase?.()
        .includes(Messages.INVALID_USER_ID)
        .toLowerCase()
    ) {
      return sendError(res, e.message, HttpStatus.BAD_REQUEST);
    }
    console.error("[adminSetRoomSensors]", e);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}

export async function adminSetRoomActions(req, res) {
  try {
    const { userId, roomId } = req.params;
    const { enabledActions } = req.body || {};
    const out = await setDefaultActionsForRoom(userId, roomId, enabledActions);
    console.log("[adminSetRoomActions]", out);
    return sendSuccess(res, Messages.ACTIONS_UPDATED, out, HttpStatus.OK);
  } catch (e) {
    if (
      e.message
        ?.toLowerCase?.()
        .includes(Messages.INVALID_USER_ID.toLowerCase())
    ) {
      return sendError(res, e.message, HttpStatus.BAD_REQUEST);
    }
    console.error("[adminSetRoomActions]", e);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}

export async function adminUpdateUserInfoC(req, res) {
  const { userId } = req.params;
  const { email, password, firstName, lastName, phoneNumber, avatar } =
    req.body || {};
  try {
    const updated = await adminUpdateUserInfo(userId, {
      email,
      password,
      firstName,
      lastName,
      phoneNumber,
      avatar,
    });
    if (!updated)
      return sendError(res, Messages.USER_NOT_FOUND, HttpStatus.NOT_FOUND);
    console.log("[adminUpdateUserInfoC]", updated);
    return sendSuccess(res, Messages.USER_UPDATED, updated, HttpStatus.OK);
  } catch (error) {
    console.error("[adminUpdateUserInfoC]", error);
    if (error.message === "EMAIL_IN_USE")
      return sendError(res, Messages.EMAIL_IN_USE, HttpStatus.CONFLICT);
    return sendError(res, error, HttpStatus.INTERNAL_SERVER_ERROR);
  }
}

export async function adminUpdateRoom(req, res) {
  const { userId, roomId } = req.params;
  const { name, mode } = req.body || {};
  try {
    const room = await adminUpdateRoomMeta(userId, roomId, { name, mode });
    if (!room) {
      console.error("[adminUpdateRoom]", "Room not found");
      return sendError(res, Messages.ROOM_NOT_FOUND, HttpStatus.NOT_FOUND);
    } else {
      console.log("[adminUpdateRoom]", room);
      return sendSuccess(res, Messages.ROOM_UPDATED, room, HttpStatus.OK);
    }
  } catch (error) {
    console.error("[adminUpdateRoom]", error);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}

export async function adminDeleteUser(req, res) {
  const { userId } = req.params;
  try {
    const result = await adminDeleteUserDeep(userId);
    console.log("[adminDeleteUser]", result);
    return sendSuccess(res, Messages.USER_DELETED, result, HttpStatus.OK);
  } catch (e) {
    console.error("[adminDeleteUser]", e);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}

export async function adminUpdateRoomSensorsC(req, res) {
  const { userId, roomId } = req.params;
  const { enabledSensors } = req.body || {};
  try {
    const result = await adminUpdateRoomSensors(userId, roomId, enabledSensors);
    console.log("[adminUpdateRoomSensorsC]", result);
    return sendSuccess(
      res,
      Messages.ROOM_SENSORS_UPDATED,
      result,
      HttpStatus.OK
    );
  } catch (e) {
    console.error("[adminUpdateRoomSensorsC]", e);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}

export async function adminUpdateRoomActionC(req, res) {
  const { userId, roomId } = req.params;
  const { enabledActions } = req.body || {};
  try {
    const list = await adminUpdateRoomActions(
      userId,
      roomId,
      enabledActions || []
    );
    console.log("[adminUpdateRoomActionC]", list);
    return sendSuccess(
      res,
      Messages.ACTIONS_UPDATED,
      { enabledActions: list },
      HttpStatus.OK
    );
  } catch (error) {
    console.error("[adminUpdateRoomActionC]", error);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}

export async function adminGetRoomSensorsC(req, res) {
  const { userId, roomId } = req.params;
  try {
    const sensors = await adminGetRoomSensors(userId, roomId);
    console.log("[adminGetRoomSensorsC]", sensors);
    return sendSuccess(res, Messages.SENSORS_FETCHED, sensors, HttpStatus.OK);
  } catch (e) {
    console.error("[adminGetRoomSensorsC]", e);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}

export async function adminGetRoomActionsC(req, res) {
  const { userId, roomId } = req.params;
  try {
    const actions = await adminGetRoomActions(userId, roomId);
    console.log("[adminGetRoomActionsC]", actions);
    return sendSuccess(res, Messages.ACTIONS_FETCHED, actions, HttpStatus.OK);
  } catch (e) {
    console.error("[adminGetRoomActionsC]", e);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}
