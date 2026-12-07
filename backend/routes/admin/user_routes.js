import express from "express";
import { verifyAccessToken } from "#middlewares/auth/auth_middlewares.js";
import { authorizeRole } from "#middlewares/auth/authorize_role.js";
import {
  adminCreateUser,
  adminCreateRoomForUser,
  adminSetRoomSensors,
  adminSetRoomActions,
  adminGetAllUsers,
  adminUpdateRoom,
  adminUpdateRoomSensorsC,
  adminUpdateRoomActionC,
  adminDeleteUser,
  adminUpdateUserInfoC,
  adminGetRoomSensorsC,
  adminGetRoomActionsC,
  adminGetAllUserRooms,
} from "#controllers/admin/admin_user_controller.js";

const router = express.Router();

router.post(
  "/users",
  verifyAccessToken,
  authorizeRole("admin"),
  adminCreateUser
);

router.post(
  "/users/:userId/rooms",
  verifyAccessToken,
  authorizeRole("admin"),
  adminCreateRoomForUser
);

router.post(
  "/users/:userId/rooms/:roomId/sensors",
  verifyAccessToken,
  authorizeRole("admin"),
  adminSetRoomSensors
);

router.post(
  "/users/:userId/rooms/:roomId/actions",
  verifyAccessToken,
  authorizeRole("admin"),
  adminSetRoomActions
);

router.get(
  "/users",
  verifyAccessToken,
  authorizeRole("admin"),
  adminGetAllUsers
);
router.get(
  "/users/:userId/rooms",
  verifyAccessToken,
  authorizeRole("admin"),
  adminGetAllUserRooms
);

router.get(
  "/users/:userId/rooms/:roomId/sensors",
  verifyAccessToken,
  authorizeRole("admin"),
  adminGetRoomSensorsC
);

router.get(
  "/users/:userId/rooms/:roomId/actions",
  verifyAccessToken,
  authorizeRole("admin"),
  adminGetRoomActionsC
);

router.put(
  "/users/:userId",
  verifyAccessToken,
  authorizeRole("admin"),
  adminUpdateUserInfoC
);

router.put(
  "/users/:userId/rooms/:roomId",
  verifyAccessToken,
  authorizeRole("admin"),
  adminUpdateRoom
);

router.put(
  "/users/:userId/rooms/:roomId/sensors",
  verifyAccessToken,
  authorizeRole("admin"),
  adminUpdateRoomSensorsC
);

router.put(
  "/users/:userId/rooms/:roomId/actions",
  verifyAccessToken,
  authorizeRole("admin"),
  adminUpdateRoomActionC
);

router.delete(
  "/users/:userId",
  verifyAccessToken,
  authorizeRole("admin"),
  adminDeleteUser
);

export default router;
