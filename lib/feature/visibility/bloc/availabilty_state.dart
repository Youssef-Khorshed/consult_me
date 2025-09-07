part of 'availability_bloc.dart';
enum AvailabilityStatus{initial,loading,success,failure,custom,deleting}
extension AvailabilityStatusExtension on AvailabilityState{
  bool get isLoading=>status==AvailabilityStatus.loading;
  bool get isSuccess=>status==AvailabilityStatus.success;
  bool get isFailure=>status==AvailabilityStatus.failure;
  bool get isCustom=>status==AvailabilityStatus.custom;
  bool get isDeleting=>status==AvailabilityStatus.deleting;
  bool get isInitial=>status==AvailabilityStatus.initial;
}
class AvailabilityState{
  final List<AvailabilityModel> availabilities;
  final Failure? failure;
  final String? errorMessage;
  final AvailabilityStatus status;

  const AvailabilityState(
      {this.availabilities= const[], this.failure, this.errorMessage, this.status = AvailabilityStatus.initial});
  AvailabilityState copyWith({
    List<AvailabilityModel>? availabilities,
    Failure? failure,
    String? errorMessage,
    AvailabilityStatus? status,
  }) {
    return AvailabilityState(
      availabilities: availabilities ?? this.availabilities,
      failure: failure ?? this.failure,
      errorMessage: errorMessage ?? this.errorMessage,
      status: status ?? this.status,
    );
  }
}