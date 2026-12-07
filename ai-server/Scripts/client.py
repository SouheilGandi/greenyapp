import argparse
import requests
from greenypy.types.http_status import HttpStatus
from greenypy.types.session_keys import SessionKeys


def select_plant(session, url, user_id, plant_type):
    response = session.post(f"{url}/select-plant", json={
        SessionKeys.USER_ID: user_id,
        SessionKeys.PLANT_TYPE: plant_type
    })
    print(f"Select Plant Status: {response.status_code}")
    print(f"Select Plant Response: {response.text}")
    if response.status_code != HttpStatus.OK:
        raise Exception("Failed to select plant. Aborting upload.")


def upload_images(session, url, image_paths):
    images = [("images", open(path, "rb")) for path in image_paths]
    try:
        response = session.post(f"{url}/upload-images", files=images)
        print(f"Upload Images - Status: {response.status_code}, Response: {response.text}")
        if response.status_code != HttpStatus.OK:
            raise Exception("Image upload failed.")
    finally:
        for _, f in images:
            f.close()


def detect(session, url):
    response = session.post(f"{url}/detect")
    print(f"Detect Status: {response.status_code}")
    print(f"Detect Response: {response.text}")
    if response.status_code != HttpStatus.OK:
        raise Exception("Detection failed.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Select plant and upload images.")
    parser.add_argument("--user_id", required=True, help="User ID (e.g., user_001)")
    parser.add_argument("--plant", required=True, help="Plant type to select")
    parser.add_argument("--images", nargs="+", required=True, help="Image paths (1 to 3)")
    parser.add_argument("--host", type=str, default="localhost", help="Host (default: localhost)")
    parser.add_argument("--port", type=int, default=5000, help="Port (default: 5000)")

    args = parser.parse_args()

    if not (1 <= len(args.images) <= 3):
        print("Please provide between 1 and 3 image paths.")
        exit(1)

    url = f"http://{args.host}:{args.port}"

    with requests.Session() as session:
        try:
            select_plant(session, url, args.user_id, args.plant)
            upload_images(session, url, args.images)
            detect(session, url)
        except Exception as e:
            print(str(e))
