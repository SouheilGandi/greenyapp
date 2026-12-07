from abc import ABC, abstractmethod
from typing import List, Dict, Any, Union
import logging
from pathlib import Path
import numpy as np
from PIL import Image
import io
import cv2
import time  
from datetime import datetime

from ultralytics import YOLO
from greenypy.utils.utils import ImageUtils, PathUtils
from .plant_type import PlantType


class DiseaseDetector(ABC):
    IMAGE_SIZE = (640, 640)
    NUMBER_IMAGES = 3

    def __init__(
        self,
        plant_type: PlantType,
        model_path: Union[str, Path] = None,
    ):
        self._CONFIDENCE_THRESHOLD = 1.0
        self.__model_name = str(plant_type).lower()

        if model_path is not None:
            self.__model_path = Path(model_path)
        else:
            self.__model_path = Path(PathUtils.get_model_path(self.__model_name))

        if not self.__model_path.exists():
            raise FileNotFoundError(f"Model not found at {self.__model_path}")

        try:
            self.model = YOLO(str(self.__model_path))
            logging.info(
                f"Loaded {self.__model_name} model from {self.__model_path}"
            )
        except Exception as e:
            logging.error(f"❌ Failed to load model: {e}")
            raise RuntimeError(f"Failed to load model: {e}")

    def detect(
        self, images: List[Union[str, bytes, np.ndarray, Image.Image]]
    ) -> Dict[str, Any]:
        try:
            if not (1 <= len(images) <= self.NUMBER_IMAGES):
                return {
                    "error": f"Please provide between 1 and {self.NUMBER_IMAGES} images."

                }

            best_confidence = -1.0
            best_prediction = None
            all_results_details = []

            for idx, img in enumerate(images):
                img_prepared = self._prepare_image(img)
                results = self._detect_single_image(img_prepared, idx)
                all_results_details.append(results)

                if results["confidence"] > best_confidence:
                    best_confidence = results["confidence"]
                    best_prediction = results.get("class_id")

            if best_prediction is None or best_confidence < self._CONFIDENCE_THRESHOLD:
                logging.warning("No reliable detections found across all images.")
                return {
                    "results": all_results_details,
                    "decision": {
                        "disease": "No disease detected",
                        "confidence": 0.0,
                    },
                    "message": "No reliable disease detected in the provided images.",
                }

            return {
                "results": all_results_details,
                "decision": {
                    "disease": self.get_disease_type(best_prediction),
                    "confidence": round(best_confidence, 3),
                },
                "message": "",
            }

        except Exception as e:
            logging.error(f"Detection failed: {e}", exc_info=True)
            return {"error": f"Detection failed: {str(e)}"}

    def _detect_single_image(self, img: Image.Image, idx: int) -> Dict[str, Any]:

        results = self.model(img, verbose=False)
        boxes = results[0].boxes

        result_detail = {"image_index": idx + 1, "confidence": 0.0, "disease": "None"}

        if boxes is not None and len(boxes) > 0:
            confs = boxes.conf.cpu().numpy()
            classes = boxes.cls.cpu().numpy()

            if len(confs) > 0:
                top_idx = int(np.argmax(confs))
                top_conf = float(confs[top_idx])
                top_class = int(classes[top_idx])

                logging.info(
                    f"Image {idx + 1}: Top detection: Class {top_class}, Conf {top_conf:.3f}"
                )

                result_detail.update(
                    {
                        "confidence": round(top_conf, 3),
                        "disease": self.get_disease_type(top_class),
                        "class_id": top_class,
                    }
                )

                try:
                    bbox = boxes[top_idx].xyxy.cpu().numpy()[0].tolist()
                    result_detail["bbox"] = [round(coord, 2) for coord in bbox]
                except (AttributeError, IndexError):
                    logging.debug(f"Bounding box not available for image {idx + 1}")
        else:
            logging.info(f"Image {idx + 1}: No boxes detected.")

        return result_detail

    def _prepare_image(
        self, image: Union[str, bytes, np.ndarray, Image.Image]
    ) -> Image.Image:
        try:
            img = DiseaseDetector.load_image(image)
            return ImageUtils.resize_image(img, self.IMAGE_SIZE)
        except Exception as e:
            logging.error(f"Image preparation failed: {e}")
            raise

    @staticmethod
    def load_image(
        image_source: Union[str, bytes, np.ndarray, Image.Image],
    ) -> Image.Image:
        try:
            if isinstance(image_source, Image.Image):
                return image_source
            elif isinstance(image_source, str):
                return Image.open(image_source).convert("RGB")
            elif isinstance(image_source, bytes):
                return Image.open(io.BytesIO(image_source)).convert("RGB")
            elif isinstance(image_source, np.ndarray):
                if image_source.ndim == 2:
                    return Image.fromarray(image_source, "L")
                else:
                    return Image.fromarray(
                        cv2.cvtColor(image_source, cv2.COLOR_BGR2RGB)
                    )
            else:
                raise ValueError(f"Unsupported image source type: {type(image_source)}")
        except Exception as e:
            logging.error(f"Failed to load image: {e}")
            raise

    @abstractmethod
    def get_disease_type(self, prediction: int) -> str:
        pass
