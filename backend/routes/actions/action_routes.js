import express from "express";
import {
  getRoomActions,
  toggleAction,
} from "#controllers/actions/action_controller.js";
import { verifyAccessToken } from "#middlewares/auth/auth_middlewares.js";

const router = express.Router();

router.get("/:roomId", verifyAccessToken, getRoomActions);
router.put("/:roomId/:name", verifyAccessToken, toggleAction);

export default router;
