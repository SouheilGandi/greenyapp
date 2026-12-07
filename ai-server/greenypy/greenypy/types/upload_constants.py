from enum import Enum

class FieldNames(str, Enum):
    IMAGES = "images"

class UploadRoutes(str, Enum):
    UPLOAD_IMAGES = "/upload-images"
    LIST_IMAGES = "/list-images"

class ErrorMessages(str, Enum):
    SESSION_MISSING = "User or plant not set in session."
    NO_IMAGES_PROVIDED = "No images provided."
    INVALID_IMAGES = "One or more images are invalid."
