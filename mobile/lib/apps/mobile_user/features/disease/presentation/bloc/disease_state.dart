part of 'disease_bloc.dart';

abstract class DiseaseState extends Equatable {
  const DiseaseState();

  @override
  List<Object> get props => [];
}

class DiseaseInitial extends DiseaseState {
  @override
  List<Object> get props => [];
}

class DiseaseDetectionLoading extends DiseaseState {
  @override
  List<Object> get props => [];
}

class DiseaseDetectionPlantSelected extends DiseaseState {
  @override
  List<Object> get props => [];
}

class DiseaseDetectionSuccess extends DiseaseState {
  final DiseaseResult result;
  const DiseaseDetectionSuccess(this.result);
  @override
  List<Object> get props => [result];
}

class DiseaseDetectionError extends DiseaseState {
  final String message;
  const DiseaseDetectionError(this.message);
  @override
  List<Object> get props => [message];
}
