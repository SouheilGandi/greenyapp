import logging
from flask import Blueprint, request, jsonify, session

from greenypy.types.http_status import HttpStatus
from greenypy.utils.validators import Validator
from greenypy.types.session_keys import SessionKeys
from greenypy.types.user_constants import UserRoutes, UserMessages, UserErrors

logger = logging.getLogger(__name__)
logging.basicConfig(level=logging.INFO)

class User:
    def __init__(self, user_config_dict):
        self._users = user_config_dict.get("users", [])
        self._blueprint = Blueprint("user", __name__)
        self._register_routes()

    def _get_user_by_id(self, user_id):
        return next((user for user in self._users if user["id"] == user_id), None)

    def _is_user_valid(self, user_id):
        is_valid, error = Validator.validate_user(user_id, self._users)
        if not is_valid:
            logger.warning("Invalid user ID attempted: %s - %s", user_id, error)
            return None, jsonify({"error": error or UserErrors.INVALID_USER}), HttpStatus.FORBIDDEN
        return self._get_user_by_id(user_id), None, None

    def _register_routes(self):
        @self._blueprint.route(UserRoutes.ALLOWED_PLANTS, methods=["POST"])
        def allowed_plants():
            data = request.get_json(silent=True) or {}
            user_id = data.get(SessionKeys.USER_ID)

            user, error_response, status = self._is_user_valid(user_id)
            if error_response:
                return error_response, status

            logger.info("Retrieved allowed plants for user %s", user_id)
            return jsonify({"allowed_plants": user["allowed_plants"]}), HttpStatus.OK

        @self._blueprint.route(UserRoutes.SELECT_PLANT, methods=["POST"])
        def select_plant():
            data = request.get_json(silent=True) or {}
            user_id = data.get(SessionKeys.USER_ID)
            plant = data.get(SessionKeys.PLANT_TYPE)

            user, error_response, status = self._is_user_valid(user_id)
            if error_response:
                return error_response, status

            is_valid_plant, error = Validator.validate_plant(plant, user["allowed_plants"])
            if not is_valid_plant:
                logger.warning("Invalid plant type selected by user %s: %s", user_id, plant)
                return jsonify({"error": error or UserErrors.INVALID_PLANT}), HttpStatus.FORBIDDEN

            session[SessionKeys.USER_ID] = user_id
            session[SessionKeys.PLANT_TYPE] = plant

            logger.info("User %s selected plant %s", user_id, plant)
            return jsonify({"message": UserMessages.PLANT_SELECTED.format(plant=plant)}), HttpStatus.OK

    def get_blueprint(self):
        return self._blueprint
