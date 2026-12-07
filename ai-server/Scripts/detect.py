import argparse
import logging
from greenypy.detectors.detector_factory import DetectorFactory
from greenypy.detectors.plant_type import PlantType

logging.basicConfig(level=logging.INFO)

def detect(image_path1, image_path2, image_path3, model_path, plant_type):
    try:
        detector = DetectorFactory.create_detector(PlantType(plant_type), model_path)
        
        results = detector.detect([image_path1, image_path2, image_path3])
        
        if "error" in results:
            logging.error(f"Detection failed: {results['error']}")
        else:
            decision = results.get("decision", {})
            disease = decision.get("disease", "Unknown")
            confidence = decision.get("confidence", 0.0)
            message = results.get("message", "")
            
            logging.info(f"Detected disease: {disease} with confidence: {confidence}")
            logging.info(f"Additional info: {message}")

            logging.info(f"Detection Results: {results}")

    except Exception as e:
        logging.error(f"Failed to detect plant disease: {e}", exc_info=True)

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Plant Disease Detection")
    parser.add_argument("--image_path_1", type=str, required=True)
    parser.add_argument("--image_path_2", type=str, required=True)
    parser.add_argument("--image_path_3", type=str, required=True)
    parser.add_argument("--model_path", type=str, required=True)
    parser.add_argument("--plant_type", type=str, required=True)

    args = parser.parse_args()

    detect(args.image_path_1, args.image_path_2, args.image_path_3, args.model_path, args.plant_type)
