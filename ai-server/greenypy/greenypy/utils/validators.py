import os


class Validator:
    ALLOWED_IMAGE_EXTENSIONS = (".png", ".jpg", ".jpeg", ".gif", ".bmp", ".webp")
    MAX_IMAGES = 3
    MIN_IMAGES = 1

    @staticmethod
    def validate_user(user_id: str, users: list):
        if not isinstance(users, list):
            return False, "Invalid users format: expected a list of users."

        if not user_id:
            return False, "User ID not provided."

        user_exists = any(user["id"] == user_id for user in users)
        if not user_exists:
            return False, "User ID not found."

        return True, None

    @staticmethod
    def validate_plant(plant_type: str, allowed_plants: list):
        if not plant_type:
            return False, "Plant type not provided."
        if plant_type not in allowed_plants:
            return False, f"Plant '{plant_type}' not allowed for this user."
        return True, None

    @staticmethod
    def validate_images(images):
        if not images:
            return False, "No images provided."

        if not isinstance(images, list) or not (
            Validator.MIN_IMAGES <= len(images) <= Validator.MAX_IMAGES
        ):
            return (
                False,
                f"You must upload between {Validator.MIN_IMAGES} and {Validator.MAX_IMAGES} images.",
            )

        for img in images:
            ext = os.path.splitext(img.filename)[-1].lower()
            if ext not in Validator.ALLOWED_IMAGE_EXTENSIONS:
                return (
                    False,
                    f"Invalid file extension '{ext}'. Allowed: {Validator.ALLOWED_IMAGE_EXTENSIONS}",
                )

        return True, None

    @staticmethod
    def is_allowed_image(filename):
        ext = os.path.splitext(filename)[-1].lower()
        return ext in Validator.ALLOWED_IMAGE_EXTENSIONS
