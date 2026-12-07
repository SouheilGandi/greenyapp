from ..disease_detector import DiseaseDetector
from ..disease_type import TomatoDisease
from ..plant_type import PlantType

class TomatoDiseaseDetector(DiseaseDetector):
    def __init__(self, model_path=None):  
        super().__init__(plant_type=PlantType.TOMATO, model_path=model_path)
        self._CONFIDENCE_THRESHOLD = 0.25

    def get_disease_type(self, class_id: int) -> str:
        try:
            return str(TomatoDisease(class_id))
        except ValueError:
            return f"Unknown Disease (Class ID: {class_id})"
