import 'dart:async';

import 'package:consult_me/core/error/fauiluire.dart';
import 'package:consult_me/feature/visibility/models/availability_model.dart';
import 'package:consult_me/feature/visibility/repo/visibility_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
part 'availability_event.dart';
part 'availabilty_state.dart';
class AvailabilityBloc extends Bloc<AvailabilityEvent,AvailabilityState>{
  final AvailabilityRepo visibilityRepo;
   AvailabilityBloc(this.visibilityRepo):super(AvailabilityState()){
     on<GetAvailability>(_getAvailability);
     on<DeleteAvailability>(_deleteAvailability);
   }


  Future<void> _getAvailability(GetAvailability event, Emitter<AvailabilityState> emit) async {
     emit(state.copyWith(status: AvailabilityStatus.loading));
     final result=await visibilityRepo.getAvailability();
     result.fold((l)=>emit(state.copyWith(failure: l,errorMessage: l.message,status: AvailabilityStatus.failure)), (r)=>emit(state.copyWith(availabilities: r,status: AvailabilityStatus.success)));
  }

  Future<void> _deleteAvailability(DeleteAvailability event, Emitter<AvailabilityState> emit) async {
     emit(state.copyWith(status: AvailabilityStatus.deleting));
     final result=await visibilityRepo.deleteAvailability(event.id);
     result.fold((l)=>emit(state.copyWith(failure: l,errorMessage: l.message,status: AvailabilityStatus.failure)), (r)=>emit(state.copyWith(availabilities: state.availabilities.where((element) => element.availabilityId != event.id).toList(),status: AvailabilityStatus.success)));
  }
}