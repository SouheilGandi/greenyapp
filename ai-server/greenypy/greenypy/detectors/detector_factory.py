from .plant_type import PlantType
from .disease_detector import DiseaseDetector
from .internal.basil_disease_detector import BasilDiseaseDetector
from .internal.tomato_disease_detector import TomatoDiseaseDetector
from .internal.strawberry_disease_detector import StrawberryDiseaseDetector
from .internal.lettuce_disease_detector import LettuceDiseaseDetector


class DetectorFactory:

    @staticmethod
    def create_detector(plant_type: PlantType, model_path: str) -> DiseaseDetector:
        if plant_type == PlantType.BASIL:
            return BasilDiseaseDetector(model_path=model_path)
        elif plant_type == PlantType.TOMATO:
            return TomatoDiseaseDetector(model_path=model_path)
        elif plant_type == PlantType.STRAWBERRY:
            return StrawberryDiseaseDetector(model_path=model_path)
        elif plant_type == PlantType.LETTUCE:
            return LettuceDiseaseDetector(model_path=model_path)
        else:
            raise ValueError(f"Unsupported plant type: {plant_type}")

