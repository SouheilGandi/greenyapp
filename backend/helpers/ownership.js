import mongoose from "mongoose";
import { Messages } from "#constants/messages.js";
import { HttpStatus } from "#constants/http_status.js";

export async function assertRoomOwned({ roomId, userId }) {
  if (!mongoose.Types.ObjectId.isValid(roomId))
    throw { message: Messages.INVALID_ROOM_ID, status: HttpStatus.BAD_REQUEST };

  const owned = await mongoose.model("Room").exists({ _id: roomId, userId });
  if (!owned)
    throw {
      message: Messages.ROOM_NOT_FOUND_OR_FORBIDDEN,
      status: HttpStatus.NOT_FOUND,
    };
}
