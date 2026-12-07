import firebase_admin
from firebase_admin import credentials, db
from dotenv import load_dotenv
import os
import random
import time
import datetime


def simulate_sensor_data():
    """Simulates realistic sensor readings."""
    return {
        "air_humidity": round(random.uniform(30.0, 70.0), 1),
        "air_temperature": round(random.uniform(20.0, 30.0), 1),
        "air_co2": round(random.uniform(400, 800), 1),
        "air_tvoc": round(random.uniform(50, 300), 1),
        "water_ph": round(random.uniform(6.0, 7.0), 1),
        "water_ec": round(random.uniform(0.5, 2.5), 2),
        "water_temperature": round(random.uniform(20.0, 25.0), 1),
        "water_tds": round(random.uniform(300, 600), 1),
        "water_level": round(random.uniform(50.0, 100.0), 1),
    }


def write_room_data_to_firebase(user_id , room_id, sensor_data):
    """Writes sensor data + server timestamp under users/{uid}/rooms/{roomId}."""
    try:
        last_updated = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        room_payload = {
            "last_updated": last_updated,
            "monitoring": sensor_data
        }
        ref = db.reference(f'users/{user_id}/rooms/{room_id}')
        ref.update({
            "monitoring":sensor_data,
            "last_updated": last_updated,
        })
        return True
    except Exception as e:
        print(f"❌ Error writing to Firebase for room {room_id}: {e}")
        return False


def main():
    load_dotenv()
    
    database_url = os.getenv("DATABASE_URL")
    user_id      = os.getenv("SIM_USER_ID")
    room_ids_str = os.getenv("ROOMS_IDS", "")

    if not user_id:
        print("❌ Error: SIM_USER_ID not found in environment variables")
        return
    
    if not database_url:
        print("❌ Error: DATABASE_URL not found in environment variables")
        return
    
    if not room_ids_str:
        print("❌ Error: ROOMS_IDS not found in environment variables")
        return

    room_ids = [room_id.strip() for room_id in room_ids_str.split(",") if room_id.strip()]
    
    if not room_ids:
        print("❌ Error: No valid room IDs found")
        return
    
    print(f"📡 Found {len(room_ids)} room(s): {room_ids}")
    
    try:
        cred = credentials.Certificate("serviceAccountKey.json")
        firebase_admin.initialize_app(cred, {
            "databaseURL": database_url
        })
        print("🔥 Firebase initialized successfully")
    except Exception as e:
        print(f"❌ Error initializing Firebase: {e}")
        return
    
    print("🚀 Starting sensor data simulation...")
    try:
        while True:
            for room_id in room_ids:
                sensor_data = simulate_sensor_data()
                success = write_room_data_to_firebase(user_id , room_id, sensor_data)
                if success:
                    print(f"✅ Sent to {room_id}: {sensor_data}")
                else:
                    print(f"❌ Failed to send to {room_id}")
            time.sleep(1)
    except KeyboardInterrupt:
        print("\n🛑 Script stopped by user")
    except Exception as e:
        print(f"❌ Unexpected error: {e}")


if __name__ == "__main__":
    main()