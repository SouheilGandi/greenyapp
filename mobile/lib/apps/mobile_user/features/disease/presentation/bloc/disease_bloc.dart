import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:greenyapp/apps/mobile_user/features/disease/data/models/disease_result.dart';
import 'package:greenyapp/apps/mobile_user/features/disease/domain/repositories/disease_detection_repository.dart';

part 'disease_event.dart';
part 'disease_state.dart';

class DiseaseBloc extends Bloc<DiseaseEvent, DiseaseState> {
  final DiseaseDetectionRepository _repository;

  DiseaseBloc(this._repository) : super(DiseaseInitial()) {
    on<SelectPlantEvent>(_onSelectPlant);
    on<UploadAndDetectEvent>(_onUploadAndDetectEvent);
  }

  Future<void> _onSelectPlant(
    SelectPlantEvent event,
    Emitter<DiseaseState> emit,
  ) async {
    print(
      'DEBUG: Handling SelectPlantEvent for ${event.plantType}',
    ); // Where are we?
    try {
      await _repository.selectPlant(event.userId, event.plantType);
      print('DEBUG: SelectPlant success, emitting PlantSelected');
      emit(DiseaseDetectionPlantSelected());
    } catch (e) {
      print('DEBUG: SelectPlant failed: $e');
      emit(DiseaseDetectionError(e.toString()));
    }
  }

  void _onUploadAndDetectEvent(
    UploadAndDetectEvent event,
    Emitter<DiseaseState> emit,
  ) async {
    print(
      'DEBUG: Handling UploadAndDetectEvent for ${event.images.length} images',
    );
    emit(DiseaseDetectionLoading());
    try {
      await _repository.uploadImages(event.images);
      print('DEBUG: Images uploaded, detecting disease...');
      final result = await _repository.detectDisease();
      print('DEBUG: Disease detection complete, emitting success');
      emit(DiseaseDetectionSuccess(result));
    } catch (e) {
      print('DEBUG: Disease detection failed: $e');
      emit(DiseaseDetectionError(e.toString()));
    }
  }
}
