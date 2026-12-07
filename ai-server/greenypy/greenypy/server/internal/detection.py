import os
import shutil
import threading
import logging
from datetime import datetime
from pathlib import Path

from flask import Blueprint, request, jsonify, session

from greenypy.detectors.detector_factory import DetectorFactory
from greenypy.detectors.plant_type import PlantType
from greenypy.types.http_status import HttpStatus
from greenypy.types.session_keys import SessionKeys
from greenypy.utils.utils import PathUtils
from greenypy.types.detection_constants import (
    DetectionRoutes, DetectionMessages, DetectionErrors,
    DetectionKeys, JsonKeys, FilenameFormats, DetectionDefaults
)

logger = logging.getLogger(__name__)
logging.basicConfig(level=logging.INFO)


class Detection:
    def __init__(self):
        self._lock = threading.Lock()
        self._blueprint = Blueprint("detection", __name__)
        self._detectors = {}
        self._load_all_detectors()
        self._register_routes()

    def _load_all_detectors(self):
        for plant in PlantType:
            try:
                model_path = PathUtils.get_model_path(plant.value)
                if not os.path.exists(model_path):
                    logger.warning("Model not found for '%s' at %s", plant.value, model_path)
                    continue

                detector = DetectorFactory.create_detector(
                    plant_type=plant, model_path=model_path
                )
                self._detectors[plant.value] = detector
                logger.info("Loaded model for: %s", plant.value)
            except Exception as e:
                logger.error("Failed to load model for %s: %s", plant.value, str(e))

    def _register_routes(self):
        @self._blueprint.route(DetectionRoutes.DETECT, methods=["POST"])
        def detect():
            return self._handle_detection_request()

    def _handle_detection_request(self):
        user_id = session.get(SessionKeys.USER_ID)
        plant_type = session.get(SessionKeys.PLANT_TYPE)
        image_paths = session.get(SessionKeys.UPLOADED_IMAGES)

        if not all([user_id, plant_type, image_paths]):
            return jsonify({JsonKeys.ERROR: DetectionErrors.SESSION_MISSING}), HttpStatus.FORBIDDEN

        detector = self._detectors.get(plant_type)
        if not detector:
            return jsonify({
                JsonKeys.ERROR: DetectionErrors.MODEL_NOT_FOUND.format(plant_type=plant_type)
            }), HttpStatus.INTERNAL_SERVER_ERROR

        try:
            images = []
            for path in image_paths:
                if not os.path.exists(path):
                    return jsonify({
                        JsonKeys.ERROR: DetectionErrors.IMAGE_NOT_FOUND.format(path=path)
                    }), HttpStatus.BAD_REQUEST
                with open(path, "rb") as f:
                    images.append(f.read())

            with self._lock:
                results = detector.detect(images)

            self._rename_images_with_predictions(image_paths, results, user_id)

            logger.info("Detection complete for user: %s, plant: %s, images: %d", user_id, plant_type, len(images))
            return jsonify({
                JsonKeys.MESSAGE: DetectionMessages.DETECTION_COMPLETE,
                DetectionKeys.RESULTS: results
            }), HttpStatus.OK

        except Exception as e:
            logger.error("Detection failed: %s", str(e))
            return jsonify({JsonKeys.ERROR: DetectionErrors.DETECTION_FAILED}), HttpStatus.INTERNAL_SERVER_ERROR

    def _rename_images_with_predictions(self, image_paths, results, user_id):
        try:
            image_results = results.get(DetectionKeys.RESULTS, [])

            for i, image_path in enumerate(image_paths):
                if i < len(image_results):
                    image_result = image_results[i]
                    disease = image_result.get(DetectionKeys.DISEASE, DetectionDefaults.UNKNOWN_DISEASE.value)
                    confidence = image_result.get(DetectionKeys.CONFIDENCE, 0.0)
                    bbox = image_result.get("bbox", [])

                    clean_disease = self._clean_filename(disease)

                    bbox_str = "x0_y0_x1_y1"
                    if len(bbox) == 4:
                        x0, y0, x1, y1 = bbox
                        bbox_str = f"{int(x0)}_{int(y0)}_{int(x1)}_{int(y1)}"

                    original_path = Path(image_path)
                    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")

                    new_filename = FilenameFormats.PREDICTED_IMAGE.value.format(
                        user_id=user_id,
                        disease=clean_disease,
                        confidence=confidence,
                        timestamp=timestamp,
                        bbox=bbox_str,
                        ext=original_path.suffix
                    )
                    new_path = original_path.parent / new_filename

                    if original_path.exists():
                        shutil.move(str(original_path), str(new_path))
                        logger.info("Renamed: %s -> %s", original_path.name, new_filename)

        except Exception as e:
            logger.warning("Failed to rename images: %s", str(e))

    def _clean_filename(self, text):
        clean_text = "".join(c if c.isalnum() or c in "._-" else "_" for c in text)
        while "__" in clean_text:
            clean_text = clean_text.replace("__", "_")
        return clean_text.strip("_")

    def get_blueprint(self):
        return self._blueprint
