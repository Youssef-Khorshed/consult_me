part of 'availability_bloc.dart';
abstract interface class AvailabilityEvent{}
class GetAvailability extends AvailabilityEvent{
   GetAvailability();
}
class DeleteAvailability extends AvailabilityEvent{
  final int id;
   DeleteAvailability(this.id);
}