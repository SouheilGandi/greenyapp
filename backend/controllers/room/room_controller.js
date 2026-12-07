import { sendError, sendSuccess } from "#utils/response.js";
import { Messages } from "#constants/messages.js";
import { HttpStatus } from "#constants/http_status.js";
import mongoose from "mongoose";
import {
  createRoom,
  fetchAllRooms,
  fetchRoomById,
  updateRoomMode,
} from "#services/room/room_service.js";

export const getRoomById = async (req, res) => {
  const userId = req.user.id;
  const { roomId } = req.params;

  if (!mongoose.Types.ObjectId.isValid(roomId)) {
    return sendError(res, Messages.INVALID_ROOM_ID, HttpStatus.BAD_REQUEST);
  }

  try {
    const data = await fetchRoomById(userId, roomId);
    if (!data) {
      return sendError(res, Messages.ROOM_DATA_NOT_FOUND, HttpStatus.NOT_FOUND);
    }

    console.log("🏠 Room data fetched successfully:", data);
    return sendSuccess(res, Messages.ROOM_DATA_SENT, data, HttpStatus.OK);
  } catch (error) {
    console.error("❌ Error fetching room data:", error);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
};

export const getAllRooms = async (req, res) => {
  const userId = req.user.id;
  try {
    const rooms = await fetchAllRooms(userId);
    console.log("🏠 Rooms data fetched successfully:", rooms);
    return sendSuccess(res, Messages.ROOMS_DATA_SENT, rooms, HttpStatus.OK);
  } catch (err) {
    console.error("❌ Error fetching room data:", err);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
};

export const createNewRoom = async (req, res) => {
  const userId = req.user.id;
  const { name, mode } = req.body;

  if (!name) {
    return sendError(res, Messages.MISSING_ROOM_NAME, HttpStatus.BAD_REQUEST);
  }

  try {
    const room = await createRoom(userId, { name, mode });
    console.log("🏠 Room created successfully:", room);
    return sendSuccess(
      res,
      Messages.ROOM_CREATED,
      {
        roomId: room._id.toString(),
        name: room.name,
        mode: room.mode,
      },
      HttpStatus.CREATED
    );
  } catch (error) {
    console.error("❌ Error creating room:", error);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
};

export const changeRoomMode = async (req, res) => {
  const userId = req.user.id;
  const { roomId } = req.params;
  const { mode } = req.body;

  if (!mongoose.Types.ObjectId.isValid(roomId))
    return sendError(res, Messages.INVALID_ROOM_ID, HttpStatus.BAD_REQUEST);

  try {
    const doc = await updateRoomMode(userId, roomId, mode);
    if (!doc)
      return sendError(res, Messages.ROOM_DATA_NOT_FOUND, HttpStatus.NOT_FOUND);
    console.log("🏠 Room mode updated successfully:", doc);
    return sendSuccess(
      res,
      Messages.ROOM_MODE_UPDATED,
      { mode: doc.mode },
      HttpStatus.OK
    );
  } catch (err) {
    console.error("❌ Error updating room mode:", err);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
};
