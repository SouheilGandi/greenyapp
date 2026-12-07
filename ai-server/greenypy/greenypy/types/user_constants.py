from enum import Enum

class UserRoutes(str, Enum):
    ALLOWED_PLANTS = "/allowed-plants"
    SELECT_PLANT = "/select-plant"

class UserMessages(str, Enum):
    PLANT_SELECTED = "Plant '{plant}' selected"

class UserErrors(str, Enum):
    INVALID_USER = "Invalid user ID."
    INVALID_PLANT = "Invalid plant selection."
