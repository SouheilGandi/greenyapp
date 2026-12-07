import express from "express";
import {
  getRoomById,
  getAllRooms,
  createNewRoom,
  changeRoomMode,
} from "#controllers/room/room_controller.js";
import { verifyAccessToken } from "#middlewares/auth/auth_middlewares.js";

const router = express.Router();
router.get("/:roomId/", verifyAccessToken, getRoomById);
router.get("/", verifyAccessToken, getAllRooms);
router.post("/", verifyAccessToken, createNewRoom);
router.patch("/:roomId/mode", verifyAccessToken, changeRoomMode);

export default router;
