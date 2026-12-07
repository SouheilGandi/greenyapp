import { sendError, sendSuccess } from "#utils/response.js";
import { Messages } from "#constants/messages.js";
import { HttpStatus } from "#constants/http_status.js";
import {
  callSelectPlant,
  callUploadImages,
  callDetect,
} from "#services/disease/disease_service.js";

export async function selectPlant(req, res) {
  const { user_id, plant_type } = req.body;
  if (!user_id || !plant_type) {
    return sendError(
      res,
      "Missing user_id or plant_type",
      HttpStatus.BAD_REQUEST
    );
  }
  try {
    const data = await callSelectPlant(user_id, plant_type);
    return sendSuccess(
      res,
      data.message || "Plant selected",
      { sessionId: data.sessionId },
      HttpStatus.OK
    );
  } catch (err) {
    console.error("selectPlant error:", err);
    return sendError(res, "Failed to select plant", HttpStatus.BAD_GATEWAY);
  }
}

export async function uploadImages(req, res) {
  if (!req.files || req.files.length === 0) {
    return sendError(res, "No images uploaded", HttpStatus.BAD_REQUEST);
  }
  try {
    await callUploadImages(req.files);
    return sendSuccess(res, "Images uploaded", null, HttpStatus.OK);
  } catch (err) {
    console.error("uploadImages error:", err);
    return sendError(res, "Failed to upload images", HttpStatus.BAD_GATEWAY);
  }
}

export async function detectDisease(req, res) {
  try {
    const result = await callDetect();
    return sendSuccess(res, "Detection complete", result, HttpStatus.OK);
  } catch (err) {
    console.error("detectDisease error:", err);
    return sendError(res, "Failed to detect disease", HttpStatus.BAD_GATEWAY);
  }
}
