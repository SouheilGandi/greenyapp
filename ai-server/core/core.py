import argparse
import os
from dotenv import load_dotenv
from greenypy.server.server import Server
from greenypy.utils.config_loader import ConfigLoader

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Start the server.")
    parser.add_argument("--host", type=str, help="Host IP to bind to")
    parser.add_argument("--port", type=int, help="Port to bind to")
    args = parser.parse_args()

    current_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.abspath(os.path.join(current_dir, ".."))
    greeny_dir = os.path.join(project_root, "greenypy", "greenypy")
    config_dir = os.path.join(current_dir, "config")

    env_path = os.path.join(project_root, ".env")
    load_dotenv(env_path)

    server_config_path = os.path.join(config_dir, "server_config.json")
    server_config = ConfigLoader.load_json_file(server_config_path)

    secret_key = os.getenv("FLASK_SECRET_KEY")
    if not secret_key:
        raise ValueError("FLASK_SECRET_KEY is required but not set in .env")
    server_config["secret_key"] = secret_key

    user_config_relative = server_config.get("user_config_path", "config/users_config.json")
    user_config_path = os.path.join(current_dir, user_config_relative)
    user_config = ConfigLoader.load_json_file(user_config_path)

    upload_root = os.path.join(project_root, server_config.get("upload_root", "uploads"))

    host = args.host or server_config.get("host", "0.0.0.0")
    port = args.port or server_config.get("port", 5000)

    server = Server(
        host=host,
        port=port,
        secret_key=secret_key,
        upload_root=upload_root,
        user_config=user_config,
    )
    server.run()
