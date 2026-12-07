import os
import uuid
import logging
from datetime import datetime
from flask import Blueprint, request, jsonify, session
from werkzeug.utils import secure_filename

from greenypy.types.http_status import HttpStatus
from greenypy.types.session_keys import SessionKeys
from greenypy.utils.config_loader import ConfigLoader
from greenypy.utils.validators import Validator
from greenypy.types.upload_constants import FieldNames, UploadRoutes, ErrorMessages

logger = logging.getLogger(__name__)
logging.basicConfig(level=logging.INFO)


class Upload:
    def __init__(self, upload_root=None):
        if upload_root is None:
            config_path = os.path.join(os.path.dirname(__file__), "..", "..", "config", "server_config.json")
            config = ConfigLoader.load_json_file(os.path.abspath(config_path))  
            self.upload_root = config.get("upload_root", "uploads")
        else:
            self.upload_root = upload_root

        self.blueprint = Blueprint("upload", __name__)
        self.register_routes()


    def register_routes(self):
        @self.blueprint.route(UploadRoutes.UPLOAD_IMAGES, methods=["POST"])
        def upload_images():
            user_id = session.get(SessionKeys.USER_ID)
            plant_type = session.get(SessionKeys.PLANT_TYPE)

            if not user_id or not plant_type:
                logger.warning("Session missing: USER_ID or PLANT_TYPE not found")
                return jsonify({"error": ErrorMessages.SESSION_MISSING}), HttpStatus.FORBIDDEN

            if FieldNames.IMAGES not in request.files:
                logger.warning("No images provided in the request")
                return jsonify({"error": ErrorMessages.NO_IMAGES_PROVIDED}), HttpStatus.BAD_REQUEST

            images = request.files.getlist(FieldNames.IMAGES)
            is_valid, error = Validator.validate_images(images)
            if not is_valid:
                logger.warning("Image validation failed: %s", error)
                return jsonify({"error": error or ErrorMessages.INVALID_IMAGES}), HttpStatus.BAD_REQUEST

            upload_dir = os.path.join(self.upload_root, secure_filename(user_id), secure_filename(plant_type))
            os.makedirs(upload_dir, exist_ok=True)

            image_paths = []
            for image in images:
                ext = os.path.splitext(image.filename)[-1].lower()
                unique_name = f"{datetime.now().strftime('%Y%m%d_%H%M%S')}_{uuid.uuid4().hex[:8]}{ext}"
                filepath = os.path.join(upload_dir, secure_filename(unique_name))
                image.save(filepath)
                image_paths.append(filepath)

            session[SessionKeys.UPLOADED_IMAGES] = image_paths
            logger.info("Stored %d images for %s/%s", len(image_paths), user_id, plant_type)
            return jsonify({"message": "Images uploaded successfully"}), HttpStatus.OK

        @self.blueprint.route(UploadRoutes.LIST_IMAGES, methods=["GET"])
        def list_images():
            user_id = session.get(SessionKeys.USER_ID)
            plant_type = session.get(SessionKeys.PLANT_TYPE)

            if not user_id or not plant_type:
                logger.warning("Session missing when listing images: USER_ID or PLANT_TYPE not found")
                return jsonify({"error": ErrorMessages.SESSION_MISSING}), HttpStatus.FORBIDDEN

            upload_dir = os.path.join(self.upload_root, secure_filename(user_id), secure_filename(plant_type))
            if not os.path.exists(upload_dir):
                logger.info("No images found for %s/%s", user_id, plant_type)
                return jsonify({"images": []}), HttpStatus.OK

            files = os.listdir(upload_dir)
            files.sort(reverse=True)
            image_list = [
                os.path.join(upload_dir, f)
                for f in files
                if Validator.is_allowed_image(f)
            ]

            logger.info("Listed %d images for %s/%s", len(image_list), user_id, plant_type)
            return jsonify({"images": image_list}), HttpStatus.OK

    def get_blueprint(self):
        return self.blueprint
