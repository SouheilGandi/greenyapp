from enum import Enum


class DetectionRoutes(str, Enum):
    DETECT = "/detect"


class DetectionMessages(str, Enum):
    DETECTION_COMPLETE = "Detection complete"


class DetectionErrors(str, Enum):
    SESSION_MISSING = "Session missing data (user, plant, or images)."
    MODEL_NOT_FOUND = "No loaded model for plant type: {plant_type}"
    IMAGE_NOT_FOUND = "Image file not found: {path}"
    DETECTION_FAILED = "Detection process failed."


class DetectionKeys(str, Enum):
    RESULTS = "results"
    DISEASE = "disease"
    CONFIDENCE = "confidence"


class JsonKeys(str, Enum):
    ERROR = "error"
    MESSAGE = "message"


class FilenameFormats(str, Enum):
    PREDICTED_IMAGE = "{user_id}_{disease}_{confidence:.3f}_{timestamp}_bbox_{bbox}{ext}"


class DetectionDefaults(str, Enum):
    UNKNOWN_DISEASE = "unknown"
