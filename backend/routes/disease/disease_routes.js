import { Router } from "express";
import multer from "multer";
import {
  selectPlant,
  uploadImages,
  detectDisease,
} from "#controllers/disease/disease_controller.js";

const upload = multer();
const router = Router();

//TODO: Don't forget to add the auth middleware later to secure the apis

// 1) Select plant type
router.post("/select-plant", selectPlant);

// 2) Upload 1–3 images
router.post("/upload-images", upload.array("images", 3), uploadImages);

// 3) Trigger detection
router.post("/detect", detectDisease);

export default router;
