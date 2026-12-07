part of 'disease_bloc.dart';

abstract class DiseaseEvent extends Equatable {
  const DiseaseEvent();

  @override
  List<Object> get props => [];
}

class SelectPlantEvent extends DiseaseEvent {
  final String userId;
  final String plantType;

  const SelectPlantEvent(this.userId, this.plantType);

  @override
  List<Object> get props => [userId, plantType];
}

class UploadAndDetectEvent extends DiseaseEvent {
  final List<File> images;

  const UploadAndDetectEvent(this.images);

  @override
  List<Object> get props => [images];
}
