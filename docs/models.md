# Machine-learning models

The plant-disease detection server (`ai-server/`) uses YOLO models trained per plant
(basil, lettuce, strawberry, tomato). Trained weights and training datasets are
**not published** in this repository (size, and the data is not mine to redistribute).

## What is included
- `ai-server/core/core.py`: Flask server that receives images, checks the user's allowed plants and runs detection
- `ai-server/Scripts/detect.py` and `client.py`: inference and client scripts
- `ai-server/greenypy/`: small helper package

## Running it yourself
1. Train or download a YOLO model for a plant (for example with Ultralytics or a public plant-disease dataset).
2. Put the weights where `detect.py` expects them, one folder per plant.
3. `pip install -r ai-server/requirements.txt`, copy `.env.example` to `.env`, then `python ai-server/core/core.py`.
