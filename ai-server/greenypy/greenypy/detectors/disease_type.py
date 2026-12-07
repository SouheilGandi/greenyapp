from enum import IntEnum

class BasilDisease(IntEnum):
    BACTERIAL_LEAF_SPOT = 0
    BUG_BITED = 1
    DOWNY_MILDEW = 2
    FUSARIUM_WILT = 3
    HEALTHY = 4

    def __str__(self):
        return self.name.replace("_", " ").title()


class TomatoDisease(IntEnum):
    EARLY_BLIGHT = 0
    HEALTHY = 1
    LATE_BLIGHT = 2
    LEAF_MINER = 3
    LEAF_MOLD = 4
    MOSAIC_VIRUS = 5
    SEPTORIA_BLIGHT = 6
    SPIDER_MITES = 7
    TOMATO_LEAF_YELLOW_VIRUS = 8

    def __str__(self):
        return self.name.replace("_", " ").title()


class StrawberryDisease(IntEnum):
    ANGULAR_LEAFSPOT = 0
    ANTHRACNOSE_FRUIT_ROT = 1
    GRAY_MOLD = 2
    LEAF_SPOT = 3
    POWDERY_MILDEW_FRUIT = 4
    POWDERY_MILDEW_LEAF = 5
    HEALTHY = 6

    def __str__(self):
        return self.name.replace("_", " ").title()


class LettuceDisease(IntEnum):
    BACTERIAL = 0
    DOWNY_MILDEW = 1
    LEAF_SPOTS_BLIGHTS = 2
    POWDERY_MILDEW = 3
    HEALTHY = 4

    def __str__(self):
        return self.name.replace("_", " ").title()
