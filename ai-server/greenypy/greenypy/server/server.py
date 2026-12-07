import os
from flask import Flask
from flask_cors import CORS

from greenypy.server.internal.upload import Upload
from greenypy.server.internal.detection import Detection
from greenypy.server.internal.user import User

class Server:
    def __init__(self, host, port, secret_key, upload_root, user_config):
        self._host = host
        self._port = port
        self._secret_key = secret_key
        self._upload_root = upload_root
        self._user_config = user_config  
        os.makedirs(self._upload_root, exist_ok=True)

        self._user = User(self._user_config)  
        self._upload = Upload(self._upload_root)
        self._detection = Detection()

        self._init_app()
        self._register_routes()

    def _init_app(self):
        self._app = Flask(__name__)
        self._app.secret_key = self._secret_key
        self._app.config["UPLOAD_FOLDER"] = self._upload_root
        CORS(self._app)

    def _register_routes(self):
        self._app.register_blueprint(self._upload.get_blueprint())
        self._app.register_blueprint(self._detection.get_blueprint())
        self._app.register_blueprint(self._user.get_blueprint())

    def run(self):
        print(f" Server running at http://{self._host}:{self._port}")
        self._app.run(host=self._host, port=self._port, debug=True, use_reloader=False)
