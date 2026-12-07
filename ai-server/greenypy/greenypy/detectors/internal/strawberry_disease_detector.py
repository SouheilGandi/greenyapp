from ..disease_detector import DiseaseDetector
from ..disease_type import StrawberryDisease
from ..plant_type import PlantType


class StrawberryDiseaseDetector(DiseaseDetector):
    def __init__(self, model_path=None):
        super().__init__(plant_type=PlantType.STRAWBERRY,model_path=model_path)
        self._CONFIDENCE_THRESHOLD = 0.25

    def get_disease_type(self, class_id: int) -> str:
        try:
            return str(StrawberryDisease(class_id))
        except ValueError:
            return f"Unknown Disease (Class ID: {class_id})"
