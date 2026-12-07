from enum import Enum

class SessionKeys(str, Enum):
    USER_ID = "user_id"
    PLANT_TYPE = "plant_type"
    UPLOADED_IMAGES = "uploaded_images"
