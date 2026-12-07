import os
import logging
from typing import List, Tuple, Dict, Any, Union, Optional
from pathlib import Path
from PIL import Image


def setup_logging(log_level: str = "INFO", log_file: Optional[str] = None) -> None:

    numeric_level = getattr(logging, log_level.upper(), logging.INFO)
    log_format = "%(asctime)s - %(name)s - %(levelname)s - %(message)s"

    handlers = [logging.StreamHandler()]
    if log_file:
        handlers.append(logging.FileHandler(log_file))

    logging.basicConfig(level=numeric_level, format=log_format, handlers=handlers)
    logging.info(f"Logging configured with level {log_level}")


class PathUtils:
    @staticmethod
    def ensure_directory_exists(directory_path: str) -> str:
        path = Path(directory_path)
        path.mkdir(parents=True, exist_ok=True)
        return str(path)

    @staticmethod
    def get_models_dir() -> Path:
        current_dir = Path(__file__).resolve()
        for parent in current_dir.parents:
            if parent.name == "greenypy":
                return parent / "models"
        raise RuntimeError("Couldn't find 'greenypy' root directory.")


    @staticmethod
    def get_model_path(plant_type: str) -> str:
        models_dir = PathUtils.get_models_dir()
        model_filename = f"{plant_type.lower()}_model.pt"
        model_path = models_dir / model_filename
        print(f"Full model path: {model_path}")
        return str(model_path)


class ImageUtils:

    @staticmethod
    def resize_image(image: Image.Image, target_size: Tuple[int, int]) -> Image.Image:
        width, height = target_size
        try:
            return image.resize((width, height), Image.LANCZOS)
        except AttributeError:
            return image.resize((width, height), Image.ANTIALIAS)

    @staticmethod
    def get_confidence_label(confidence: float) -> str:
        if confidence >= 0.9:
            return "Very High"
        elif confidence >= 0.75:
            return "High"
        elif confidence >= 0.5:
            return "Moderate"
        elif confidence >= 0.25:
            return "Low"
        else:
            return "Very Low"
