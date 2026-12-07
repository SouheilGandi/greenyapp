import { sendError, sendSuccess } from "#utils/response.js";
import { Messages } from "#constants/messages.js";
import { HttpStatus } from "#constants/http_status.js";
import { fetchMonitoringData } from "#services/monitoring/monitoring_service.js";
import { Room } from "#models/rooms/room.js";
import mongoose from "mongoose";

//Just get the RTDB sensors data
export const getMonitoringDataByRoomId = async (req, res) => {
  const userId = req.user.id;
  const { roomId } = req.params;

  if (!mongoose.Types.ObjectId.isValid(roomId)) {
    return sendError(res, Messages.INVALID_ROOM_ID, HttpStatus.BAD_REQUEST);
  }

  const objectRoomId = roomId;
  const objectUserId = userId;

  try {
    const roomDoc = await Room.findOne({
      _id: objectRoomId,
      userId: objectUserId,
    }).lean();

    if (!roomDoc) {
      return sendError(
        res,
        Messages.ROOM_NOT_FOUND_OR_FORBIDDEN,
        HttpStatus.NOT_FOUND
      );
    }

    const data = await fetchMonitoringData(userId, roomId);
    if (!data) {
      return sendError(
        res,
        Messages.MONITORING_DATA_NOT_FOUND,
        HttpStatus.NOT_FOUND
      );
    }

    console.log("📊 Monitoring data fetched successfully:", data);
    return sendSuccess(res, Messages.MONITORING_DATA_SENT, data, HttpStatus.OK);
  } catch (error) {
    console.error("❌ Error fetching monitoring data:", error);
    return sendError(
      res,
      Messages.INTERNAL_ERROR,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
};
